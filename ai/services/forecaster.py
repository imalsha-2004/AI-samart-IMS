import os
import joblib
import numpy as np
import pandas as pd
from datetime import datetime, timedelta
from sklearn.linear_model import LinearRegression
from services.database import query_dict
from config import MODELS_DIR, TREND_WINDOW_DAYS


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


def analyze_trends():
    raw = query_dict("""
        SELECT DATE(s.sale_date) as date,
               COUNT(*) as transaction_count,
               COALESCE(SUM(s.grand_total), 0) as revenue
        FROM sales s
        WHERE s.sale_date >= DATE_SUB(CURDATE(), INTERVAL %s DAY)
        GROUP BY DATE(s.sale_date) ORDER BY date
    """, (TREND_WINDOW_DAYS,))

    if not raw or len(raw) < 3:
        return {"error": "Insufficient sales data for trend analysis", "status": 400}

    df = pd.DataFrame(raw)
    df["revenue"] = df["revenue"].astype(float)
    df["transaction_count"] = df["transaction_count"].astype(int)
    df = _add_time_features(df)

    trend_model = LinearRegression()
    X = np.array(range(len(df))).reshape(-1, 1)
    y = df["revenue"].values
    trend_model.fit(X, y)
    trend_direction = "upward" if trend_model.coef_[0] > 0 else "downward"
    trend_strength = float(abs(trend_model.coef_[0]))

    if os.path.exists(MODEL_PATH):
        try:
            gb_model = joblib.load(MODEL_PATH)
            from config import FEATURES_TREND
            if all(f in df.columns for f in FEATURES_TREND):
                gb_preds = gb_model.predict(df[FEATURES_TREND].fillna(0))
                gb_preds = np.maximum(gb_preds, 0)
                predictions = [round(float(p), 2) for p in gb_preds[-7:]]
            else:
                predictions = None
        except Exception:
            predictions = None
    else:
        predictions = None

    if predictions is None:
        future_X = np.array(range(len(df), len(df) + 7)).reshape(-1, 1)
        preds = trend_model.predict(future_X)
        predictions = [round(float(p), 2) for p in np.maximum(preds, 0)]

    weekly_avg = df.groupby(df["date"].dt.day_name())["revenue"].mean().to_dict()
    monthly_avg = df.groupby(df["date"].dt.month_name())["revenue"].mean().to_dict()

    weekend_mask = df["date"].dt.dayofweek >= 5
    weekend_avg = float(df[weekend_mask]["revenue"].mean()) if weekend_mask.any() else 0
    weekday_avg = float(df[~weekend_mask]["revenue"].mean()) if (~weekend_mask).any() else 0

    mean_rev = df["revenue"].mean()
    std_rev = df["revenue"].std()
    anomalies = df[np.abs(df["revenue"] - mean_rev) > 2 * std_rev] if std_rev > 0 else pd.DataFrame()

    seasonality = {}
    if len(df) >= 14:
        weekly_seasonal = df.groupby("day_of_week")["revenue"].agg(["mean", "std"]).to_dict("index")
        seasonality = {str(k): {"mean": round(float(v["mean"]), 2), "std": round(float(v["std"]), 2)}
                       for k, v in weekly_seasonal.items()}

    peak_day = max(weekly_avg, key=weekly_avg.get) if weekly_avg else "N/A"
    best_hour_range = "10:00-14:00"

    return {
        "total_days": len(df),
        "total_revenue": round(float(df["revenue"].sum()), 2),
        "avg_daily_revenue": round(float(df["revenue"].mean()), 2),
        "max_daily_revenue": round(float(df["revenue"].max()), 2),
        "min_daily_revenue": round(float(df["revenue"].min()), 2),
        "trend_direction": trend_direction,
        "trend_strength": round(trend_strength, 4),
        "predicted_next_7_days": [round(float(p), 2) for p in predictions],
        "predicted_next_7_total": round(float(sum(predictions)), 2),
        "daily_breakdown": df[["date", "revenue", "transaction_count"]].tail(30).to_dict("records"),
        "weekly_averages": {k: round(float(v), 2) for k, v in weekly_avg.items()},
        "monthly_averages": {k: round(float(v), 2) for k, v in monthly_avg.items()},
        "weekend_avg": round(weekend_avg, 2),
        "weekday_avg": round(weekday_avg, 2),
        "weekend_weekday_ratio": round(weekend_avg / weekday_avg, 2) if weekday_avg > 0 else 0,
        "anomalies": anomalies[["date", "revenue"]].head(10).to_dict("records") if not anomalies.empty else [],
        "anomaly_count": len(anomalies),
        "peak_day": peak_day,
        "peak_time": best_hour_range,
        "seasonality": seasonality,
        "recommendations": _generate_trend_recs(trend_direction, weekend_avg, weekday_avg, anomalies),
    }


def _generate_trend_recs(trend, weekend_avg, weekday_avg, anomalies):
    recs = []
    if trend == "upward":
        recs.append("Sales are trending UPWARD. Increase inventory and consider expanding product lines.")
    else:
        recs.append("Sales are DECLINING. Review pricing, run promotions, and analyze competitor activity.")
    if weekend_avg > weekday_avg * 1.15:
        recs.append("Weekend sales are significantly higher. Run weekend-exclusive promotions.")
    elif weekday_avg > weekend_avg * 1.15:
        recs.append("Weekday sales dominate. Focus B2B marketing and corporate outreach.")
    if len(anomalies) > 0:
        recs.append(f"Detected {len(anomalies)} unusual sales days. Investigate anomalies in the report.")
    recs.append("Stock best-selling products 2 weeks ahead of peak demand days.")
    return recs
