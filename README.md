# Smart Inventory Management System (Smart IMS)

AI-Powered Inventory Management System for Supermarket/Retail Businesses

## Features

### Core Features
- User Authentication (Admin/Staff roles)
- Product Management with Barcode Support
- Inventory Management with Stock Tracking
- Sales Management with Invoice Generation
- Advanced Reporting System

### AI/ML Features
- Smart Restock Prediction using Linear Regression
- Fast/Slow/Dead Stock Classification
- Sales Trend Analysis and Forecasting
- Intelligent Alert System
- AI Chatbot Assistant
- Product Recommendation Engine

### Advanced UI Features
- Glassmorphism Design with Dark/Light Mode
- Responsive Mobile-Friendly Layout
- Interactive Charts (Chart.js)
- Barcode Scanner Integration
- Voice Search Capability
- Real-time Dashboard Updates
- PDF Report Export

## Technology Stack

| Component | Technology |
|-----------|-----------|
| Frontend | HTML5, CSS3, JavaScript, Bootstrap 5, JSP |
| Backend | Java Servlets, JDBC |
| Server | Apache Tomcat 10 |
| Database | MySQL 8 (XAMPP) |
| AI/ML | Python, Flask, Pandas, NumPy, Scikit-learn |
| Charts | Chart.js |
| Java | JDK 17 |

## Project Structure

```
SmartInventoryIMS/
├── database/           # SQL schema with 50+ products, 1000+ sales
├── src/main/
│   ├── java/com/smartims/
│   │   ├── controller/     # 12 Servlets
│   │   ├── dao/           # 8 DAO classes
│   │   ├── model/         # 10 Model classes
│   │   ├── service/       # Business services
│   │   ├── util/          # Utilities (DB, Password, Email, PDF)
│   │   ├── filter/        # Authentication filter
│   │   └── listener/      # Application listener
│   └── webapp/
│       ├── css/           # Glassmorphism styles
│       ├── js/            # Interactive scripts
│       └── *.jsp          # 15+ JSP pages
├── ai/                    # Python Flask AI API
│   ├── app.py            # AI server with 6 endpoints
│   └── requirements.txt  # Python dependencies
├── docs/                  # Documentation
└── tests/                 # Test cases
```

## Quick Setup

### 1. Database
```bash
# Import SQL file into MySQL
mysql -u root -p < database/smart_ims.sql
```

### 2. Java Application
Deploy WAR to Tomcat 10 or run via NetBeans IDE.

### 3. AI Server
```bash
cd ai
pip install -r requirements.txt
python app.py
```

### 4. Access
- Web App: http://localhost:8080/SmartInventoryIMS
- AI API: http://localhost:5000/health
- Login: admin / admin123

## Screenshots

(Add screenshots of the application here)

## License

University Project - Smart IMS
