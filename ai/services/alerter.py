from datetime import datetime, timedelta
from services.database import query_dict, execute


def generate_alerts():
    """Intelligent alert generation based on multiple conditions."""
    alerts = []

    # 1. Low stock alerts
    low_stock = query_dict("""
        SELECT i.product_id, p.name, i.quantity, i.min_quantity
        FROM inventory i
        JOIN products p ON i.product_id = p.product_id
        WHERE i.quantity <= i.min_quantity AND p.status = 'active'
        ORDER BY i.quantity ASC
    """)
    for item in low_stock:
        severity = "critical" if item["quantity"] == 0 else "warning"
        alerts.append({
            "product_id": item["product_id"],
            "product_name": item["name"],
            "type": "low_stock",
            "message": f"{item['name']} is critically low ({item['quantity']} units, min {item['min_quantity']}).",
            "severity": severity,
            "current_qty": item["quantity"],
            "min_qty": item["min_quantity"],
            "timestamp": datetime.now().isoformat()
        })

    # 2. Overstock alerts
    overstock = query_dict("""
        SELECT i.product_id, p.name, i.quantity, i.max_quantity
        FROM inventory i
        JOIN products p ON i.product_id = p.product_id
        WHERE i.quantity >= i.max_quantity AND p.status = 'active'
        ORDER BY i.quantity DESC
    """)
    for item in overstock[:20]:
        alerts.append({
            "product_id": item["product_id"],
            "product_name": item["name"],
            "type": "overstock",
            "message": f"{item['name']} is overstocked ({item['quantity']} units, max {item['max_quantity']}).",
            "severity": "warning",
            "current_qty": item["quantity"],
            "max_qty": item["max_quantity"],
            "timestamp": datetime.now().isoformat()
        })

    # 3. Expiring soon alerts
    expiring = query_dict("""
        SELECT i.product_id, p.name, i.quantity, i.expiry_date,
               DATEDIFF(i.expiry_date, CURDATE()) as days_left
        FROM inventory i
        JOIN products p ON i.product_id = p.product_id
        WHERE i.expiry_date IS NOT NULL
          AND i.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
          AND p.status = 'active'
        ORDER BY i.expiry_date ASC
    """)
    for item in expiring:
        severity = "critical" if item["days_left"] <= 7 else "warning"
        alerts.append({
            "product_id": item["product_id"],
            "product_name": item["name"],
            "type": "expiring",
            "message": f"{item['name']} expires in {item['days_left']} days ({item['quantity']} units).",
            "severity": severity,
            "expiry_date": str(item["expiry_date"]),
            "days_until_expiry": item["days_left"],
            "timestamp": datetime.now().isoformat()
        })

    # 4. Sales drop detection (compare last 7 days vs previous 7)
    sales_drop = query_dict("""
        SELECT p.product_id, p.name,
               COALESCE(SUM(CASE WHEN s.sale_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
                             THEN si.quantity ELSE 0 END), 0) as recent_7,
               COALESCE(SUM(CASE WHEN s.sale_date >= DATE_SUB(CURDATE(), INTERVAL 14 DAY)
                                  AND s.sale_date < DATE_SUB(CURDATE(), INTERVAL 7 DAY)
                             THEN si.quantity ELSE 0 END), 0) as prev_7
        FROM products p
        LEFT JOIN sales_items si ON p.product_id = si.product_id
        LEFT JOIN sales s ON si.sale_id = s.sale_id
        WHERE p.status = 'active'
        GROUP BY p.product_id, p.name
        HAVING prev_7 > 0 AND recent_7 < prev_7 * 0.5
        ORDER BY (prev_7 - recent_7) DESC LIMIT 10
    """)
    for item in sales_drop:
        drop_pct = round((1 - item["recent_7"] / item["prev_7"]) * 100, 1)
        alerts.append({
            "product_id": item["product_id"],
            "product_name": item["name"],
            "type": "sales_drop",
            "message": f"{item['name']} sales dropped {drop_pct}% this week.",
            "severity": "warning",
            "recent_sales": int(item["recent_7"]),
            "previous_sales": int(item["prev_7"]),
            "drop_percentage": drop_pct,
            "timestamp": datetime.now().isoformat()
        })

    # 5. Dead stock alerts (no sales in 60+ days)
    dead_stock = query_dict("""
        SELECT p.product_id, p.name, COALESCE(i.quantity, 0) as stock_qty,
               DATEDIFF(CURDATE(), MAX(s.sale_date)) as days_no_sale
        FROM products p
        LEFT JOIN inventory i ON p.product_id = i.product_id
        LEFT JOIN sales_items si ON p.product_id = si.product_id
        LEFT JOIN sales s ON si.sale_id = s.sale_id
        WHERE p.status = 'active'
        GROUP BY p.product_id, p.name, i.quantity
        HAVING days_no_sale >= 60 AND stock_qty > 0
        ORDER BY days_no_sale DESC LIMIT 15
    """)
    for item in dead_stock:
        alerts.append({
            "product_id": item["product_id"],
            "product_name": item["name"],
            "type": "dead_stock",
            "message": f"{item['name']} has had no sales for {item['days_no_sale']} days ({item['stock_qty']} units in stock).",
            "severity": "info",
            "days_no_sale": item["days_no_sale"],
            "stock_qty": int(item["stock_qty"]),
            "timestamp": datetime.now().isoformat()
        })

    # Sort: critical first, then warning, then info
    severity_order = {"critical": 0, "warning": 1, "info": 2}
    alerts.sort(key=lambda a: severity_order.get(a["severity"], 3))

    summary = {
        "critical": sum(1 for a in alerts if a["severity"] == "critical"),
        "warning": sum(1 for a in alerts if a["severity"] == "warning"),
        "info": sum(1 for a in alerts if a["severity"] == "info"),
    }

    return {"alerts": alerts, "total": len(alerts), "summary": summary}


def save_alerts_to_db(alerts):
    """Persist alerts into the database alerts table."""
    count = 0
    for a in alerts.get("alerts", []):
        sql = """INSERT INTO alerts (product_id, type, message, severity, is_read, created_at)
                 VALUES (%s, %s, %s, %s, FALSE, NOW())"""
        if execute(sql, (a["product_id"], a["type"], a["message"], a["severity"])):
            count += 1
    return count
