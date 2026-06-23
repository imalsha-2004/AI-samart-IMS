# Smart IMS - Viva Questions and Answers

## 1. Project Overview

**Q1: What is the purpose of your project?**
**A:** Smart IMS is an AI-Powered Inventory Management System that helps businesses manage products, track sales, monitor stock levels, and predict inventory needs using machine learning. It provides real-time analytics, automated alerts, and intelligent recommendations to optimize inventory operations.

**Q2: What technologies have you used?**
**A:** The project uses a three-tier architecture:
- **Frontend**: JSP, HTML5, CSS3 (glassmorphism design), JavaScript, Bootstrap 5, Chart.js
- **Backend**: Java 17, Jakarta Servlets 6.0, JDBC, MySQL Connector/J, Apache Tomcat 10
- **AI/ML**: Python 3.14, Flask 3.0, Pandas, NumPy, Scikit-learn (RandomForest, GradientBoosting, LinearRegression)
- **Build**: Maven 3.9

**Q3: What is the architecture of your project?**
**A:** We follow a layered MVC architecture:
- **Model Layer**: 10 Java POJO classes representing database entities
- **View Layer**: 20 JSP pages with Bootstrap 5 and Chart.js
- **Controller Layer**: 13 Jakarta Servlets handling HTTP requests
- **Service Layer**: 10 business logic classes
- **DAO Layer**: 8 Data Access Objects with PreparedStatements
- **AI Layer**: Python Flask API with 14 REST endpoints for ML predictions

**Q4: How is this project different from a standard inventory system?**
**A:** Unlike traditional inventory systems that only provide CRUD operations, Smart IMS integrates machine learning for predictive analytics — restock forecasting, sales trend analysis, stock classification (fast/slow/dead), price optimization, and an AI chatbot for natural language queries.

---

## 2. Database Design

**Q5: How many tables are in your database? Explain them.**
**A:** 12 tables:
1. **users** — System users (admin/staff roles)
2. **categories** — Product categories
3. **products** — Product catalog with pricing
4. **inventory** — Stock levels with expiry tracking
5. **sales** — Sales transactions
6. **sales_items** — Line items for each sale
7. **invoices** — Generated invoices
8. **alerts** — System-generated alerts (low stock, overstock, etc.)
9. **ai_predictions** — Stored ML predictions
10. **notifications** — User notifications
11. **chatbot_logs** — Chat interaction history
12. **audit_log** — Audit trail for security

**Q6: What are the relationships between tables?**
**A:** Key relationships:
- **users 1:N sales** — One user can process many sales
- **categories 1:N products** — One category contains many products
- **products 1:1 inventory** — Each product has exactly one inventory record
- **products 1:N sales_items** — A product can appear in many sales
- **sales 1:N sales_items** — A sale contains many line items
- **sales 1:1 invoices** — Each sale generates one invoice

**Q7: Explain the triggers used in your database.**
**A:** We use 5 triggers:
- **after_sale_item_insert**: Automatically reduces inventory stock when a sale is made and generates low-stock alerts if quantity falls below minimum
- **before_sale_item_insert**: Validates sufficient stock before allowing a sale
- **after_inventory_update**: Generates overstock/expiry alerts and writes audit log entries
- **after_product_insert**: Auto-creates an inventory record when a new product is added
- **after_sale_insert**: Creates an invoice record and sends notification

**Q8: How do you ensure data integrity?**
**A:** Through foreign key constraints with CASCADE rules, CHECK constraints for data validation, NOT NULL constraints for required fields, UNIQUE constraints on barcode/SKU/invoice_number, and triggers for cross-table consistency.

**Q9: What indexes have you created and why?**
**A:** 44 indexes on foreign keys and frequently queried columns for performance optimization, including composite indexes on (type, is_read) for alerts and (prediction_type, product_id) for AI predictions.

---

## 3. Backend (Java)

**Q10: Explain your servlet architecture.**
**A:** We have 13 servlets, each annotated with `@WebServlet` mapping to specific URL patterns. All servlets extend `HttpServlet`, override `doGet()` and `doPost()`, check authentication via session, delegate to service layer, and forward to JSP pages. The `AuthFilter` intercepts all requests for authentication.

**Q11: How do you handle authentication and authorization?**
**A:** **Authentication**: `AuthFilter` (`@WebFilter("/*")`) checks for a valid session on every request except public paths (login, CSS, JS, images). **Authorization**: Role-based checks in servlets — only admin role can access user management. Passwords are hashed with SHA-256 and verified with constant-time comparison.

**Q12: Explain your service layer architecture.**
**A:** The service layer (10 classes) sits between controllers and DAOs, providing business logic, input validation (using `ValidationUtil` and `AppException`), and transaction management. It follows the principle that controllers should be thin and services should contain business rules.

**Q13: How do you prevent SQL injection?**
**A:** All database queries use `PreparedStatement` with parameterized queries (`?` placeholders). User input is never concatenated directly into SQL strings. Additionally, `ValidationUtil` sanitizes input to prevent HTML/JS injection.

**Q14: Explain your exception handling strategy.**
**A:** Custom `AppException` class with 25 error codes across 8 categories (AUTH, VALIDATION, DB, INV, SALE, FILE, GENERAL), each mapped to an HTTP status. Services throw `AppException` for validation failures, controllers catch and display errors on JSP pages, and global error pages in `web.xml` handle uncaught exceptions.

**Q15: How do you manage database connections?**
**A:** `DBConnection` uses a ThreadLocal pattern — each thread gets its own connection. It supports lazy driver loading with `Class.forName()`, transaction mode switching (`auto-commit` vs `manual`), and proper resource cleanup in `finally` blocks.

---

## 4. Frontend (JSP)

**Q16: What is the frontend technology stack?**
**A:** JSP for server-side rendering, Bootstrap 5.3 for responsive layout, CSS3 with glassmorphism design (backdrop-filter blur, semi-transparent cards), JavaScript for interactivity (Chart.js for charts, custom counter animation, theme toggle), and Font Awesome 6 for icons.

**Q17: How do you handle responsive design?**
**A:** Bootstrap's grid system with 8 breakpoints, CSS media queries, collapsible sidebar (transforms to icon-only on small screens), responsive tables with horizontal scroll, and fluid typography.

**Q18: What JavaScript libraries are used?**
**A:** Chart.js 4.4 (5 chart types: bar, line, pie, doughnut, polar area), Bootstrap 5.3 JS bundle (modals, dropdowns, tooltips), and custom `main.js` (theme toggle, sidebar toggle, counter animation, notification polling).

---

## 5. AI/ML Integration

**Q19: What machine learning models are used?**
**A:** Three models:
1. **RandomForestRegressor** for restock prediction (R² = 0.96)
2. **GradientBoostingRegressor** for sales trend forecasting
3. **RandomForestClassifier** for stock classification (97% accuracy)

**Q20: How does the restock prediction work?**
**A:** The model uses 7 features: average daily sales, sales standard deviation, current stock, minimum stock, days since last sale, unit price, and cost price. If the trained model is unavailable, it falls back to LinearRegression using historical averages.

**Q21: How does the stock classifier work?**
**A:** It classifies products into three categories: **fast-moving** (high turnover, frequent sales), **slow-moving** (low turnover), and **dead stock** (no recent sales). The RandomForest classifier uses 6 features including total sold, sale count, recency, and stock turnover rate.

**Q22: How does the AI chatbot work?**
**A:** The chatbot uses regex-based NLP with 14 intent patterns (greeting, stock inquiry, sales trends, restock prediction, product search, etc.). It matches user messages against patterns, extracts parameters, queries the database, and fills response templates.

**Q23: What happens if the Flask API is down?**
**A:** The Java `AIService` catches connection exceptions and falls back to querying locally stored `ai_predictions` from the database. Each AI service module also has heuristic fallbacks (e.g., simple regression, velocity binning).

**Q24: How are the ML models trained?**
**A:** The `run_all_training.py` script generates synthetic training data based on database statistics, then trains all three models sequentially. Training data includes 12,000 samples for restock, 3,650 for trend, and 5,000 for classification.

---

## 6. Flask API

**Q25: How many API endpoints are there?**
**A:** 14 REST endpoints:
- `GET /health` — Health check
- `GET /predict/restock/<id>` — Single product restock
- `GET /predict/restock/all` — All products restock
- `GET /analyze-trends` — Sales trend analysis
- `GET /analyze-stock` — Stock classification
- `GET /recommendations` — Frequently bought together
- `GET /recommendations/<id>` — Product recommendations
- `GET /alerts/generate` — Generate alerts
- `POST /alerts/save` — Save alerts to DB
- `POST /chat` — AI chatbot
- `GET /predict/expiry` — Expiry predictions
- `GET /dashboard` — Full AI summary
- `GET /optimize-price/<id>` — Price optimization
- `GET /forecast/demand` — Demand forecast

**Q26: How does the Flask API communicate with the Java backend?**
**A:** Java's `AIService` makes HTTP GET/POST requests to `http://localhost:5000/...` using `HttpURLConnection`. The Flask API returns JSON responses which are parsed and presented in JSP pages. This allows the AI layer to be deployed independently.

---

## 7. Security

**Q27: What security measures are implemented?**
**A:** 1) SQL Injection prevention (PreparedStatements), 2) XSS prevention (output encoding, input sanitization), 3) Password hashing (SHA-256 with constant-time verification), 4) Session management (HttpOnly cookies, 30-min timeout), 5) Authentication filter (`@WebFilter("/*")`), 6) Role-based authorization, 7) Custom error pages (no stack traces leaked), 8) Audit logging for critical actions.

**Q28: How are passwords stored?**
**A:** Passwords are hashed using SHA-256 via `PasswordUtil.hashPassword()`. The hash is stored in the database. During login, the input password is hashed and compared with the stored hash using `MessageDigest.isEqual()` for constant-time comparison (prevents timing attacks).

---

## 8. Deployment

**Q29: How do you deploy the application?**
**A:** Build with Maven (`mvn clean package`), deploy the WAR to Tomcat's `webapps/` directory, import the SQL schema into MySQL, install Python dependencies (`pip install -r requirements.txt`), and start the Flask API (`python ai/app.py`).

**Q30: What are the system requirements?**
**A:** JDK 17+, Apache Tomcat 10+, MySQL 8+, Python 3.9+, 4GB RAM minimum (8GB recommended), 2GB storage for application.

---

## 9. Project Management

**Q31: What was the development methodology?**
**A:** We followed an Agile-inspired approach with iterative development cycles: requirements analysis → database design → backend API → frontend development → AI integration → testing → documentation.

**Q32: What challenges did you face?**
**A:** Key challenges included: integrating Java with Python Flask API, handling JSP compilation errors with Jakarta Servlet 6.0, ensuring MySQL trigger compatibility (MariaDB vs MySQL), managing session authentication across all servlets, and training ML models with limited real data (synthetic data generation).

**Q33: How did you test the application?**
**A:** We used: automated API tests (Python requests for all 14 endpoints), manual integration tests (login → navigate pages → verify features), Maven build verification (`mvn clean compile`), and SQL trigger/procedure testing.

---

## 10. Future Enhancements

**Q34: What features would you add in the future?**
**A:** 1) Real-time dashboard updates via WebSockets, 2) Barcode scanning via mobile camera, 3) Email notifications for critical alerts, 4) Multi-warehouse inventory support, 5) Advanced forecasting with LSTM neural networks, 6) Role-based permissions with granular control, 7) REST API for third-party integration, 8) Mobile responsive PWA.

**Q35: How would you scale this application?**
**A:** Add a load balancer for multiple Tomcat nodes, implement database read replicas, use Redis for session caching, containerize with Docker, deploy ML models on dedicated GPU servers, and use message queues for async tasks.
