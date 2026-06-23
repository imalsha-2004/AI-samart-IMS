"""Test all AI Flask API endpoints.

Usage:
    python api_tests/test_api.py              # Test all endpoints
    python api_tests/test_api.py --url http://localhost:5000
    python api_tests/test_api.py --endpoint health  # Test specific endpoint
"""

import requests
import json
import sys
import time

BASE_URL = "http://localhost:5000"


def test_endpoint(method, path, desc, data=None, expect_status=200):
    url = f"{BASE_URL}{path}"
    try:
        if method == "GET":
            resp = requests.get(url, timeout=10)
        else:
            resp = requests.post(url, json=data, timeout=10)

        status = resp.status_code
        ok = status == expect_status
        icon = "\u2713" if ok else "\u2717"
        print(f"  {icon} [{status}] {method} {path}")
        if not ok:
            print(f"      Expected {expect_status}, got {status}")
            print(f"      Response: {resp.text[:200]}")

        try:
            body = resp.json()
            return ok, body
        except Exception:
            return ok, resp.text

    except requests.exceptions.ConnectionError:
        print(f"  \u2717 [ERR] {method} {path} - Connection refused (is server running?)")
        return False, None
    except Exception as e:
        print(f"  \u2717 [ERR] {method} {path} - {e}")
        return False, None


def run_tests():
    print("\n" + "=" * 55)
    print("  Smart IMS AI Engine - API Tests")
    print("=" * 55)

    # Test health endpoint first
    ok, body = test_endpoint("GET", "/health", "Health check")
    if ok and body:
        print(f"    Service: {body.get('service', 'N/A')}")
        print(f"    Version: {body.get('version', 'N/A')}")
        print(f"    Status:  {body.get('status', 'N/A')}")
    else:
        print("\n  Server not reachable. Start with: python ai/app.py")
        return

    print("\n--- Restock Predictions ---")
    test_endpoint("GET", "/predict/restock/1", "Restock prediction (product 1)")
    test_endpoint("GET", "/predict/restock/999", "Restock prediction (invalid ID)",
                  expect_status=404)
    test_endpoint("GET", "/predict/restock/all", "All restock predictions")

    print("\n--- Sales Trend Forecasting ---")
    ok, body = test_endpoint("GET", "/analyze-trends", "Sales trend analysis")

    print("\n--- Stock Analysis ---")
    ok, body = test_endpoint("GET", "/analyze-stock", "Fast/slow/dead stock analysis")
    if ok and body and "fast_moving_count" in body:
        print(f"    Fast: {body['fast_moving_count']} | Slow: {body['slow_moving_count']} | "
              f"Dead: {body['dead_stock_count']}")

    print("\n--- Recommendation Engine ---")
    ok, body = test_endpoint("GET", "/recommendations", "Frequently bought together")
    if ok and body:
        print(f"    Total combinations: {body.get('total_combinations', 'N/A')}")
    test_endpoint("GET", "/recommendations/1", "Product recommendations")

    print("\n--- Intelligent Alerts ---")
    ok, body = test_endpoint("GET", "/alerts/generate", "Generate alerts")
    if ok and body:
        print(f"    Total alerts: {body.get('total', 0)}")
        summary = body.get("summary", {})
        if summary:
            print(f"    Critical: {summary.get('critical', 0)} | "
                  f"Warning: {summary.get('warning', 0)} | "
                  f"Info: {summary.get('info', 0)}")

    print("\n--- AI Chatbot ---")
    test_endpoint("POST", "/chat", "Chatbot greeting",
                  data={"message": "Hello", "user_id": 1})
    test_endpoint("POST", "/chat", "Chatbot stock query",
                  data={"message": "How is my inventory?", "user_id": 1})
    test_endpoint("POST", "/chat", "Chatbot sales query",
                  data={"message": "What are today's sales?", "user_id": 1})
    test_endpoint("POST", "/chat", "Chatbot help",
                  data={"message": "What can you do?", "user_id": 1})
    test_endpoint("POST", "/chat", "Chatbot empty message",
                  data={}, expect_status=200)

    print("\n--- Expiry Predictions ---")
    test_endpoint("GET", "/predict/expiry", "Expiry predictions")

    print("\n--- Price Optimization ---")
    test_endpoint("GET", "/optimize-price/1", "Price optimization product 1")
    test_endpoint("GET", "/optimize-price/999", "Price optimization invalid ID",
                  expect_status=404)

    print("\n--- Demand Forecast ---")
    ok, body = test_endpoint("GET", "/forecast/demand?days=30", "Demand forecast")
    if ok and body and "products" in body:
        print(f"    Products forecasted: {len(body['products'])}")

    print("\n--- AI Dashboard Summary ---")
    ok, body = test_endpoint("GET", "/dashboard", "Full dashboard")

    print("\n--- Error Handling ---")
    test_endpoint("GET", "/nonexistent", "404 handling", expect_status=404)

    print("\n" + "=" * 55)
    print("  All tests completed!")
    print("=" * 55)


def main():
    global BASE_URL
    args = sys.argv[1:]

    for i, arg in enumerate(args):
        if arg == "--url" and i + 1 < len(args):
            BASE_URL = args[i + 1].rstrip("/")
        elif arg == "--endpoint" and i + 1 < len(args):
            test_endpoint("GET", f"/{args[i + 1]}", f"Single test: {args[i+1]}")
            return
        elif arg == "--help":
            print("Usage: python test_api.py [--url URL] [--endpoint NAME]")
            return

    run_tests()


if __name__ == "__main__":
    main()
