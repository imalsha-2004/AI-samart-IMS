import sys, json
sys.path.insert(0, r'C:\Users\Imalsha\Documents\AI samart IMS\SmartInventoryIMS\ai')
from services.forecaster import analyze_trends
r = analyze_trends()
print(f"Trend: {r.get('trend_direction', 'error')}")
print(f"Days: {r.get('total_days', 0)}")
print(f"Avg Revenue: ${r.get('avg_daily_revenue', 0):.2f}/day")
if 'error' in r:
    print(f"Error: {r['error']}")
