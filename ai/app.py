from flask import Flask, jsonify, request, send_file
from flask_cors import CORS
from datetime import datetime

from config import FLASK_HOST, FLASK_PORT, FLASK_DEBUG
from services.predictor import predict_restock, predict_all_restock
from services.forecaster import analyze_trends
from services.analyzer import analyze_stock
from services.recommender import get_recommendations, get_product_recommendations
from services.alerter import generate_alerts, save_alerts_to_db
from services.chatbot import chatbot
from services.reporter import fetch_all_data, generate_charts, generate_report
from services.database import query_dict, query_dict_one

app = Flask(__name__)
CORS(app)

VERSION = "3.0"
START_TIME = datetime.now()


@app.route("/health", methods=["GET"])
def health_check():
    uptime = (datetime.now() - START_TIME).total_seconds()
    return jsonify({
        "status": "healthy",
        "service": "Smart IMS AI Engine",
        "version": VERSION,
        "uptime_seconds": int(uptime),
        "timestamp": datetime.now().isoformat()
    })


# ========== RESTOCK PREDICTION ==========

@app.route("/predict/restock/<int:product_id>", methods=["GET"])
def restock_prediction(product_id):
    try:
        result = predict_restock(product_id)
        if "status" in result:
            return jsonify(result), result["status"]
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/predict/restock/all", methods=["GET"])
def all_restock_predictions():
    try:
        result = predict_all_restock()
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== SALES TREND FORECASTING ==========

@app.route("/analyze-trends", methods=["GET"])
def sales_trends():
    try:
        result = analyze_trends()
        if "status" in result:
            return jsonify(result), result["status"]
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== STOCK ANALYSIS (FAST/SLOW/DEAD) ==========

@app.route("/analyze-stock", methods=["GET"])
def stock_analysis():
    try:
        result = analyze_stock()
        if "status" in result:
            return jsonify(result), result["status"]
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== RECOMMENDATION ENGINE ==========

@app.route("/recommendations", methods=["GET"])
def recommendations():
    try:
        result = get_recommendations()
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/recommendations/<int:product_id>", methods=["GET"])
def product_recommendations(product_id):
    try:
        result = get_product_recommendations(product_id)
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== INTELLIGENT ALERT GENERATION ==========

@app.route("/alerts/generate", methods=["GET"])
def generate_intelligent_alerts():
    try:
        result = generate_alerts()
        return jsonify(result)
    except Exception as e:
        return jsonify({"error": str(e)}), 500


@app.route("/alerts/save", methods=["POST"])
def save_generated_alerts():
    try:
        alerts = generate_alerts()
        count = save_alerts_to_db(alerts)
        return jsonify({
            "saved": count,
            "total_generated": alerts["total"],
            "message": f"Saved {count} alerts to database"
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== AI CHATBOT ==========

@app.route("/chat", methods=["POST"])
def chat():
    try:
        data = request.get_json()
        if not data or "message" not in data:
            return jsonify({"response": "Please provide a message.", "intent": "error", "confidence": 0})

        user_message = data["message"]
        user_id = data.get("user_id", 0)
        result = chatbot.process_message(user_message, user_id)
        return jsonify(result)
    except Exception as e:
        return jsonify({"response": f"Sorry, an error occurred: {str(e)}", "intent": "error", "confidence": 0})


# ========== EXPIRY PREDICTION ==========

@app.route("/predict/expiry", methods=["GET"])
def expiry_prediction():
    try:
        expiring = query_dict("""
            SELECT i.*, p.name as product_name,
                   DATEDIFF(i.expiry_date, CURDATE()) as days_until_expiry
            FROM inventory i
            JOIN products p ON i.product_id = p.product_id
            WHERE i.expiry_date IS NOT NULL
              AND i.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
              AND p.status = 'active'
            ORDER BY i.expiry_date ASC
        """)
        return jsonify({
            "expiring_soon_count": len(expiring),
            "items": [{
                "product_id": e["product_id"],
                "product_name": e["product_name"],
                "quantity": e["quantity"],
                "expiry_date": str(e["expiry_date"]),
                "days_until_expiry": e["days_until_expiry"],
                "severity": "critical" if e["days_until_expiry"] <= 7 else "warning"
            } for e in expiring],
            "generated_at": datetime.now().isoformat()
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== AI POWERED DASHBOARD SUMMARY ==========

@app.route("/dashboard", methods=["GET"])
def ai_dashboard_summary():
    try:
        return jsonify({
            "restock": predict_all_restock(),
            "trends": analyze_trends(),
            "stock_analysis": analyze_stock(),
            "alerts": generate_alerts(),
            "generated_at": datetime.now().isoformat()
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== PRODUCT PRICE OPTIMIZATION ==========

@app.route("/optimize-price/<int:product_id>", methods=["GET"])
def price_optimization(product_id):
    try:
        product = query_dict_one(
            "SELECT p.product_id, p.name, p.unit_price, p.cost_price, "
            "COALESCE(AVG(si.unit_price), p.unit_price) as avg_sale_price, "
            "COALESCE(SUM(si.quantity), 0) as total_sold "
            "FROM products p "
            "LEFT JOIN sales_items si ON p.product_id = si.product_id "
            "LEFT JOIN sales s ON si.sale_id = s.sale_id "
            "WHERE p.product_id = %s GROUP BY p.product_id", (product_id,))

        if not product:
            return jsonify({"error": "Product not found"}), 404

        price = float(product["unit_price"])
        cost = float(product["cost_price"])
        margin = round((price - cost) / price * 100, 1) if price > 0 else 0

        rec_price_low = round(cost * 1.15, 2)
        rec_price_mid = round(cost * 1.35, 2)
        rec_price_high = round(cost * 1.60, 2)

        return jsonify({
            "product_id": product["product_id"],
            "product_name": product["name"],
            "current_price": price,
            "cost_price": cost,
            "current_margin_pct": margin,
            "suggested_prices": {
                "minimum": rec_price_low,
                "recommended": rec_price_mid,
                "premium": rec_price_high
            },
            "suggested_margins": {
                "minimum": 15.0,
                "recommended": 35.0,
                "premium": 60.0
            },
            "message": f"Recommended price: ${rec_price_mid} ({(rec_price_mid-cost)/cost*100:.0f}% margin)"
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== DEMAND FORECAST ==========

@app.route("/forecast/demand", methods=["GET"])
def demand_forecast():
    try:
        days = request.args.get("days", 30, type=int)
        products = query_dict("""
            SELECT p.product_id, p.name,
                   COALESCE(SUM(si.quantity), 0) as total_sold,
                   COUNT(DISTINCT s.sale_id) as sale_count
            FROM products p
            LEFT JOIN sales_items si ON p.product_id = si.product_id
            LEFT JOIN sales s ON si.sale_id = s.sale_id
            WHERE p.status = 'active'
            GROUP BY p.product_id, p.name
            ORDER BY total_sold DESC
        """)
        for p in products:
            p["forecasted_demand"] = int(p["total_sold"] / max(days, 1) * 30)

        return jsonify({
            "forecast_period_days": days,
            "products": [{
                "product_id": p["product_id"],
                "name": p["name"],
                "historical_sales": int(p["total_sold"]),
                "sale_count": int(p["sale_count"]),
                "forecasted_monthly_demand": p["forecasted_demand"]
            } for p in products[:30]],
            "generated_at": datetime.now().isoformat()
        })
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== PDF REPORT GENERATION ==========

@app.route("/report", methods=["GET"])
def generate_pdf_report():
    try:
        data = fetch_all_data()
        charts = generate_charts(data)
        pdf_buf = generate_report(data, charts)
        return send_file(
            pdf_buf,
            mimetype="application/pdf",
            as_attachment=True,
            download_name=f"inventory_report_{datetime.now().strftime('%Y%m%d_%H%M')}.pdf"
        )
    except Exception as e:
        return jsonify({"error": str(e)}), 500


# ========== ERROR HANDLER ==========

@app.errorhandler(404)
def not_found(e):
    return jsonify({"error": "Endpoint not found", "available_endpoints": [
        "/health",
        "/predict/restock/<product_id>",
        "/predict/restock/all",
        "/analyze-trends",
        "/analyze-stock",
        "/recommendations",
        "/recommendations/<product_id>",
        "/alerts/generate",
        "/alerts/save",
        "/chat",
        "/predict/expiry",
        "/dashboard",
        "/optimize-price/<product_id>",
        "/forecast/demand",
        "/report"
    ]}), 404


@app.errorhandler(500)
def server_error(e):
    return jsonify({"error": "Internal server error", "message": str(e)}), 500


if __name__ == "__main__":
    print("=" * 55)
    print("  Smart IMS AI Engine v" + VERSION)
    print("  AI-Powered Inventory Management")
    print("=" * 55)
    print(f"\nEndpoints:")
    endpoints = [
        ("GET", "/health", "Health check"),
        ("GET", "/predict/restock/<id>", "Restock prediction for product"),
        ("GET", "/predict/restock/all", "Restock predictions for all products"),
        ("GET", "/analyze-trends", "Sales trend analysis & forecasting"),
        ("GET", "/analyze-stock", "Fast/slow/dead stock analysis"),
        ("GET", "/recommendations", "Frequently bought together analysis"),
        ("GET", "/recommendations/<id>", "Recommendations for a product"),
        ("GET", "/alerts/generate", "Generate intelligent alerts"),
        ("POST", "/alerts/save", "Generate and save alerts to DB"),
        ("POST", "/chat", "AI chatbot conversation"),
        ("GET", "/predict/expiry", "Expiry date predictions"),
        ("GET", "/dashboard", "Full AI dashboard summary"),
        ("GET", "/optimize-price/<id>", "Price optimization suggestions"),
        ("GET", "/forecast/demand", "Demand forecasting"),
        ("GET", "/report", "Generate comprehensive PDF report"),
    ]
    for method, path, desc in endpoints:
        print(f"  {method:<6} {path:<35} {desc}")
    print(f"\nStarting server on {FLASK_HOST}:{FLASK_PORT}...")
    app.run(host=FLASK_HOST, port=FLASK_PORT, debug=FLASK_DEBUG)
