"""Explain one prediction using a locally generated KNN model."""
import argparse
from pathlib import Path

import joblib
import pandas as pd

from .data import FEATURES
from .knn import explain


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", default=Path("outputs/run/knn.joblib"), type=Path)
    parser.add_argument("scores", type=float, nargs=len(FEATURES),
                        help="Order: " + ", ".join(FEATURES))
    args = parser.parse_args()
    if not all(1 <= score <= 99 for score in args.scores):
        parser.error("FIFA skill scores must be between 1 and 99")
    saved = joblib.load(args.model)
    label, neighbors = explain(
        saved["model"], pd.DataFrame([args.scores], columns=list(FEATURES)), saved["fit_rows"],
    )
    print(f"Nhóm vị trí dự đoán: {label}")
    print(neighbors.to_string(index=False))


if __name__ == "__main__":
    main()
