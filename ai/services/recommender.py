import pandas as pd
from collections import Counter, defaultdict
from services.database import query_dict
from datetime import datetime


def get_recommendations():
    """Frequently-bought-together analysis using market basket approach."""
    pairs_raw = query_dict("""
        SELECT si1.product_id as product_a, si2.product_id as product_b,
               COUNT(*) as frequency, p1.name as name_a, p2.name as name_b
        FROM sales_items si1
        JOIN sales_items si2 ON si1.sale_id = si2.sale_id AND si1.product_id < si2.product_id
        JOIN products p1 ON si1.product_id = p1.product_id
        JOIN products p2 ON si2.product_id = p2.product_id
        GROUP BY product_a, product_b
        HAVING COUNT(*) > 1
        ORDER BY frequency DESC
        LIMIT 30
    """)

    pairs = []
    product_set = set()
    for r in pairs_raw:
        pair = {
            "product_a_id": r["product_a"],
            "product_b_id": r["product_b"],
            "product_a_name": r["name_a"],
            "product_b_name": r["name_b"],
            "frequency": r["frequency"],
        }
        pairs.append(pair)
        product_set.add(r["name_a"])
        product_set.add(r["name_b"])

    total_orders_raw = query_dict("SELECT COUNT(*) as cnt FROM sales")
    total_orders = total_orders_raw[0]["cnt"] if total_orders_raw else 0

    for p in pairs:
        p["support"] = round(p["frequency"] / total_orders, 4) if total_orders > 0 else 0

    top_products = query_dict("""
        SELECT p.product_id, p.name, COALESCE(SUM(si.quantity), 0) as total_sold
        FROM products p
        LEFT JOIN sales_items si ON p.product_id = si.product_id
        WHERE p.status = 'active'
        GROUP BY p.product_id, p.name
        ORDER BY total_sold DESC LIMIT 10
    """)

    return {
        "frequently_bought_together": pairs,
        "total_combinations": len(pairs),
        "total_orders_analyzed": total_orders,
        "top_selling_products": [{
            "product_id": p["product_id"],
            "name": p["name"],
            "total_sold": int(p["total_sold"])
        } for p in top_products],
        "recommendations": _generate_basket_recs(pairs),
        "generated_at": datetime.now().isoformat()
    }


def _generate_basket_recs(pairs):
    recs = []
    if pairs:
        top = pairs[0]
        recs.append(f"Customers who buy '{top['product_a_name']}' also tend to buy "
                     f"'{top['product_b_name']}' (co-occurs {top['frequency']}x).")
    if len(pairs) >= 3:
        recs.append(f"Top {len(pairs[:3])} product pairs drive significant cross-sell opportunities.")
    recs.append("Consider physical placement of paired items near each other in store.")
    return recs


def get_product_recommendations(product_id):
    """Get products frequently bought with a given product."""
    pairs = query_dict("""
        SELECT si2.product_id, p.name, COUNT(*) as frequency,
               COALESCE(SUM(si2.quantity), 0) as total_qty
        FROM sales_items si1
        JOIN sales_items si2 ON si1.sale_id = si2.sale_id AND si1.product_id != si2.product_id
        JOIN products p ON si2.product_id = p.product_id
        WHERE si1.product_id = %s AND p.status = 'active'
        GROUP BY si2.product_id, p.name
        ORDER BY frequency DESC LIMIT 10
    """, (product_id,))

    return {
        "product_id": product_id,
        "recommendations": [{
            "product_id": r["product_id"],
            "name": r["name"],
            "frequency": r["frequency"],
            "total_quantity_sold": int(r["total_qty"])
        } for r in pairs],
        "total_recommendations": len(pairs)
    }
