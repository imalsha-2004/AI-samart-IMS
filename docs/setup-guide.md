# Smart IMS - Setup Guide

## Prerequisites

| Software | Version Required | Download Link |
|----------|-----------------|---------------|
| JDK | 17+ | https://adoptium.net/ |
| Apache Maven | 3.8+ | https://maven.apache.org/download.cgi |
| Apache Tomcat | 10.1+ | https://tomcat.apache.org/download-10.cgi |
| XAMPP (MySQL) | 8.0+ | https://www.apachefriends.org/ |
| Python | 3.9+ | https://www.python.org/downloads/ |

## Quick Start (10 minutes)

### Step 1: Database Setup

1. Install and start XAMPP
2. Open XAMPP Control Panel → Start **Apache** and **MySQL**
3. Open phpMyAdmin: `http://localhost/phpmyadmin`
4. Create database: Click **New** → Name: `smart_ims` → Collation: `utf8mb4_unicode_ci`
5. Import schema: Click the `smart_ims` database → **Import** → Choose file `database/complete_schema.sql` → Click **Go**
6. Verify: You should see 12 tables created with 63 products and 5 users

### Step 2: Java Backend Setup

#### Option A: Command Line (Maven)

```bash
# Navigate to project root
cd SmartInventoryIMS

# Build the project
mvn clean package

# Copy WAR to Tomcat
copy target\smart-ims.war C:\xampp\tomcat10\webapps\

# Start Tomcat
C:\xampp\tomcat10\bin\startup.bat
```

#### Option B: NetBeans IDE
1. Open NetBeans → File → Open Project → Select `SmartInventoryIMS`
2. Right-click project → Properties → Run → Select **Apache Tomcat 10** as server
3. Right-click project → **Clean and Build**
4. Click **Run** (green triangle)

### Step 3: Environment Configuration

The `.env` file at the project root contains default settings:

```ini
# Database (Java - JDBC)
DB_URL=jdbc:mysql://localhost:3306/smart_ims?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
DB_USER=root
DB_PASSWORD=
DB_DRIVER=com.mysql.cj.jdbc.Driver

# Database (Python)
DB_HOST=localhost
DB_NAME=smart_ims

# Flask API Port
FLASK_PORT=5000
```

> **Note**: If your MySQL has a password, update `DB_PASSWORD` in `.env` and `AppConstants.java` (or set the `DB_PASSWORD` environment variable).

### Step 4: Python AI Setup

```bash
cd SmartInventoryIMS

# Install Python dependencies
pip install -r ai/requirements.txt

# Start Flask AI server (keep this terminal open)
python ai/app.py
```

The AI server will start on `http://localhost:5000`. Verify by visiting `http://localhost:5000/health` — you should see:
```json
{"status": "healthy", "service": "Smart IMS AI Engine", "version": "3.0"}
```

### Step 5: Verify Everything

| Service | URL | Expected Result |
|---------|-----|-----------------|
| Tomcat 10 | http://localhost:8085/smart-ims/ | Login page |
| Flask API | http://localhost:5000/health | JSON health response |
| MySQL | http://localhost/phpmyadmin | Database with 12 tables |

### Step 6: Login

Open `http://localhost:8085/smart-ims/` and login:

| Username | Password | Role |
|----------|----------|------|
| admin | admin123 | Administrator (full access) |
| staff1 | staff1 | Staff (limited access) |
| staff2 | staff2 | Staff (limited access) |

## Default Ports

| Service | Port | Configuration File |
|---------|------|-------------------|
| Tomcat 10 (HTTP) | 8085 | `C:\xampp\tomcat10\conf\server.xml` |
| Tomcat 10 (Shutdown) | 8005 | `C:\xampp\tomcat10\conf\server.xml` |
| MySQL | 3306 | XAMPP MySQL config |
| Flask AI API | 5000 | `ai/config.py` |
| XAMPP Apache | 80 | XAMPP Control Panel |
| XAMPP phpMyAdmin | 80/phpmyadmin | XAMPP Apache |

## Project Structure

```
SmartInventoryIMS/
├── pom.xml                          # Maven build file
├── .env                             # Environment variables
├── database/                        # SQL schema files
│   ├── complete_schema.sql          # Full schema + data
│   └── smart_ims.sql                # Lightweight schema
├── ai/                              # Python AI/ML module
│   ├── app.py                       # Flask API server
│   ├── config.py                    # AI configuration
│   ├── requirements.txt             # Python dependencies
│   ├── models/                      # Trained ML models (.pkl)
│   ├── services/                    # AI service modules (7)
│   ├── training/                    # Model training scripts (4)
│   └── api_tests/                   # API regression tests
├── src/main/java/com/smartims/
│   ├── controller/                  # 13 Servlet controllers
│   ├── service/                     # 10 Business service classes
│   ├── dao/                         # 8 Data Access Objects
│   ├── model/                       # 10 Java POJO models
│   ├── util/                        # 6 Utility classes
│   ├── config/                      # AppConstants.java
│   ├── filter/                      # AuthFilter.java
│   ├── listener/                    # AppListener.java
│   └── exception/                   # AppException.java
├── src/main/webapp/
│   ├── *.jsp (20 files)             # JSP pages
│   ├── WEB-INF/web.xml              # Jakarta EE config
│   ├── css/style.css                # Glassmorphism styles
│   └── js/                          # JavaScript files
├── docs/                            # Documentation
└── tests/                           # Test files
```

## Troubleshooting

### Database Connection Error
```
Error: Cannot create JDBC connection
```
**Fix**: Ensure MySQL is running in XAMPP. Check `DB_USER` and `DB_PASSWORD` in `.env`.

### Tomcat 404 on Pages
```
HTTP Status 404 – /smart-ims/dashboard
```
**Fix**: Ensure `smart-ims.war` is in `C:\xampp\tomcat10\webapps\`. Restart Tomcat. Wait for WAR to explode (check `webapps/smart-ims/` folder).

### Flask API Connection Refused
```
requests.exceptions.ConnectionError: [WinError 10061]
```
**Fix**: Start Flask: `python ai/app.py`. Verify on `http://localhost:5000/health`.

### JSP Compilation Error (500)
```
Unable to compile class for JSP
```
**Fix**: Check `C:\xampp\tomcat10\logs\localhost.YYYY-MM-DD.log` for the exact error. Rebuild WAR and redeploy.

### Port Already in Use
```
Address already in use: bind
```
**Fix**: Find the process using the port:
```bash
netstat -ano | findstr :8085
taskkill /F /PID <PID>
```
