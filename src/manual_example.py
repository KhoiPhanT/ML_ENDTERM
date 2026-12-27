"""Verify the small, fictional experiment used for Chapter 3."""
import numpy as np
import pandas as pd
from .knn import explain, knn

FEATURES = ["Chuyền ngắn", "Tắc bóng"]
SAMPLES = [
    ("H1", 40, 80, "Hậu vệ"),
    ("H2", 50, 90, "Hậu vệ"),
    ("M1", 80, 55, "Tiền vệ"),
    ("M2", 90, 60, "Tiền vệ"),
    ("F1", 55, 30, "Tiền đạo"),
    ("F2", 65, 40, "Tiền đạo"),
]
QUERY = [80, 60]


def verify():
    frame = pd.DataFrame(SAMPLES, columns=["sofifa_id", *FEATURES, "label"])
    frame["short_name"] = frame["sofifa_id"]
    profile = pd.DataFrame([QUERY], columns=FEATURES)
    model = knn(3, "euclidean").fit(frame[FEATURES], frame["label"])
    prediction, neighbors = explain(model, profile, frame)
    assert prediction == "Tiền vệ"
    assert neighbors["sofifa_id"].tolist() == ["M1", "M2", "F2"]
    expected = np.sqrt([1 / 144, 0.04, 0.09 + 1 / 9])
    np.testing.assert_allclose(neighbors["distance"], expected)
    return neighbors


if __name__ == "__main__":
    print(verify().to_string(index=False))
