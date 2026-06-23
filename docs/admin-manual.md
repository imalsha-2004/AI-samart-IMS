# Smart IMS - Admin Manual

## 1. Administrator Responsibilities

The admin role has additional privileges beyond standard staff users. This manual covers all admin-specific functionality.

**Default Admin Account**: username `admin`, password `admin123`

> **Warning**: Change the default admin password immediately after first login.

---

## 2. User Management

### 2.1 Viewing Users

1. Navigate to **Users** in the sidebar (visible only to admin role)
2. The user list displays: ID, Username, Full Name, Email, Role, Status, Last Login

### 2.2 Creating a New User

1. Click the **"Add User"** button
2. Fill in the form:
   - **Username** (required) — Must be unique
   - **Password** (required) — Min 8 characters, must contain uppercase, lowercase, digit, and special character
   - **Full Name** (required) — Display name
   - **Email** (required) — Must be valid email format
   - **Phone** — Optional contact number
   - **Role** — Select `admin` or `staff`
3. Click **Save User**

### 2.3 Deleting a User

1. Find the user in the list
2. Click the **Delete** icon
3. **Cannot delete your own account** — The system prevents self-deletion

### 2.4 User Roles

| Role | Permissions |
|------|-------------|
| **admin** | Full access: all pages, user management, settings, all CRUD operations |
| **staff** | Limited access: cannot access Users page, cannot manage other users |

---

## 3. System Configuration

### 3.1 Database Configuration (`.env` file)

Located at the project root:

```ini
# Database (Java - JDBC)
DB_URL=jdbc:mysql://localhost:3306/smart_ims?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
DB_USER=root
DB_PASSWORD=
DB_DRIVER=com.mysql.cj.jdbc.Driver

# Database (Python - MySQL Connector)
DB_HOST=localhost
DB_NAME=smart_ims

# Flask
FLASK_PORT=5000
```

Changes take effect after restarting Tomcat and Flask.

### 3.2 Application Constants

Located at `AppConstants.java` — Configurable parameters:

| Constant | Default | Description |
|----------|---------|-------------|
| `SESSION_TIMEOUT_SECONDS` | 1800 | Session timeout (30 min) |
| `DEFAULT_PAGE_SIZE` | 25 | Items per page |
| `DEFAULT_TAX_RATE` | 0.08 | Default tax (8%) |
| `MAX_DISCOUNT_PERCENT` | 0.30 | Max discount (30%) |
| `DEFAULT_MIN_STOCK` | 10 | Default min stock level |
| `DEFAULT_MAX_STOCK` | 500 | Default max stock level |
| `EXPIRY_WARNING_DAYS` | 14 | Days before expiry to warn |
| `MAX_FILE_SIZE` | 5MB | Max upload file size |

### 3.3 AI Configuration (`ai/config.py`)

| Parameter | Default | Description |
|-----------|---------|-------------|
| `RESTOCK_CONFIDENCE_BASE` | 0.5 | Base confidence for restock |
| `SAFETY_STOCK_DAYS` | 3 | Safety stock buffer |
| `TREND_WINDOW_DAYS` | 90 | Days for trend analysis |
| `DEFAULT_CONFIDENCE` | 0.6 | Default confidence threshold |

---

## 4. System Monitoring

### 4.1 Tomcat Logs

Located at: `C:\xampp\tomcat10\logs\`

| Log File | Content |
|----------|---------|
| `catalina.YYYY-MM-DD.log` | Tomcat startup/shutdown/errors |
| `localhost.YYYY-MM-DD.log` | Application-level errors (JSP compilation, servlet exceptions) |
| `localhost_access_log.YYYY-MM-DD.txt` | HTTP access log |

### 4.2 Flask API Logs

Located at project root:
- `flask_stdout.log` — Flask server output
- `flask_stderr.log` — Flask error traces

### 4.3 Database Monitoring

Use phpMyAdmin at `http://localhost/phpmyadmin` to:
- View table sizes and row counts
- Run SQL queries
- Monitor slow queries
- Check index usage

---

## 5. Database Management

### 5.1 Backup

```bash
# Manual backup
mysqldump -u root smart_ims > backup_$(date +%Y%m%d).sql

# Restore
mysql -u root smart_ims < backup.sql
```

### 5.2 Database Schema

The `smart_ims` database contains 12 tables:

| Table | Purpose | Key Columns |
|-------|---------|-------------|
| `users` | User accounts | username, password, role |
| `categories` | Product categories | name, status |
| `products` | Product catalog | name, barcode, price |
| `inventory` | Stock levels | quantity, expiry_date |
| `sales` | Sales transactions | grand_total, payment_method |
| `sales_items` | Sale line items | product_id, quantity |
| `invoices` | Generated invoices | invoice_number, status |
| `alerts` | System alerts | type, severity |
| `ai_predictions` | ML predictions | prediction_type, confidence |
| `notifications` | User notifications | title, is_read |
| `chatbot_logs` | Chat interactions | intent, confidence |
| `audit_log` | Audit trail | action, entity_type |

### 5.3 Triggers Overview

| Trigger | Fires On | Action |
|---------|----------|--------|
| `after_sale_item_insert` | INSERT on sales_items | Reduces inventory stock; generates low stock alert if quantity < min |
| `before_sale_item_insert` | INSERT on sales_items | Validates sufficient stock exists |
| `after_inventory_update` | UPDATE on inventory | Generates overstock alert; creates expiry alerts; writes audit log |
| `after_product_insert` | INSERT on products | Automatically creates inventory record for new product |
| `after_sale_insert` | INSERT on sales | Creates invoice record; sends notification to user |

### 5.4 Stored Procedures

| Procedure | Purpose |
|-----------|---------|
| `GenerateSalesData(N)` | Generates N random sales for testing |
| `GenerateLowStockAlerts()` | Creates alerts for all low-stock items |
| `GenerateExpiryAlerts(days)` | Creates alerts for items expiring within N days |
| `GenerateMonthlyReport()` | Aggregates monthly sales data |
| `GetTopSellingProducts(N)` | Returns top N products by sales volume |

---

## 6. AI Model Management

### 6.1 Retraining Models

```bash
cd SmartInventoryIMS/ai
python training/run_all_training.py
```

This generates new model files in `ai/models/`:
- `restock_model.pkl` — Restock prediction (RandomForestRegressor)
- `trend_model.pkl` — Trend analysis (GradientBoostingRegressor)
- `stock_classifier.pkl` — Stock classification (RandomForestClassifier)
- `scaler.pkl` — Feature scaler

### 6.2 Model Performance

| Model | Algorithm | R² / Accuracy |
|-------|-----------|---------------|
| Restock | RandomForestRegressor | R² = 0.96 |
| Trend | GradientBoostingRegressor | R² = 0.38 |
| Classifier | RandomForestClassifier | 97% accuracy |

### 6.3 Fallback Behavior

If ML models are unavailable, the system gracefully falls back to heuristic rules:
- **Restock**: LinearRegression based on historical averages
- **Stock Classification**: Velocity-based binning (sales frequency)
- **Trend**: Simple moving average

---

## 7. Security Administration

### 7.1 Access Control

The `AuthFilter.java` protects all `/*` URLs with these exceptions:

| Public Path | Purpose |
|-------------|---------|
| `/login` | Login page |
| `/login.jsp` | Login JSP |
| `/css/*` | Stylesheets |
| `/js/*` | JavaScript |
| `/fonts/*` | Font files |
| `/images/*` | Images |
| `/` | Root |
| `/index.jsp` | Index page |
| `/error.jsp` | Error page |

### 7.2 Password Policy

- Minimum 8 characters
- Must contain uppercase letter
- Must contain lowercase letter
- Must contain digit
- Must contain special character
- Stored as SHA-256 hash

### 7.3 Session Security

- Cookies marked as `HttpOnly`
- Session timeout: 30 minutes of inactivity
- Session invalidated on logout
- New session on re-authentication

---

## 8. Deployment Management

### 8.1 Building

```bash
mvn clean package
# Output: target/smart-ims.war (~8.2 MB)
```

### 8.2 Deploying

```bash
# Copy WAR to Tomcat
copy target\smart-ims.war C:\xampp\tomcat10\webapps\

# Restart Tomcat
C:\xampp\tomcat10\bin\shutdown.bat
C:\xampp\tomcat10\bin\startup.bat
```

### 8.3 Starting Services

```bash
# Start MySQL (via XAMPP)
# Start Tomcat 10 (port 8085)
# Start Flask AI API
python ai/app.py
```

### 8.4 Verifying Deployment

```bash
curl http://localhost:8085/smart-ims/    # Web app
curl http://localhost:5000/health         # AI API
```

---

## 9. Troubleshooting

| Problem | Cause | Solution |
|---------|-------|----------|
| `404` on pages | Tomcat not started or WAR undeployed | Restart Tomcat, check `webapps/` |
| `500` errors | Code compilation error | Check `localhost.log` in Tomcat logs |
| Database connection error | MySQL not running | Start MySQL via XAMPP |
| AI API not responding | Flask not running | Start `python ai/app.py` |
| Port conflict | Another process using 8085/5000 | Kill process or change port config |
| Stock not updating | Trigger failure | Check MySQL trigger status |
| Login redirect loop | Session cookie issue | Clear browser cookies |

---

## 10. Maintenance Tasks

### Daily
- [ ] Check Tomcat logs for errors
- [ ] Verify Flask API is healthy
- [ ] Review new alerts

### Weekly
- [ ] Review low stock items
- [ ] Export sales reports
- [ ] Backup database

### Monthly
- [ ] Retrain AI models with new data
- [ ] Clean old alerts (>90 days)
- [ ] Review audit logs
- [ ] Update expired inventory items
