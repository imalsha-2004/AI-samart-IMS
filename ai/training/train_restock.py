"""Train restock prediction model using LinearRegression + RandomForest."""

import os
import joblib
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression
from sklearn.ensemble import RandomForestRegressor
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, r2_score

import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from config import MODELS_DIR, SAMPLE_DATA_DIR

MODEL_PATH = os.path.join(MODELS_DIR, "restock_model.pkl")
SCALER_PATH = os.path.join(MODELS_DIR, "scaler.pkl")


def generate_synthetic_sales_data(num_products=100, days=120):
    np.random.seed(42)
    rows = []
    for pid in range(1, num_products + 1):
        base_avg = np.random.exponential(5) + 0.5
        base_std = base_avg * np.random.uniform(0.2, 0.8)
        current_stock = int(np.random.poisson(base_avg * 20))
        min_stock = max(5, int(base_avg * 3))
        price = np.random.uniform(5, 200)
        cost = price * np.random.uniform(0.3, 0.7)

        for day in range(days):
            qty = max(0, int(np.random.normal(base_avg, base_std)))
            rows.append({
                "product_id": pid,
                "avg_daily_sales": base_avg,
                "sales_std": base_std,
                "current_stock": current_stock,
                "min_stock": min_stock,
                "days_since_last_sale": np.random.exponential(3),
                "price": price,
                "cost": cost,
                "demand_next_week": int(np.random.poisson(base_avg * 7))
            })
    return pd.DataFrame(rows)


def train():
    print("=" * 50)
    print("Training Restock Prediction Model")
    print("=" * 50)

    df = generate_synthetic_sales_data()

    feature_cols = ["avg_daily_sales", "sales_std", "current_stock",
                    "min_stock", "days_since_last_sale", "price", "cost"]
    X = df[feature_cols].values
    y = df["demand_next_week"].values

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )

    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    ensemble = RandomForestRegressor(
        n_estimators=150,
        max_depth=12,
        min_samples_leaf=4,
        random_state=42,
        n_jobs=-1
    )
    ensemble.fit(X_train_scaled, y_train)

    y_pred = ensemble.predict(X_test_scaled)
    mae = mean_absolute_error(y_test, y_pred)
    r2 = r2_score(y_test, y_pred)

    print(f"\nModel Performance:")
    print(f"  MAE: {mae:.2f} units")
    print(f"  R² Score: {r2:.4f}")
    print(f"  Feature Importance:")
    for name, imp in sorted(zip(feature_cols, ensemble.feature_importances_),
                             key=lambda x: x[1], reverse=True):
        print(f"    {name}: {imp:.4f}")

    joblib.dump(ensemble, MODEL_PATH)
    joblib.dump(scaler, SCALER_PATH)
    print(f"\nModel saved: {MODEL_PATH}")
    print(f"Scaler saved: {SCALER_PATH}")

    return ensemble, scaler


if __name__ == "__main__":
    train()
