"""Train stock classifier (fast/slow/dead moving) using RandomForest."""

import os
import joblib
import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score

import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from config import MODELS_DIR

MODEL_PATH = os.path.join(MODELS_DIR, "stock_classifier.pkl")


def generate_synthetic_stock_data(num_products=500):
    np.random.seed(42)
    data = []
    labels = []
    for pid in range(1, num_products + 1):
        velocity = np.random.beta(2, 5)
        total_sold = int(np.random.poisson(max(1, velocity * 500)))
        sale_count = int(np.random.poisson(max(1, total_sold / np.random.uniform(1, 5))))
        avg_qty = total_sold / max(sale_count, 1)
        recency = int(np.random.exponential(1 / max(0.05, velocity * 0.15)))
        stock = int(np.random.poisson(max(1, total_sold / max(0.2, velocity * 2))))
        turnover = total_sold / max(stock, 1)
        price = np.random.uniform(5, 200)

        if velocity >= 0.6:
            label = "fast"
        elif velocity >= 0.2:
            label = "slow"
        else:
            label = "dead"

        data.append([total_sold, sale_count, avg_qty, recency, turnover, price])
        labels.append(label)

    df = pd.DataFrame(data, columns=["total_sold", "sale_count", "avg_qty_per_sale",
                                      "recency_days", "stock_turnover", "price"])
    df["classification"] = labels
    return df


def train():
    print("=" * 50)
    print("Training Stock Classifier Model")
    print("=" * 50)

    df = generate_synthetic_stock_data()

    feature_cols = ["total_sold", "sale_count", "avg_qty_per_sale",
                    "recency_days", "stock_turnover", "price"]
    X = df[feature_cols].values
    y = df["classification"].values

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )

    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    clf = RandomForestClassifier(
        n_estimators=200,
        max_depth=10,
        min_samples_leaf=3,
        class_weight="balanced",
        random_state=42,
        n_jobs=-1
    )
    clf.fit(X_train_scaled, y_train)

    y_pred = clf.predict(X_test_scaled)
    accuracy = accuracy_score(y_test, y_pred)

    print(f"\nModel Performance:")
    print(f"  Accuracy: {accuracy:.4f}")
    print(f"\nClassification Report:")
    print(classification_report(y_test, y_pred))

    cv_scores = cross_val_score(clf, X_train_scaled, y_train, cv=5)
    print(f"Cross-validation scores: {cv_scores}")
    print(f"Mean CV accuracy: {cv_scores.mean():.4f}")

    print(f"\nFeature Importance:")
    for name, imp in sorted(zip(feature_cols, clf.feature_importances_),
                             key=lambda x: x[1], reverse=True):
        print(f"    {name}: {imp:.4f}")

    joblib.dump(clf, MODEL_PATH)
    print(f"\nModel saved: {MODEL_PATH}")

    return clf, scaler


def train_all():
    """Train all models sequentially."""
    from train_restock import train as train_restock
    from train_trend import train as train_trend

    print("\n")
    train_restock()
    print("\n")
    train_trend()
    print("\n")
    train()


if __name__ == "__main__":
    train()
