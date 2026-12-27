"""Evaluation tables and figures with one row per player/model."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.metrics import (
    ConfusionMatrixDisplay, accuracy_score, confusion_matrix, f1_score,
    precision_recall_fscore_support,
)
from .positions import CLASSES


def score(true, predicted):
    return f1_score(true, predicted, labels=CLASSES, average="macro", zero_division=0)


def prediction_rows(frame, predicted, model):
    rows = frame[["sofifa_id", "short_name", "player_positions", "label",
                  "groups", "multi_group"]].reset_index(drop=True).copy()
    rows["model"] = model
    rows["prediction"] = predicted
    rows["correct"] = rows["prediction"].eq(rows["label"])
    rows["matches_alternative"] = [
        not correct and label in groups
        for correct, label, groups in zip(rows["correct"], predicted, rows["groups"], strict=True)
    ]
    return rows


def write_train_eda(train, output):
    skills = {
        "attacking_finishing": "Dứt điểm",
        "attacking_short_passing": "Chuyền ngắn",
        "defending_standing_tackle": "Tắc bóng đứng",
    }
    fig, axes = plt.subplots(1, len(skills), sharey=True, figsize=(8, 3.1),
                             layout="constrained")
    for ax, (column, title) in zip(axes, skills.items(), strict=True):
        values = [train.loc[train["label"].eq(role), column].dropna() for role in CLASSES]
        ax.boxplot(values, tick_labels=("HV", "TV", "TĐ"))
        ax.set_title(title)
        ax.grid(axis="y", alpha=0.25)
    axes[0].set_ylabel("Điểm kỹ năng")
    fig.savefig(output / "train_skills.png", dpi=160)
    plt.close(fig)


def write_evaluation(all_rows, output):
    overall, by_class, by_group, examples = [], [], [], []
    for model, rows in all_rows.groupby("model", sort=False):
        true, predicted = rows["label"], rows["prediction"]
        overall.append({
            "model": model, "n": len(rows), "accuracy": accuracy_score(true, predicted),
            "macro_f1": score(true, predicted),
        })
        p, r, f, n = precision_recall_fscore_support(
            true, predicted, labels=CLASSES, average=None, zero_division=0,
        )
        by_class.extend(
            {"model": model, "class": label, "precision": pp, "recall": rr,
             "f1": ff, "support": nn}
            for label, pp, rr, ff, nn in zip(CLASSES, p, r, f, n, strict=True)
        )
        matrix = confusion_matrix(true, predicted, labels=CLASSES)
        pd.DataFrame(matrix, index=CLASSES, columns=CLASSES).to_csv(
            output / f"confusion_{model}.csv", index_label="reference",
        )
        if model == "baseline":
            continue
        fig, ax = plt.subplots(figsize=(5.5, 4.0), layout="constrained")
        ConfusionMatrixDisplay(matrix, display_labels=CLASSES).plot(
            ax=ax, cmap="Blues", colorbar=False,
        )
        ax.set(xlabel="Dự đoán", ylabel="Nhãn tham chiếu")
        fig.savefig(output / f"confusion_{model}.png", dpi=160)
        plt.close(fig)
        for reference, subset in [("Tất cả", rows), *rows.groupby("label", sort=False)]:
            for multi_group, part in subset.groupby("multi_group", sort=True):
                errors = int((~part["correct"]).sum())
                by_group.append({
                    "model": model, "reference": reference, "multi_group": multi_group,
                    "n": len(part), "errors": errors, "error_rate": errors / len(part),
                    "matches_alternative": int(part["matches_alternative"].sum()),
                })
        categories = {
            "correct": rows["correct"],
            "alternative": rows["matches_alternative"],
            "outside": ~rows["correct"] & ~rows["matches_alternative"] & rows["multi_group"],
        }
        for category, mask in categories.items():
            example = rows.loc[mask].head(1).assign(case=category)
            examples.append(example)
    pd.DataFrame(overall).to_csv(output / "test_metrics.csv", index=False)
    pd.DataFrame(by_class).to_csv(output / "per_class.csv", index=False)
    pd.DataFrame(by_group).to_csv(output / "cohorts.csv", index=False)
    pd.concat(examples, ignore_index=True).to_csv(output / "cases.csv", index=False)
    all_rows.to_csv(output / "test_predictions.csv", index=False)
