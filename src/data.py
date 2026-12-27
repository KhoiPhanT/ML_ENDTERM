"""Read, audit and split the FIFA 22 dataset."""
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split

SEED = 42
FEATURES = (
    "attacking_finishing", "attacking_short_passing", "skill_long_passing",
    "skill_dribbling", "skill_ball_control", "movement_acceleration",
    "movement_sprint_speed", "power_stamina", "power_strength",
    "mentality_interceptions", "defending_marking_awareness",
    "defending_standing_tackle",
)
SOURCE_FIELDS = ("sofifa_id", "short_name", "player_positions")


def load_data(path: Path, label_positions):
    raw = pd.read_csv(path, low_memory=False, dtype={key: "string" for key in SOURCE_FIELDS})
    required = [*SOURCE_FIELDS, *FEATURES]
    missing = sorted(set(required) - set(raw.columns))
    if missing:
        raise ValueError(f"Missing FIFA 22 columns: {', '.join(missing)}")
    frame = raw[required].copy()
    audit = []

    def record(step, reason, before, after, changed=0):
        audit.append({
            "step": step, "reason": reason, "rows_before": before,
            "removed": before - after, "rows_after": after, "changed_cells": changed,
        })

    record("read", f"Read source with {raw.shape[1]} columns", len(raw), len(raw))
    positions = raw["player_positions"]
    frame["sofifa_id"] = frame["sofifa_id"].str.strip()
    labels = positions.map(label_positions)
    quality = []
    corrected = 0
    for column in FEATURES:
        source = frame[column]
        numeric = pd.to_numeric(source, errors="coerce")
        not_numeric = source.notna() & numeric.isna()
        outside = numeric.notna() & ~numeric.between(1, 99)
        clean = numeric.mask(outside)
        quality.append({
            "column": column, "missing_original": int(source.isna().sum()),
            "not_numeric": int(not_numeric.sum()), "outside_1_99": int(outside.sum()),
            "min_valid": clean.min(), "max_valid": clean.max(),
            "distinct_valid": clean.nunique(),
        })
        corrected += int(not_numeric.sum() + outside.sum())
        frame[column] = clean.astype(float)
    record("numeric", "Convert skill scores; invalid values become missing",
           len(frame), len(frame), corrected)

    def keep(step, why, mask, changed=0):
        nonlocal frame
        before = len(frame)
        frame = frame.loc[mask.reindex(frame.index, fill_value=False)].copy()
        record(step, why, before, len(frame), changed)

    keep("missing_id", "A stable player ID is required",
         frame["sofifa_id"].notna() & frame["sofifa_id"].ne("").fillna(False))
    stats = labels.map(lambda value: value.status).value_counts()
    unknown = labels[labels.map(lambda value: value.status == "unknown")]
    if not unknown.empty:
        codes = sorted({code for value in unknown for code in value.unknown})
        raise ValueError(f"Review unmapped FIFA position codes: {', '.join(codes)}")
    # Repeated IDs must agree on the fields involved in the experiment.
    signatures = frame[["sofifa_id", "player_positions", *FEATURES]].drop_duplicates()
    if signatures["sofifa_id"].duplicated().any():
        raise ValueError("Conflicting skill scores or positions for the same player ID")
    keep("duplicate_id", "Keep one row per ID when experimental fields agree",
         ~frame["sofifa_id"].duplicated(keep="first"))
    keep("missing_position", "A reference label is required",
         labels.map(lambda value: value.status != "missing"))
    keep("goalkeeper", "Only outfield reference positions are in scope",
         labels.map(lambda value: value.status != "goalkeeper"))
    kept_labels = labels.loc[frame.index]
    frame["label"] = kept_labels.map(lambda value: value.primary)
    frame["groups"] = kept_labels.map(lambda value: value.groups)
    frame["multi_group"] = frame["groups"].map(len).gt(1)
    record("labels", "Store reference label and distinct role groups",
           len(frame), len(frame))
    frame = frame.sort_values("sofifa_id").set_index("sofifa_id", drop=False)
    profile = {
        "source_rows": len(raw), "source_columns": raw.shape[1],
        "missing_ids": int(raw["sofifa_id"].isna().sum()),
        "raw_duplicate_rows": int(raw.duplicated().sum()),
        "duplicate_id_rows": int(raw["sofifa_id"].duplicated(keep=False).sum()),
        "position_status_counts": {str(k): int(v) for k, v in stats.items()},
    }
    return frame, pd.DataFrame(audit), pd.DataFrame(quality), profile


def split_data(frame, seed=SEED):
    train, rest = train_test_split(
        frame, train_size=0.70, random_state=seed, stratify=frame["label"],
    )
    validation, test = train_test_split(
        rest, test_size=0.5, random_state=seed, stratify=rest["label"],
    )
    splits = {name: group.sort_index() for name, group in
              (("train", train), ("validation", validation), ("test", test))}
    ids = pd.concat([group["sofifa_id"] for group in splits.values()])
    if not ids.is_unique or len(ids) != len(frame):
        raise ValueError("Split must cover every player exactly once")
    for group in splits.values():
        if set(group["label"]) != set(frame["label"]):
            raise ValueError("Every split must contain each reference label")
    return splits


def skills(frame):
    return frame.loc[:, list(FEATURES)].astype(np.float64)


def fit_profile(frame):
    values = skills(frame)
    if values.isna().all().any():
        raise ValueError("A selected skill has no observed value in the fit data")
    imputed = values.fillna(values.median())
    return pd.DataFrame({
        "column": list(FEATURES),
        "missing_fit": values.isna().sum().to_numpy(),
        "median": values.median().to_numpy(),
        "min_after_imputation": imputed.min().to_numpy(),
        "max_after_imputation": imputed.max().to_numpy(),
        "constant": imputed.nunique().eq(1).to_numpy(),
    })
