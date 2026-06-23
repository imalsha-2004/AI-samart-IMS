import os
from dotenv import load_dotenv

env_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), ".env")
load_dotenv(env_path)

MODELS_DIR = os.path.join(os.path.dirname(__file__), "models")
SAMPLE_DATA_DIR = os.path.join(os.path.dirname(__file__), "sample_data")

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", ""),
    "database": os.getenv("DB_NAME", "smart_ims"),
}

FLASK_PORT = int(os.getenv("FLASK_PORT", "5000"))
FLASK_HOST = "0.0.0.0"
FLASK_DEBUG = True

RESTOCK_CONFIDENCE_BASE = 0.5
RESTOCK_CONFIDENCE_PER_POINT = 0.0075
SAFETY_STOCK_DAYS = 3
TREND_WINDOW_DAYS = 90
DEFAULT_CONFIDENCE = 0.6

FEATURES_RESTOCK = ["avg_daily_sales", "sales_std", "current_stock",
                    "min_stock", "days_since_last_sale", "price", "cost"]
FEATURES_TREND = ["day_sin", "day_cos", "month_sin", "month_cos",
                   "weekend", "day_of_week", "week_of_year"]
FEATURES_CLASSIFIER = ["total_sold", "sale_count", "avg_qty_per_sale",
                        "recency_days", "stock_turnover", "price"]

os.makedirs(MODELS_DIR, exist_ok=True)
os.makedirs(SAMPLE_DATA_DIR, exist_ok=True)
