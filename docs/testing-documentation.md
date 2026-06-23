# Smart IMS - Testing Documentation

## 1. Testing Strategy

The Smart Inventory Management System uses a multi-layered testing approach:

| Layer | Tool | Scope |
|-------|------|-------|
| **Unit Tests** | JUnit (planned) | Java service & DAO classes |
| **Integration Tests** | Python requests | Flask API endpoints |
| **End-to-End Tests** | Python requests + browser | Full web app flow |
| **Database Tests** | Manual SQL verification | Schema, triggers, procedures |

## 2. Automated Test Suites

### 2.1 Flask API Tests

**File**: `ai/api_tests/test_run.py` — Quick smoke test (14 endpoints)
**File**: `ai/api_tests/test_api.py` — Comprehensive edge-case tests

```bash
# Run quick smoke test
cd SmartInventoryIMS
python ai/api_tests/test_run.py
```

**Expected output:**
```
  [OK] GET /health                             Health check
  [OK] GET /predict/restock/1                  Restock prediction
  [OK] GET /predict/restock/all                All restock predictions
  [OK] GET /analyze-trends                     Sales trend analysis
  [OK] GET /analyze-stock                      Stock analysis
  [OK] GET /recommendations                    Recommendations
  [OK] GET /recommendations/1                  Product recommendations
  [OK] GET /alerts/generate                    Generate alerts
  [OK] POST /alerts/save                        Save alerts
  [OK] POST /chat                               Chatbot
  [OK] GET /predict/expiry                     Expiry predictions
  [OK] GET /dashboard                          Dashboard summary
  [OK] GET /optimize-price/1                   Price optimization
  [OK] GET /forecast/demand                    Demand forecast

  Passed: 14/14
```

### 2.2 Full Integration Test

**File**: `tests/TestAIAPI.py` — Python API integration test

```bash
python tests/TestAIAPI.py
```

### 2.3 Web Application Integration Test

**File**: (saved as script) — Tests login, navigation, and page rendering

```bash
python -c "
import requests
base = 'http://localhost:8085/smart-ims'
s = requests.Session()

# Test all pages
pages = ['login.jsp', 'dashboard', 'inventory', 'products', 'sales', 
         'categories', 'users', 'alerts', 'notifications', 'settings']
for p in pages:
    r = s.get(f'{base}/{p}')
    status = 'OK' if r.status_code == 200 else 'FAIL'
    print(f'[{status}] GET /{p} ({r.status_code})')

# Test login flow
r = s.post(f'{base}/login', data={'username':'admin','password':'admin123'}, allow_redirects=False)
print(f'[{\"OK\" if r.status_code == 302 else \"FAIL\"}] POST /login ({r.status_code} -> {r.headers.get(\"Location\",\"\")})')
"
```

## 3. Manual Test Cases

### 3.1 Authentication

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **Valid Login** | Navigate to `/login`, enter admin/admin123 | Redirected to dashboard |
| **Invalid Login** | Enter wrong credentials | Error message displayed |
| **Empty Fields** | Submit empty form | Validation error shown |
| **Session Timeout** | Wait 30 minutes | Redirected to login |
| **Logout** | Click logout button | Session cleared, redirect to login |

### 3.2 Product Management

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **View Products** | Navigate to `/products` | Product list displayed |
| **Search Product** | Enter search keyword | Filtered results shown |
| **Add Product** | Fill form, submit | Product created, redirect to list |
| **Edit Product** | Click edit, change fields | Product updated |
| **Delete Product** | Click delete | Product soft-deleted |
| **Barcode Lookup** | Enter barcode in search | Product found via barcode |

### 3.3 Sales Processing

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **New Sale** | Navigate to `/sales?action=new` | Sale form with product selector |
| **Add Items** | Select products, set quantities | Items added to sale |
| **Complete Sale** | Enter customer info, submit | Sale created, invoice generated |
| **View Sale** | Click sale ID | Sale details displayed |
| **Export Sales** | Click export button | HTML report generated |

### 3.4 Inventory Management

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **View Inventory** | Navigate to `/inventory` | All stock items listed |
| **Low Stock Filter** | Click "Low Stock" tab | Items below min quantity shown |
| **Expiring Filter** | Click "Expiring" tab | Items expiring within 30 days shown |
| **Add Stock** | Enter quantity, batch number | Stock increased |
| **Update Stock** | Modify quantity | Stock level updated |

### 3.5 AI Features

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **AI Dashboard** | Navigate to `/ai` | AI predictions loaded |
| **Restock Prediction** | View product restock advise | Restock quantity and confidence shown |
| **Chatbot** | Type a message | Bot responds with relevant info |
| **Trend Analysis** | View trend chart | Sales trend visualization |
| **Stock Analysis** | View stock classification | Fast/slow/dead stock breakdown |

### 3.6 User Management (Admin Only)

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| **View Users** | Navigate to `/users` | User list displayed |
| **Add User** | Fill form, submit | User created |
| **Delete User** | Click delete on non-self user | User removed |
| **Self-Delete Prevention** | Try to delete own account | Error message shown |

## 4. Database Testing

### 4.1 Verify Schema

```sql
-- Check all tables exist
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'smart_ims';

-- Check trigger status
SHOW TRIGGERS FROM smart_ims;

-- Check stored procedures
SHOW PROCEDURE STATUS WHERE db = 'smart_ims';
```

### 4.2 Test Triggers

```sql
-- Test: Insert sale item should reduce inventory
INSERT INTO sales_items (sale_id, product_id, quantity, unit_price, total_price)
VALUES (1, 1, 2, 10.99, 21.98);
-- Verify: SELECT quantity FROM inventory WHERE product_id = 1;

-- Test: Low stock alert generation
UPDATE inventory SET quantity = 2, min_quantity = 10 WHERE product_id = 1;
-- Verify: SELECT * FROM alerts WHERE type = 'low_stock';
```

### 4.3 Test Stored Procedures

```sql
-- Generate sample data
CALL GenerateSalesData(100);

-- Generate monthly report
CALL GenerateMonthlyReport();

-- Get top selling products
CALL GetTopSellingProducts(10);
```

## 5. Maven Build Verification

```bash
# Clean compile (no tests)
mvn clean compile

# Full package
mvn clean package

# Expected output
# [INFO] BUILD SUCCESS
# [INFO] Total time: ~15s
# [INFO] Final: smart-ims.war (~8.2 MB)
```

## 6. AI Model Training Verification

```bash
cd ai
python training/run_all_training.py
```

**Expected output:**
```
=== Training Restock Model ===
  Samples: 12000 | Features: 7
  Model: RandomForestRegressor
  R² Score: 0.96

=== Training Trend Model ===
  Samples: 3650 | Features: 7
  Model: GradientBoostingRegressor
  R² Score: 0.38

=== Training Stock Classifier ===
  Samples: 5000 | Features: 6
  Model: RandomForestClassifier
  Accuracy: 97.00%

=== Verification ===
  4 model files created in ai/models/
```

## 7. Performance Testing

| Test | Metric | Target |
|------|--------|--------|
| Page Load Time | < 2 seconds | All pages |
| AI API Response | < 500ms | All endpoints |
| Database Query | < 100ms | Simple queries |
| Concurrent Users | 50+ | Tomcat default |
| Flask API Throughput | 100+ req/s | Waitress server |

## 8. Security Testing Checklist

- [ ] SQL Injection: All queries use PreparedStatements
- [ ] XSS: Output encoded in JSPs, input sanitized
- [ ] Authentication: Passwords hashed with SHA-256
- [ ] Session Management: HttpOnly cookies, 30-min timeout
- [ ] Authorization: AuthFilter protects all /* paths
- [ ] Role-Based Access: Admin-only endpoints (users, settings)
- [ ] Error Handling: Custom 404/500 pages, no stack traces leaked
