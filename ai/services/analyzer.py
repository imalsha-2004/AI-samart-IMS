import os
import joblib
import numpy as np
import pandas as pd
from datetime import datetime
from sklearn.ensemble import RandomForestClassifier
from services.database import query_dict
from config import MODELS_DIR


MODEL_PATH = os.path.join(MODELS_DIR, "stock_classifier.pkl")


def _classify_stock(df):
    """Classify products as fast/slow/dead moving using sales velocity."""
    if df.empty or df["total_sold"].max() == 0:
        return df, []
    df["velocity"] = df["total_sold"] / df["total_sold"].max()
    df["velocity"] = df["velocity"].clip(0, 1)

    model = None
    if os.path.exists(MODEL_PATH):
        model = joblib.load(MODEL_PATH)

    if model is not None and len(df) >= 10:
        feature_cols = [c for c in ["total_sold", "sale_count", "avg_qty_per_sale",
                                      "recency_days", "stock_turnover", "price"] if c in df.columns]
        if len(feature_cols) >= 3:
            try:
                preds = model.predict(df[feature_cols].fillna(0))
                df["classification"] = preds
                return df, []
            except Exception:
                pass

    df["classification"] = pd.cut(df["velocity"], bins=[-0.01, 0.2, 0.6, 1.0],
                                   labels=["dead", "slow", "fast"])
    df["classification"] = df["classification"].astype(str)
    return df, []


def analyze_stock():
    raw = query_dict("""
        SELECT p.product_id, p.name, p.unit_price as price,
               p.cost_price, COALESCE(i.quantity, 0) as current_stock,
               COALESCE(SUM(si.quantity), 0) as total_sold,
               COUNT(DISTINCT s.sale_id) as sale_count,
               MAX(s.sale_date) as last_sale_date
        FROM products p
        LEFT JOIN inventory i ON p.product_id = i.product_id
        LEFT JOIN sales_items si ON p.product_id = si.product_id
        LEFT JOIN sales s ON si.sale_id = s.sale_id
        WHERE p.status = 'active'
        GROUP BY p.product_id, p.name, p.unit_price, p.cost_price, i.quantity
        ORDER BY total_sold DESC
    """)

    if not raw:
        return {"error": "No product data found", "status": 404}

    df = pd.DataFrame(raw)
    df["total_sold"] = df["total_sold"].astype(float)
    df["sale_count"] = df["sale_count"].astype(int)
    df["price"] = df["price"].astype(float)

    today = datetime.now()
    df["last_sale_date"] = pd.to_datetime(df["last_sale_date"])
    df["recency_days"] = (today - df["last_sale_date"]).dt.days.fillna(999)
    df["avg_qty_per_sale"] = df.apply(
        lambda r: r["total_sold"] / r["sale_count"] if r["sale_count"] > 0 else 0, axis=1)
    df["stock_turnover"] = df.apply(
        lambda r: r["total_sold"] / r["current_stock"] if r["current_stock"] > 0 else 0, axis=1)

    df, _ = _classify_stock(df)

    fast = df[df["classification"] == "fast"].to_dict("records")
    slow = df[df["classification"] == "slow"].to_dict("records")
    dead = df[df["classification"] == "dead"].to_dict("records")

    total_stock_value = float((df["current_stock"] * df["price"]).sum())
    total_sales_value = float((df["total_sold"] * df["price"]).sum())

    fast_sales_share = float(df[df["classification"] == "fast"]["total_sold"].sum())
    total_sales_all = float(df["total_sold"].sum())
    fast_pct = round(fast_sales_share / total_sales_all * 100, 1) if total_sales_all > 0 else 0

    return {
        "total_products": len(df),
        "fast_moving_count": len(fast),
        "slow_moving_count": len(slow),
        "dead_stock_count": len(dead),
        "fast_moving_pct": round(len(fast) / len(df) * 100, 1) if len(df) > 0 else 0,
        "slow_moving_pct": round(len(slow) / len(df) * 100, 1) if len(df) > 0 else 0,
        "dead_stock_pct": round(len(dead) / len(df) * 100, 1) if len(df) > 0 else 0,
        "fast_moving": [{
            "name": p["name"], "sales": int(p["total_sold"]),
            "stock": int(p["current_stock"]), "price": round(float(p["price"]), 2),
            "velocity": round(float(p["velocity"]), 2)
        } for p in fast[:15]],
        "slow_moving": [{
            "name": p["name"], "sales": int(p["total_sold"]),
            "stock": int(p["current_stock"]), "price": round(float(p["price"]), 2),
            "velocity": round(float(p["velocity"]), 2)
        } for p in slow[:15]],
        "dead_stock": [{
            "name": p["name"], "sales": int(p["total_sold"]),
            "stock": int(p["current_stock"]), "price": round(float(p["price"]), 2),
            "velocity": round(float(p["velocity"]), 2)
        } for p in dead[:15]],
        "total_stock_value": round(total_stock_value, 2),
        "total_sales_value": round(total_sales_value, 2),
        "turnover_rate": round(total_sales_value / total_stock_value, 2) if total_stock_value > 0 else 0,
        "fast_moving_sales_share_pct": fast_pct,
        "recommendations": _generate_stock_recs(fast, slow, dead),
        "analyzed_at": datetime.now().isoformat()
    }


def _generate_stock_recs(fast, slow, dead):
    recs = []
    if fast:
        recs.append(f"FAST MOVING ({len(fast)} products): Ensure consistent supply. "
                     "Consider volume discounts from suppliers.")
    if slow:
        recs.append(f"SLOW MOVING ({len(slow)} products): Run bundle deals. "
                     "Review pricing strategy. Consider repositioning.")
    if dead:
        recs.append(f"DEAD STOCK ({len(dead)} products): Clearance sale recommended. "
                     "Donate or write off to free warehouse space.")
    if fast and len(fast) > 10:
        recs.append("High number of fast movers. Consider ABC analysis for warehouse optimization.")
    return recs
