"""Reproduce the FIFA experiment from the original Kaggle CSV."""
import argparse
from functools import partial
import hashlib
import json
from pathlib import Path
import platform

import joblib
import numpy as np
import pandas as pd
import sklearn

from .comparators import baseline, decision_tree
from .data import FEATURES, SEED, fit_profile, load_data, skills, split_data
from .evaluate import prediction_rows, score, write_evaluation, write_train_eda
from .knn import knn
from .positions import CLASSES, label_positions


def examine(input_path, output):
    output.mkdir(parents=True, exist_ok=True)
    frame, audit, quality, source = load_data(input_path, label_positions)
    splits = split_data(frame)
    audit.to_csv(output / "data_audit.csv", index=False)
    quality.to_csv(output / "column_quality.csv", index=False)
    allocation = pd.concat([
        group[["sofifa_id", "label", "multi_group"]].assign(split=name)
        for name, group in splits.items()
    ], ignore_index=True)
    allocation.to_csv(output / "splits.csv", index=False)
    allocation.groupby(["split", "label", "multi_group"]).size().rename("n").to_csv(
        output / "distribution.csv",
    )
    skills(splits["train"]).groupby(splits["train"]["label"]).describe().to_csv(
        output / "train_skill_summary.csv",
    )
    write_train_eda(splits["train"], output)
    return splits, source


def candidates():
    for depth in (3, 5, 8):
        yield "tree", {"depth": depth}, partial(decision_tree, depth, SEED)
    for k in (3, 5, 9, 15):
        for metric in ("euclidean", "manhattan"):
            yield "knn", {"k": k, "metric": metric}, partial(knn, k, metric)


def run(input_path, output):
    splits, source = examine(input_path, output)
    train, validation, test = (splits[key] for key in ("train", "validation", "test"))
    x_train, x_validation, x_test = (skills(group) for group in (train, validation, test))
    fit_profile(train).to_csv(output / "train_preprocessing.csv", index=False)
    trial_rows, chosen = [], {}
    # Iteration order resolves ties in favor of smaller depth/k, then Euclidean.
    for name, parameters, build in candidates():
        fitted = build().fit(x_train, train["label"])
        result = score(validation["label"], fitted.predict(x_validation))
        trial_rows.append({"model": name, **parameters, "macro_f1": result})
        if name not in chosen or result > chosen[name][0]:
            chosen[name] = (result, parameters, build)
    pd.DataFrame(trial_rows).to_csv(output / "validation.csv", index=False)
    refit = pd.concat([train, validation]).sort_index()
    fit_profile(refit).to_csv(output / "final_preprocessing.csv", index=False)
    x_refit = skills(refit)
    final_models = {"baseline": baseline, **{key: value[2] for key, value in chosen.items()}}
    predictions = []
    for name, build in final_models.items():
        model = build().fit(x_refit, refit["label"])
        predictions.append(prediction_rows(test, model.predict(x_test), name))
        if name == "knn":
            joblib.dump({"model": model, "fit_rows": refit[["sofifa_id", "short_name", "label"]]},
                        output / "knn.joblib")
            sample = x_test.iloc[:1]
            transformed = model[:-1].transform(sample)[0]
            pd.DataFrame({"column": FEATURES, "original": sample.iloc[0].to_numpy(),
                          "transformed": transformed}).to_csv(
                output / "preprocessing_example.csv", index=False,
            )
    write_evaluation(pd.concat(predictions, ignore_index=True), output)
    with input_path.open("rb") as stream:
        dataset_hash = hashlib.file_digest(stream, "sha256").hexdigest()
    run_metadata = {
        **source, "dataset_sha256": dataset_hash,
        "source_sha256": {
            item.name: hashlib.sha256(item.read_bytes()).hexdigest()
            for item in sorted(Path(__file__).parent.glob("*.py"))
        },
        "class_order": CLASSES, "seed": SEED, "features": FEATURES,
        "splits": {name: len(group) for name, group in splits.items()},
        "versions": {"python": platform.python_version(), "numpy": np.__version__,
                     "pandas": pd.__version__, "scikit_learn": sklearn.__version__},
        "system": f"{platform.system()} {platform.release()} ({platform.machine()})",
        "selected": {name: {"validation_macro_f1": value[0], **value[1]}
                     for name, value in chosen.items()},
    }
    (output / "run_metadata.json").write_text(
        json.dumps(run_metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8",
    )
    print(pd.read_csv(output / "test_metrics.csv").to_string(index=False))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data", default=Path("dataset/raw/players_22.csv"), type=Path)
    parser.add_argument("--output", default=Path("outputs/run"), type=Path)
    parser.add_argument("--audit-only", action="store_true")
    args = parser.parse_args()
    if args.audit_only:
        splits, source = examine(args.data, args.output)
        print(source)
        print({name: len(group) for name, group in splits.items()})
    else:
        run(args.data, args.output)


if __name__ == "__main__":
    main()
