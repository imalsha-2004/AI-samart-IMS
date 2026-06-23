import os
import joblib
import numpy as np
import pandas as pd
from datetime import datetime, timedelta
from sklearn.linear_model import LinearRegression
from services.database import query_dict, query_dict_one, execute
from config import MODELS_DIR, RESTOCK_CONFIDENCE_BASE, RESTOCK_CONFIDENCE_PER_POINT, SAFETY_STOCK_DAYS


MODEL_PATH = os.path.join(MODELS_DIR, "restock_model.pkl")
SCALER_PATH = os.path.join(MODELS_DIR, "scaler.pkl")


def _load_restock_model():
    if os.path.exists(MODEL_PATH) and os.path.exists(SCALER_PATH):
        return joblib.load(MODEL_PATH), joblib.load(SCALER_PATH)
    return None, None


def predict_restock(product_id):
    product = query_dict_one(
        "SELECT p.product_id, p.name, p.unit_price, p.cost_price "
        "FROM products p WHERE p.product_id = %s", (product_id,))
    inventory = query_dict_one(
        "SELECT quantity, min_quantity FROM inventory WHERE product_id = %s",
        (product_id,))

    if not product or not inventory:
        return {"error": "Product or inventory not found", "status": 404}

    sales_data = query_dict("""
        SELECT DATE(s.sale_date) as sale_day, COALESCE(SUM(si.quantity), 0) as qty_sold
        FROM sales_items si
        JOIN sales s ON si.sale_id = s.sale_id
        WHERE si.product_id = %s AND s.sale_date >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
        GROUP BY DATE(s.sale_date) ORDER BY sale_day
    """, (product_id,))

    current_stock = inventory["quantity"]
    min_stock = inventory["min_quantity"]
    product_name = product["name"]

    if not sales_data:
        return {
            "product_id": product_id, "product_name": product_name,
            "current_stock": current_stock, "avg_daily_sales": 0,
            "sales_std": 0, "days_remaining": 999,
            "recommended_qty": max(min_stock * 2, 10),
            "predicted_weekly_demand": 0,
            "confidence": 0.4,
            "message": f"{product_name} - No recent sales. Stock to minimum level.",
            "prediction_type": "restock"
        }

    df = pd.DataFrame(sales_data)
    df["qty_sold"] = df["qty_sold"].astype(float)
    avg_daily = df["qty_sold"].mean()
    sales_std = df["qty_sold"].std()

    days_remaining = int((current_stock - min_stock) / avg_daily) if avg_daily > 0 and current_stock > min_stock else 0

    model, scaler = _load_restock_model()
    if model is not None and len(df) >= 7:
        df["day_num"] = range(len(df))
        from config import FEATURES_RESTOCK
        try:
            model_features = [f for f in FEATURES_RESTOCK if f in df.columns]
            if model_features and scaler is not None:
                X_scaled = scaler.transform(df[model_features].fillna(0))
                future_days = pd.DataFrame({
                    "avg_daily_sales": [avg_daily] * 7,
                    "sales_std": [sales_std] * 7,
                    "current_stock": [current_stock] * 7,
                    "min_stock": [min_stock] * 7,
                    "days_since_last_sale": [0] * 7,
                    "price": [float(product["unit_price"])] * 7,
                    "cost": [float(product["cost_price"])] * 7
                })
                future_scaled = scaler.transform(future_days[model_features].fillna(0))
                weekly_pred = model.predict(future_scaled)
            else:
                df_simple = df[["day_num"]].values
                model.fit(df_simple, df["qty_sold"].values)
                future = np.array([[len(df) + i] for i in range(7)])
                weekly_pred = model.predict(future)
            weekly_pred = np.maximum(weekly_pred, 0)
            next_week_demand = int(weekly_pred.sum())
        except Exception:
            next_week_demand = int(avg_daily * 7)
    else:
        lr = LinearRegression()
        df["day_num"] = range(len(df))
        X = df[["day_num"]].values
        y = df["qty_sold"].values
        if len(X) > 1:
            lr.fit(X, y)
            future = np.array([[len(df) + i] for i in range(7)])
            weekly_pred = lr.predict(future)
            weekly_pred = np.maximum(weekly_pred, 0)
            next_week_demand = int(weekly_pred.sum())
        else:
            next_week_demand = int(avg_daily * 7)

    safety_stock = int(avg_daily * SAFETY_STOCK_DAYS)
    recommended_qty = max(next_week_demand + safety_stock - current_stock, min_stock)
    confidence = min(0.95, RESTOCK_CONFIDENCE_BASE + len(sales_data) * RESTOCK_CONFIDENCE_PER_POINT)

    return {
        "product_id": product_id,
        "product_name": product_name,
        "current_stock": current_stock,
        "min_stock": min_stock,
        "avg_daily_sales": round(avg_daily, 2),
        "sales_std": round(sales_std, 2),
        "days_remaining": max(days_remaining, 0),
        "recommended_qty": int(recommended_qty),
        "predicted_weekly_demand": next_week_demand,
        "confidence": round(confidence, 2),
        "message": (f"{product_name} stock may last {max(days_remaining, 0)} days. "
                    f"Recommended restock: {int(recommended_qty)} units."),
        "prediction_type": "restock"
    }


def predict_all_restock():
    products = query_dict(
        "SELECT p.product_id FROM products p WHERE p.status = 'active'")
    results = []
    for p in products:
        try:
            result = predict_restock(p["product_id"])
            if "error" not in result:
                results.append(result)
        except Exception as e:
            print(f"[Predictor] Error predicting product {p['product_id']}: {e}")
    return {
        "predictions": results,
        "total": len(results),
        "generated_at": datetime.now().isoformat()
    }
