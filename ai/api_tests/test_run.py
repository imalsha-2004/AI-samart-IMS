import requests, json, sys

BASE = "http://localhost:5000"
tests = [
    ("GET", "/health", "Health check"),
    ("GET", "/predict/restock/1", "Restock prediction"),
    ("GET", "/predict/restock/all", "All restock predictions"),
    ("GET", "/analyze-trends", "Sales trend analysis"),
    ("GET", "/analyze-stock", "Stock analysis"),
    ("GET", "/recommendations", "Recommendations"),
    ("GET", "/recommendations/1", "Product recommendations"),
    ("GET", "/alerts/generate", "Generate alerts"),
    ("POST", "/alerts/save", "Save alerts", None),
    ("POST", "/chat", "Chatbot", {"message":"hello","user_id":1}),
    ("GET", "/predict/expiry", "Expiry predictions"),
    ("GET", "/dashboard", "Dashboard summary"),
    ("GET", "/optimize-price/1", "Price optimization"),
    ("GET", "/forecast/demand", "Demand forecast"),
]

passed = 0
failed = 0
for method, path, desc, *rest in tests:
    body = rest[0] if rest else None
    try:
        if method == "GET":
            r = requests.get(f"{BASE}{path}", timeout=15)
        else:
            r = requests.post(f"{BASE}{path}", json=body, timeout=15)
        status = "OK" if r.status_code == 200 else f"ERR({r.status_code})"
        if r.status_code == 200:
            passed += 1
        else:
            failed += 1
        print(f"  [{status}] {method} {path:<35} {desc}")
    except Exception as e:
        failed += 1
        print(f"  [ERR] {method} {path:<35} {desc} - {e}")

print(f"\n  Passed: {passed}/{passed+failed}")
sys.exit(0 if failed == 0 else 1)
