import re
from datetime import datetime
from services.database import query_dict_one, query_dict


class Chatbot:
    def __init__(self):
        self.intents = [
            {
                "name": "greeting",
                "patterns": [r"^(hi|hello|hey|good morning|good evening|what'?s up|sup|howdy)\b"],
                "response": (
                    "Hello! I'm your Smart IMS AI assistant. I can help with:\n"
                    "\U0001f4e6 Stock checks, inventory levels\n"
                    "\U0001f4b0 Sales reports, revenue data\n"
                    "\U0001f3f7\ufe0f Product details, categories\n"
                    "\U0001f4ca AI predictions, trends, insights\n"
                    "\U0001f514 Alerts, notifications\n\n"
                    "What would you like to know?"
                ),
                "confidence": 0.95
            },
            {
                "name": "thank_you",
                "patterns": [r"\b(thank|thanks|appreciate|thx)\b"],
                "response": "You're welcome! Let me know if you need anything else about your inventory.",
                "confidence": 0.90
            },
            {
                "name": "goodbye",
                "patterns": [r"\b(bye|goodbye|see you|later|exit|quit)\b"],
                "response": "Goodbye! Feel free to come back anytime you need help with inventory management.",
                "confidence": 0.90
            },
            {
                "name": "who_are_you",
                "patterns": [r"\b(who are you|what are you|tell me about yourself|your name)\b"],
                "response": (
                    "I'm Smart IMS AI Assistant, your intelligent inventory management companion.\n"
                    "I can help monitor stock levels, analyze sales trends, provide restock predictions,\n"
                    "and give you actionable insights to optimize your inventory.\n\n"
                    "How can I help you today?"
                ),
                "confidence": 0.92
            },
            {
                "name": "capabilities",
                "patterns": [r"\b(what can you do|features|capabilities|functions|abilities)\b"],
                "response": (
                    "Here's everything I can help with:\n\n"
                    "\U0001f4e6 Stock Management - Check inventory levels, low stock, out-of-stock items\n"
                    "\U0001f4b0 Sales Reports - Revenue data, daily sales, transaction counts\n"
                    "\U0001f3f7\ufe0f Products - Product details, categories, barcodes\n"
                    "\U0001f52e AI Predictions - Restock recommendations, demand forecasting\n"
                    "\U0001f4ca Trend Analysis - Sales patterns, revenue forecasts, stock movement\n"
                    "\u26a0\ufe0f Alerts - Low stock warnings, expiring products, dead stock\n"
                    "\U0001f3af Recommendations - Cross-selling, frequently bought together\n\n"
                    "Try asking me: 'How is my stock?' or 'Show me today's sales'"
                ),
                "confidence": 0.93
            },
            {
                "name": "stock_level",
                "patterns": [
                    r"\b(how many|stock|inventory level|quantity.*left|available stock|on hand|current stock|overall stock|stock status)\b",
                    r"^(how is (the )?stock|show (me )?stock|stock report)"
                ],
                "response_template": (
                    "Here's the current stock status:\n"
                    "- Total products with low stock: {low_stock}\n"
                    "- Out of stock items: {out_of_stock}\n"
                    "- Total units in inventory: {total_units}\n\n"
                    "You can view detailed inventory in the Inventory section."
                ),
                "confidence": 0.85
            },
            {
                "name": "low_stock",
                "patterns": [r"\b(low stock|running low|almost out|reorder point|min stock|minimum quantity)\b"],
                "response_template": (
                    "Low stock items: {low_stock} products need reordering.\n\n"
                    "Visit the Inventory page and use the 'Low Stock' filter to see all items needing attention."
                ),
                "confidence": 0.87
            },
            {
                "name": "out_of_stock",
                "patterns": [r"\b(out of stock|no stock|sold out|unavailable|stockout|stock.?out)\b"],
                "response_template": (
                    "Currently {out_of_stock} products are out of stock.\n\n"
                    "Check the Inventory section to review and restock these items."
                ),
                "confidence": 0.88
            },
            {
                "name": "sales_today",
                "patterns": [
                    r"\b(today'?s sales|sales today|revenue today|today'?s revenue|today.*earn)\b",
                    r"^(how (much|many).*today|today.*sale)"
                ],
                "response_template": (
                    "Today's sales summary:\n"
                    "- Total revenue: ${revenue:.2f}\n"
                    "- Transactions: {count}\n\n"
                    "Visit the Dashboard for real-time sales tracking."
                ),
                "confidence": 0.90
            },
            {
                "name": "sales_period",
                "patterns": [
                    r"\b(sales (this|last|past) (week|month|year)|weekly sales|monthly revenue|this month'?s sale|last month sale)\b",
                    r"(revenue|sale|earning) (this|last|past) (week|month|year)"
                ],
                "response": (
                    "I can help you view historical sales data. Visit:\n"
                    "- Dashboard for quick revenue overview\n"
                    "- Reports section for detailed sales reports\n"
                    "- AI Insights for sales trend analysis and forecasting"
                ),
                "confidence": 0.85
            },
            {
                "name": "sales_general",
                "patterns": [
                    r"\b(total sales|total revenue|all sales|sales report|revenue report|earning report)\b",
                    r"^(how are sales|show (me )?(sales|revenue)|sales (overview|summary))"
                ],
                "response": (
                    "You can view comprehensive sales data:\n"
                    "- Dashboard: real-time revenue and transaction counts\n"
                    "- Reports: daily, weekly, and monthly breakdowns\n"
                    "- Charts: visual trend analysis and comparisons\n"
                    "- Top-selling products and category performance"
                ),
                "confidence": 0.83
            },
            {
                "name": "product_search",
                "patterns": [
                    r"\b(lookup|search.*product|find.*product|product.*detail|tell me about)\b",
                    r"\b(how much is|what is the price|price of)\b"
                ],
                "response": (
                    "You can search for products in the Products section. Each product has:\n"
                    "- Name, category, barcode, and SKU\n"
                    "- Unit price and cost price\n"
                    "- Current stock quantity and reorder level\n"
                    "- Status (active/inactive)"
                ),
                "confidence": 0.82
            },
            {
                "name": "product_info",
                "patterns": [
                    r"\b(product|category|barcode|sku|item)\b",
                    r"^(what products|list products)"
                ],
                "response": (
                    "The Products section manages:\n"
                    "- Product catalog with categories\n"
                    "- Barcode and SKU tracking\n"
                    "- Pricing (unit price, cost price)\n"
                    "- Stock reorder levels\n"
                    "- Product images and descriptions"
                ),
                "confidence": 0.72
            },
            {
                "name": "prediction",
                "patterns": [
                    r"\b(predict|forecast|future trend|upcoming demand|expected|projected)\b",
                    r"^(what.*predict|show.*predict|demand.*(future|next))"
                ],
                "response": (
                    "Our AI prediction engine provides:\n"
                    "\U0001f52e Restock predictions - optimal reorder timing and quantities\n"
                    "\U0001f4c8 Sales trend forecasting - 7-day revenue outlook\n"
                    "\U0001f4ca Stock analysis - fast, slow, and dead stock classification\n\n"
                    "Visit the AI Dashboard to view all predictions and forecasts."
                ),
                "confidence": 0.88
            },
            {
                "name": "restock",
                "patterns": [
                    r"\b(restock|reorder|order more|buy more|when to order|how much to order)\b",
                    r"(replenish|refill|stock up)"
                ],
                "response": (
                    "Restock Prediction analyzes sales history to recommend:\n"
                    "- Optimal reorder quantities\n"
                    "- Safety stock levels\n"
                    "- Predicted weekly demand\n"
                    "- Estimated days until stockout\n\n"
                    "Go to AI Dashboard > Restock Predictions to see recommendations."
                ),
                "confidence": 0.87
            },
            {
                "name": "alerts",
                "patterns": [
                    r"\b(alert|notification|warning|notify|notifications)\b",
                    r"^(any (alerts|notifications)|show alerts)"
                ],
                "response": (
                    "Smart alerts are generated for:\n"
                    "\u26a0\ufe0f Low stock and out-of-stock items\n"
                    "\U0001f4e6 Overstocked products\n"
                    "\u23f3 Expiring products (within 30 days)\n"
                    "\U0001f4c9 Sudden sales drops\n"
                    "\u26d4 Dead stock (no sales in 60+ days)\n\n"
                    "Check the Alerts page for real-time notifications."
                ),
                "confidence": 0.85
            },
            {
                "name": "stock_analysis",
                "patterns": [
                    r"\b(fast moving|slow moving|dead stock|stock analysis|stock velocity|movement)\b",
                    r"^(analyze|classify) stock"
                ],
                "response": (
                    "Stock classification by sales velocity:\n"
                    "\u26a1 Fast moving - top 40% of sales velocity\n"
                    "\U0001f3c3 Slow moving - 20-40% velocity\n"
                    "\u274c Dead stock - below 20% velocity (no sales in 60+ days)\n\n"
                    "Run the analysis in AI Dashboard > Stock Analysis."
                ),
                "confidence": 0.88
            },
            {
                "name": "recommendation",
                "patterns": [
                    r"\b(recommend|cross.?sell|bundle|frequently.*together|also.*bought|suggestion)\b",
                    r"^(what.*recommend|suggest)"
                ],
                "response": (
                    "The Recommendation Engine analyzes purchase patterns:\n"
                    "- Frequently bought together products\n"
                    "- Cross-selling opportunities\n"
                    "- Top-selling product combinations\n"
                    "- Related item suggestions"
                ),
                "confidence": 0.82
            },
            {
                "name": "trend",
                "patterns": [
                    r"\b(trend|direction|increasing|decreasing|going up|going down|sales pattern)\b",
                    r"^(how is (business|performance)|market trend)"
                ],
                "response": (
                    "Sales trends are analyzed by our AI engine:\n"
                    "- Upward, downward, or flat trend detection\n"
                    "- 7-day revenue forecast\n"
                    "- Day-of-week patterns (weekday vs weekend)\n"
                    "- Seasonal variations\n\n"
                    "Visit AI Dashboard > Sales Trends for complete analysis."
                ),
                "confidence": 0.84
            },
            {
                "name": "top_products",
                "patterns": [
                    r"\b(top (selling|product|item)|best seller|most popular|highest selling)\b",
                    r"^(what.*(top|best|popular)|leading product)"
                ],
                "response": (
                    "You can find top-selling products in:\n"
                    "- Dashboard: top products widget\n"
                    "- Reports: sales by product report\n"
                    "- AI Insights: fast-moving stock analysis"
                ),
                "confidence": 0.85
            },
            {
                "name": "profit",
                "patterns": [
                    r"\b(profit|margin|cost|expense|spending)\b",
                    r"^(how (profitable|much profit)|profit margin)"
                ],
                "response": (
                    "Profit and margin data is available in:\n"
                    "- Reports section: profit & loss statements\n"
                    "- Products section: cost vs selling price\n"
                    "- Dashboard: revenue overview with cost analysis"
                ),
                "confidence": 0.82
            },
            {
                "name": "time_info",
                "patterns": [r"\b(current (time|date|day)|what time|today'?s date|what day)\b"],
                "response": (
                    "The current time is {time}. Today is {date}.\n\n"
                    "How can I help you with your inventory?"
                ),
                "confidence": 0.90
            },
        ]
        self.fallback_response = (
            "I'm not sure I understand. Here's what I can help with:\n\n"
            "\U0001f4e6 Stock levels: 'How is my stock?'\n"
            "\U0001f4b0 Sales: 'Show me today's sales'\n"
            "\U0001f3f7\ufe0f Products: 'Tell me about products'\n"
            "\U0001f52e Predictions: 'What are the predictions?'\n"
            "\u26a0\ufe0f Alerts: 'Any alerts?'\n\n"
            "Type 'help' or 'capabilities' to see all features."
        )
        self.fallback_confidence = 0.40
        self._compile_patterns()

    def _compile_patterns(self):
        for intent in self.intents:
            compiled = []
            for p in intent["patterns"]:
                try:
                    compiled.append(re.compile(p, re.IGNORECASE))
                except re.error:
                    pass
            intent["_compiled"] = compiled

    def process_message(self, message, user_id=0):
        message_clean = message.lower().strip()
        if not message_clean:
            return {
                "response": "Please type a message. I'm here to help with inventory, sales, and more!",
                "intent": "empty",
                "confidence": 0.50
            }
        matched_intent = None
        highest_conf = 0
        best_score = 0
        for intent in self.intents:
            for pattern in intent["_compiled"]:
                m = pattern.search(message_clean)
                if m:
                    match_len = len(m.group(0))
                    specificity = match_len / max(len(message_clean), 1)
                    score = intent["confidence"] + specificity * 0.1
                    if score > best_score:
                        best_score = score
                        highest_conf = intent["confidence"]
                        matched_intent = intent
                    break

        if matched_intent:
            response = matched_intent.get("response_template") or matched_intent["response"]

            if "response_template" in matched_intent:
                response = self._fill_template(matched_intent["name"], response)

            if matched_intent["name"] == "time_info":
                now = datetime.now()
                response = response.format(
                    time=now.strftime("%I:%M %p"),
                    date=now.strftime("%A, %B %d, %Y")
                )

            return {
                "response": response,
                "intent": matched_intent["name"],
                "confidence": round(highest_conf, 2)
            }

        return {
            "response": self.fallback_response,
            "intent": "unknown",
            "confidence": self.fallback_confidence
        }

    def _fill_template(self, intent, template):
        try:
            if intent == "sales_today":
                data = query_dict_one(
                    "SELECT COALESCE(SUM(grand_total),0) as revenue, COUNT(*) as count "
                    "FROM sales WHERE DATE(sale_date) = CURDATE()")
                if data:
                    return template.format(revenue=float(data["revenue"]), count=int(data["count"]))
            elif intent in ("stock_level", "low_stock", "out_of_stock"):
                data = query_dict_one("""
                    SELECT
                        COALESCE(SUM(CASE WHEN i.quantity <= i.min_quantity AND i.quantity > 0 THEN 1 ELSE 0 END), 0) as low_stock,
                        COALESCE(SUM(CASE WHEN i.quantity = 0 THEN 1 ELSE 0 END), 0) as out_of_stock,
                        COALESCE(SUM(i.quantity), 0) as total_units
                    FROM inventory i
                    JOIN products p ON i.product_id = p.product_id
                    WHERE p.status = 'active'
                """)
                if data:
                    return template.format(
                        low_stock=int(data["low_stock"]),
                        out_of_stock=int(data["out_of_stock"]),
                        total_units=int(data["total_units"])
                    )
        except Exception as e:
            print(f"[Chatbot] Template fill error: {e}")

        return (template.replace("{low_stock}", "N/A")
                .replace("{out_of_stock}", "N/A")
                .replace("{total_units}", "N/A")
                .replace("{revenue:.2f}", "N/A")
                .replace("{count}", "N/A"))


chatbot = Chatbot()
