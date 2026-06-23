"""Generate sample CSV datasets for AI model training and testing."""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random
import os

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))

CATEGORIES = [
    "Electronics", "Clothing", "Food & Beverages", "Office Supplies",
    "Health & Beauty", "Home & Garden", "Sports & Outdoors", "Books & Media"
]

PRODUCT_TEMPLATES = [
    ("Wireless Headphones", 79.99, 45.00, "Electronics"),
    ("Smartphone Case", 19.99, 8.00, "Electronics"),
    ("USB-C Charger", 24.99, 12.00, "Electronics"),
    ("Bluetooth Speaker", 49.99, 28.00, "Electronics"),
    ("Laptop Stand", 39.99, 18.00, "Electronics"),
    ("Cotton T-Shirt", 29.99, 12.00, "Clothing"),
    ("Denim Jeans", 59.99, 28.00, "Clothing"),
    ("Winter Jacket", 129.99, 65.00, "Clothing"),
    ("Running Shoes", 89.99, 45.00, "Clothing"),
    ("Wool Scarf", 24.99, 10.00, "Clothing"),
    ("Green Tea (50 pack)", 14.99, 6.00, "Food & Beverages"),
    ("Organic Coffee Beans", 22.99, 11.00, "Food & Beverages"),
    ("Dark Chocolate Bar", 5.99, 2.50, "Food & Beverages"),
    ("Almond Milk (6 pack)", 18.99, 9.00, "Food & Beverages"),
    ("Protein Bars (12 pack)", 28.99, 15.00, "Food & Beverages"),
    ("A4 Printer Paper", 12.99, 6.00, "Office Supplies"),
    ("Ballpoint Pens (50)", 8.99, 3.50, "Office Supplies"),
    ("Sticky Notes (12 pk)", 6.99, 2.50, "Office Supplies"),
    ("Desk Organizer", 34.99, 18.00, "Office Supplies"),
    ("Whiteboard Markers", 9.99, 4.00, "Office Supplies"),
    ("Face Moisturizer", 24.99, 12.00, "Health & Beauty"),
    ("Shampoo (500ml)", 16.99, 8.00, "Health & Beauty"),
    ("Toothpaste (3 pk)", 11.99, 5.00, "Health & Beauty"),
    ("Hand Sanitizer", 7.99, 3.00, "Health & Beauty"),
    ("Vitamin C Supplement", 19.99, 9.00, "Health & Beauty"),
    ("Indoor Plant Pot", 44.99, 22.00, "Home & Garden"),
    ("Scented Candle", 19.99, 8.00, "Home & Garden"),
    ("Throw Pillow", 29.99, 14.00, "Home & Garden"),
    ("Garden Tool Set", 54.99, 30.00, "Home & Garden"),
    ("LED String Lights", 16.99, 7.00, "Home & Garden"),
    ("Yoga Mat", 34.99, 18.00, "Sports & Outdoors"),
    ("Water Bottle (1L)", 14.99, 6.00, "Sports & Outdoors"),
    ("Resistance Bands Set", 24.99, 12.00, "Sports & Outdoors"),
    ("Camping Tent", 199.99, 110.00, "Sports & Outdoors"),
    ("Fitness Tracker", 59.99, 32.00, "Sports & Outdoors"),
    ("Mystery Novel", 14.99, 7.00, "Books & Media"),
    ("Cookbook", 29.99, 15.00, "Books & Media"),
    ("Notebook Journal", 12.99, 5.00, "Books & Media"),
    ("Art Print (framed)", 49.99, 22.00, "Books & Media"),
    ("Puzzle (1000 pcs)", 19.99, 9.00, "Books & Media"),
]

LOCATIONS = ["Warehouse A", "Warehouse B", "Warehouse C", "Store Front"]
PAYMENT_METHODS = ["cash", "card", "online"]
STATUSES = ["active", "active", "active", "inactive"]


def generate_products_csv(num_products=63):
    """Generate product catalog."""
    random.seed(42)
    np.random.seed(42)
    products = []
    for i, (name, price, cost, cat) in enumerate(PRODUCT_TEMPLATES[:num_products]):
        barcode = f"{random.randint(100,999)}-{random.randint(1000,9999)}-{random.randint(100,999)}"
        sku = f"SKU-{str(i+1).zfill(4)}"
        status = "active"
        products.append({
            "product_id": i + 1,
            "name": name,
            "category": cat,
            "barcode": barcode,
            "sku": sku,
            "unit_price": price,
            "cost_price": cost,
            "reorder_level": random.randint(5, 30),
            "status": status
        })
    df = pd.DataFrame(products)
    df.to_csv(os.path.join(OUTPUT_DIR, "products.csv"), index=False)
    print(f"Generated {len(products)} products -> products.csv")
    return df


def generate_inventory_csv(products_df):
    """Generate inventory records for each product."""
    random.seed(42)
    np.random.seed(42)
    records = []
    for _, p in products_df.iterrows():
        base_qty = max(0, int(np.random.normal(80, 40)))
        min_qty = int(p["reorder_level"]) if p["reorder_level"] > 0 else 10
        max_qty = base_qty * 3 if base_qty > 0 else 300
        records.append({
            "product_id": int(p["product_id"]),
            "product_name": p["name"],
            "quantity": base_qty,
            "min_quantity": min_qty,
            "max_quantity": max(max_qty, min_qty * 2),
            "reorder_qty": min_qty * 2,
            "location": random.choice(LOCATIONS),
            "expiry_date": None if random.random() > 0.4 else (
                    datetime.now() + timedelta(days=random.randint(-30, 365))
            ).strftime("%Y-%m-%d")
        })
    df = pd.DataFrame(records)
    df.to_csv(os.path.join(OUTPUT_DIR, "inventory.csv"), index=False)
    print(f"Generated {len(records)} inventory records -> inventory.csv")
    return df


def generate_sales_csv(products_df, num_sales=1500):
    """Generate realistic sales history."""
    random.seed(42)
    np.random.seed(42)
    sales = []
    items = []
    product_ids = products_df["product_id"].tolist()
    prices = products_df.set_index("product_id")["unit_price"].to_dict()

    # Create seasonal patterns
    start_date = datetime.now() - timedelta(days=120)
    day_weights = {i: 1.0 for i in range(7)}
    # Weekends get 30% more sales
    for d in [5, 6]:
        day_weights[d] = 1.3
    # Mid-week dip
    day_weights[3] = 0.85

    # Product popularity weights (some products sell more)
    popularity = {pid: np.random.exponential(1.5) for pid in product_ids}

    sale_id = 1
    for day_offset in range(120):
        current_date = start_date + timedelta(days=day_offset)
        dow = current_date.weekday()
        # Random number of sales per day (3-15)
        daily_sales_count = int(np.random.poisson(8 * day_weights[dow]))
        daily_sales_count = max(3, min(daily_sales_count, 20))

        for _ in range(daily_sales_count):
            num_items = random.choices([1, 2, 3, 4], weights=[40, 30, 20, 10])[0]
            chosen = random.choices(product_ids, weights=[popularity[p] for p in product_ids], k=num_items)
            total = 0
            for pid in set(chosen):
                qty = random.choices([1, 2, 3, 4, 5], weights=[40, 25, 15, 12, 8])[0]
                price = prices[pid]
                total += qty * price
                items.append({
                    "item_id": len(items) + 1,
                    "sale_id": sale_id,
                    "product_id": pid,
                    "quantity": qty,
                    "unit_price": price,
                    "total_price": qty * price
                })
            discount = round(total * random.choice([0, 0, 0, 0.05, 0.1, 0.15]), 2)
            tax = round((total - discount) * 0.08, 2)
            grand = round(total - discount + tax, 2)
            sales.append({
                "sale_id": sale_id,
                "invoice_number": f"INV-{current_date.strftime('%Y%m%d')}-{str(_+1).zfill(4)}",
                "customer_name": random.choice(["Alice", "Bob", "Charlie", "Diana", "Eve", "Frank", "Grace", "Hank"]),
                "total_amount": round(total, 2),
                "discount": discount,
                "tax": tax,
                "grand_total": grand,
                "payment_method": random.choice(PAYMENT_METHODS),
                "sale_date": current_date.strftime("%Y-%m-%d %H:%M:%S")
            })
            sale_id += 1

    sales_df = pd.DataFrame(sales)
    items_df = pd.DataFrame(items)

    sales_df.to_csv(os.path.join(OUTPUT_DIR, "sales_history.csv"), index=False)
    items_df.to_csv(os.path.join(OUTPUT_DIR, "sales_items.csv"), index=False)
    print(f"Generated {len(sales_df)} sales + {len(items_df)} items -> CSV files")
    return sales_df, items_df


if __name__ == "__main__":
    print("=" * 50)
    print("Smart IMS - Sample Data Generator")
    print("=" * 50)
    products = generate_products_csv(63)
    inventory = generate_inventory_csv(products)
    sales, items = generate_sales_csv(products, 1500)
    print("\nAll sample datasets generated successfully!")
    print(f"  Products: {len(products)}")
    print(f"  Inventory: {len(inventory)}")
    print(f"  Sales: {len(sales)}")
    print(f"  Sales Items: {len(items)}")
