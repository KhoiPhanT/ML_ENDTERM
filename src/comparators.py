"""Decision tree and majority-class baseline."""
from sklearn.dummy import DummyClassifier
from sklearn.impute import SimpleImputer
from sklearn.pipeline import make_pipeline
from sklearn.tree import DecisionTreeClassifier


def baseline():
    return DummyClassifier(strategy="most_frequent")


def decision_tree(depth, seed):
    return make_pipeline(
        SimpleImputer(strategy="median"),
        DecisionTreeClassifier(criterion="gini", max_depth=depth, random_state=seed),
    )
