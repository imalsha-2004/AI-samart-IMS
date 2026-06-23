"""Train sales trend forecasting model with time-series features."""

import os
import joblib
import numpy as np
import pandas as pd
from sklearn.linear_model import LinearRegression, Ridge
from sklearn.ensemble import GradientBoostingRegressor
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, r2_score
from datetime import datetime, timedelta

import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from config import MODELS_DIR

MODEL_PATH = os.path.join(MODELS_DIR, "trend_model.pkl")


def _add_time_features(df):
    df["date"] = pd.to_datetime(df["date"])
    df["day_sin"] = np.sin(2 * np.pi * df["date"].dt.dayofweek / 7)
    df["day_cos"] = np.cos(2 * np.pi * df["date"].dt.dayofweek / 7)
    df["month_sin"] = np.sin(2 * np.pi * df["date"].dt.month / 12)
    df["month_cos"] = np.cos(2 * np.pi * df["date"].dt.month / 12)
    df["weekend"] = (df["date"].dt.dayofweek >= 5).astype(int)
    df["day_of_week"] = df["date"].dt.dayofweek
    df["week_of_year"] = df["date"].dt.isocalendar().week.astype(int)
    return df


def generate_synthetic_trend_data(days=365):
    np.random.seed(42)
    base_revenue = 2000
    dates = []
    revenues = []
    for d in range(days):
        date = datetime.now() - timedelta(days=days - d)
        dates.append(date)
        # Weekly seasonality
        dow = date.weekday()
        day_factor = 1.0
        if dow >= 5:
            day_factor = 1.25
        # Monthly seasonality (month end boost)
        if date.day >= 25:
            day_factor *= 1.15
        # Trend component (slight upward)
        trend = 1 + d * 0.0005
        noise = np.random.normal(1, 0.12)
        revenue = base_revenue * day_factor * trend * noise
        revenues.append(max(500, revenue))
    return pd.DataFrame({"date": dates, "revenue": revenues})


def train():
    print("=" * 50)
    print("Training Sales Trend Forecasting Model")
    print("=" * 50)

    df = generate_synthetic_trend_data()
    df = _add_time_features(df)

    feature_cols = ["day_sin", "day_cos", "month_sin", "month_cos",
                    "weekend", "day_of_week", "week_of_year"]
    X = df[feature_cols].values
    y = df["revenue"].values

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )

    model = GradientBoostingRegressor(
        n_estimators=200,
        max_depth=5,
        learning_rate=0.08,
        min_samples_leaf=5,
        random_state=42
    )
    model.fit(X_train, y_train)

    y_pred = model.predict(X_test)
    mae = mean_absolute_error(y_test, y_pred)
    r2 = r2_score(y_test, y_pred)

    print(f"\nModel Performance:")
    print(f"  MAE: ${mae:.2f}")
    print(f"  R² Score: {r2:.4f}")
    print(f"  Feature Importance:")
    for name, imp in sorted(zip(feature_cols, model.feature_importances_),
                             key=lambda x: x[1], reverse=True):
        print(f"    {name}: {imp:.4f}")

    joblib.dump(model, MODEL_PATH)
    print(f"\nModel saved: {MODEL_PATH}")

    return model


if __name__ == "__main__":
    train()
