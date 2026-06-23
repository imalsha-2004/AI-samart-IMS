"""Run all model training scripts and generate sample data.
Usage:
    python training/run_all_training.py          (from ai/ directory)
    python ai/training/run_all_training.py       (from project root)
"""

import os
import sys
import subprocess

DIR = os.path.dirname(os.path.abspath(__file__))
PARENT = os.path.dirname(DIR)
SCRIPTS = [
    ("1/4 Generating sample datasets", os.path.join(PARENT, "sample_data", "generated_sample_data.py")),
    ("2/4 Training restock prediction model", os.path.join(DIR, "train_restock.py")),
    ("3/4 Training sales trend forecasting model", os.path.join(DIR, "train_trend.py")),
    ("4/4 Training stock classifier model", os.path.join(DIR, "train_classifier.py")),
]


def main():
    print("\n" + "=" * 55)
    print("  Smart IMS - Complete Model Training Pipeline")
    print("=" * 55)

    for label, script in SCRIPTS:
        print(f"\n  [{label}]")
        result = subprocess.run([sys.executable, script], capture_output=False, cwd=PARENT)
        if result.returncode != 0:
            print(f"  FAILED (exit code {result.returncode})")
            sys.exit(1)
        print("  Done!")

    print("\n" + "=" * 55)
    print("  All models trained successfully!")
    print("=" * 55)
    print("\nGenerated files:")
    print("  sample_data/products.csv")
    print("  sample_data/inventory.csv")
    print("  sample_data/sales_history.csv")
    print("  sample_data/sales_items.csv")
    print("  models/restock_model.pkl")
    print("  models/scaler.pkl")
    print("  models/trend_model.pkl")
    print("  models/stock_classifier.pkl")
    print("\nStart the AI server: python ai/app.py")
    print("Run API tests:      python ai/api_tests/test_api.py")


if __name__ == "__main__":
    main()
