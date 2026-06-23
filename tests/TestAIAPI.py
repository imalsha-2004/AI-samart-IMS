# Test file for AI Flask API
# Run: python tests/TestAIAPI.py

import requests
import json

BASE_URL = "http://localhost:5000"

def test_health():
    print("\n--- Testing Health Endpoint ---")
    try:
        r = requests.get(f"{BASE_URL}/health")
        print(f"Status: {r.status_code}")
        print(f"Response: {json.dumps(r.json(), indent=2)}")
        assert r.status_code == 200
        print("PASSED")
    except Exception as e:
        print(f"FAILED: {e}")

def test_restock_prediction():
    print("\n--- Testing Restock Prediction ---")
    try:
        r = requests.get(f"{BASE_URL}/predict/restock/1")
        print(f"Status: {r.status_code}")
        data = r.json()
        print(f"Product: {data.get('product_name')}")
        print(f"Days remaining: {data.get('days_remaining')}")
        print(f"Recommended qty: {data.get('recommended_qty')}")
        print(f"Confidence: {data.get('confidence')}")
        print("PASSED")
    except Exception as e:
        print(f"FAILED: {e}")

def test_stock_analysis():
    print("\n--- Testing Stock Analysis ---")
    try:
        r = requests.get(f"{BASE_URL}/analyze-stock")
        print(f"Status: {r.status_code}")
        data = r.json()
        print(f"Total products: {data.get('total_products')}")
        print(f"Fast moving: {data.get('fast_moving_count')}")
        print(f"Slow moving: {data.get('slow_moving_count')}")
        print(f"Dead stock: {data.get('dead_stock_count')}")
        print("PASSED")
    except Exception as e:
        print(f"FAILED: {e}")

def test_trend_analysis():
    print("\n--- Testing Trend Analysis ---")
    try:
        r = requests.get(f"{BASE_URL}/analyze-trends")
        print(f"Status: {r.status_code}")
        data = r.json()
        print(f"Trend direction: {data.get('trend_direction')}")
        print(f"Avg daily revenue: {data.get('avg_daily_revenue')}")
        print(f"Peak day: {data.get('peak_day')}")
        print("PASSED")
    except Exception as e:
        print(f"FAILED: {e}")

def test_chatbot():
    print("\n--- Testing Chatbot ---")
    try:
        r = requests.post(f"{BASE_URL}/chat", 
                         json={"message": "Hello", "user_id": 1})
        print(f"Status: {r.status_code}")
        data = r.json()
        print(f"Response: {data.get('response')[:100]}...")
        print(f"Intent: {data.get('intent')}")
        print("PASSED")
    except Exception as e:
        print(f"FAILED: {e}")

if __name__ == "__main__":
    print("=" * 50)
    print("Smart IMS AI API Tests")
    print("=" * 50)
    print(f"Server: {BASE_URL}")
    
    test_health()
    test_restock_prediction()
    test_stock_analysis()
    test_trend_analysis()
    test_chatbot()
    
    print("\n" + "=" * 50)
    print("All tests completed")
    print("=" * 50)
