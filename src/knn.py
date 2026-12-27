"""KNN pipeline and explanation by training neighbors."""
from sklearn.impute import SimpleImputer
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import MinMaxScaler


def knn(k, metric):
    return make_pipeline(
        SimpleImputer(strategy="median"),
        MinMaxScaler(),
        KNeighborsClassifier(n_neighbors=k, metric=metric, weights="uniform",
                             algorithm="brute"),
    )


def explain(model, profile, fit_rows):
    transformed = model[:-1].transform(profile)
    distances, indices = model.steps[-1][1].kneighbors(transformed)
    neighbors = fit_rows.iloc[indices[0]][["sofifa_id", "short_name", "label"]].copy()
    neighbors["distance"] = distances[0]
    return model.predict(profile)[0], neighbors
