# Smart IMS - Deployment Guide

## 1. Production Deployment

### 1.1 System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | 2 cores | 4+ cores |
| RAM | 4 GB | 8 GB |
| Storage | 10 GB | 50 GB SSD |
| OS | Windows 10 / Ubuntu 20.04 | Windows Server / Ubuntu 22.04 |
| Java | JDK 17 | JDK 21 LTS |
| Tomcat | 10.1.x | 10.1.x |
| MySQL | 8.0 | 8.0+ |
| Python | 3.9 | 3.12+ |

### 1.2 Deployment Steps

#### Step 1: Database Migration

```bash
# Create production database
mysql -u root -p -e "CREATE DATABASE smart_ims CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# Import schema
mysql -u root -p smart_ims < database/complete_schema.sql

# Verify
mysql -u root -p smart_ims -e "SHOW TABLES;"
```

#### Step 2: Configure Tomcat

Edit `$TOMCAT_HOME/conf/server.xml` to set the port:

```xml
<Connector port="8085" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443" />
```

For production with HTTPS:

```xml
<Connector port="443" protocol="org.apache.coyote.http11.Http11NioProtocol"
           maxThreads="150" SSLEnabled="true">
    <SSLHostConfig>
        <Certificate certificateKeystoreFile="conf/keystore.jks"
                     certificateKeystorePassword="changeit"
                     type="RSA" />
    </SSLHostConfig>
</Connector>
```

#### Step 3: Build and Deploy

```bash
# Build with Maven
cd SmartInventoryIMS
mvn clean package -DskipTests

# Deploy to Tomcat
cp target/smart-ims.war $TOMCAT_HOME/webapps/

# Restart Tomcat
$TOMCAT_HOME/bin/shutdown.sh
$TOMCAT_HOME/bin/startup.sh
```

#### Step 4: Deploy AI Service

**Linux (systemd)**:

```bash
# Install Python dependencies
cd /opt/smartims/ai
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Create systemd service
sudo tee /etc/systemd/system/smartims-ai.service << EOF
[Unit]
Description=Smart IMS AI Engine
After=network.target

[Service]
User=smartims
WorkingDirectory=/opt/smartims/ai
ExecStart=/opt/smartims/ai/venv/bin/python app.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# Enable and start
sudo systemctl daemon-reload
sudo systemctl enable smartims-ai
sudo systemctl start smartims-ai

# Verify
sudo systemctl status smartims-ai
curl http://localhost:5000/health
```

**Windows**:

```batch
:: Install Python dependencies
cd SmartInventoryIMS\ai
pip install -r requirements.txt

:: Create startup script (start_flask.bat)
@echo off
cd /d C:\SmartInventoryIMS\ai
python app.py

:: Add to Task Scheduler for auto-start on boot
:: Or run as background process
wscript.exe "C:\SmartInventoryIMS\start_flask.vbs"
```

#### Step 5: Environment Variables

Set production environment variables:

**Linux**:
```bash
export DB_URL="jdbc:mysql://localhost:3306/smart_ims?useSSL=true&serverTimezone=UTC"
export DB_USER="smartims_user"
export DB_PASSWORD="secure_password_here"
export DB_HOST="localhost"
export DB_NAME="smart_ims"
export FLASK_PORT=5000
```

**Windows**:
```cmd
setx DB_URL "jdbc:mysql://localhost:3306/smart_ims?useSSL=true&serverTimezone=UTC"
setx DB_USER "smartims_user"
setx DB_PASSWORD "secure_password_here"
setx DB_HOST "localhost"
setx DB_NAME "smart_ims"
setx FLASK_PORT 5000
```

### 1.3 Verify Deployment

```bash
# Test web application
curl -v http://localhost:8085/smart-ims/           # Should return login page HTML

# Test AI API
curl http://localhost:5000/health                   # Should return JSON health status

# Test database connection
curl http://localhost:8085/smart-ims/login          # Login page should load

# Test complete flow
# Login, navigate pages, verify AI features
```

---

## 2. Docker Deployment

### 2.1 Dockerfile for Java Backend

```dockerfile
FROM tomcat:10.1-jdk17
COPY target/smart-ims.war /usr/local/tomcat/webapps/
EXPOSE 8080
CMD ["catalina.sh", "run"]
```

### 2.2 Dockerfile for AI Service

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY ai/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY ai/ .
EXPOSE 5000
CMD ["python", "app.py"]
```

### 2.3 Docker Compose

```yaml
version: '3.8'
services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: smart_ims
      MYSQL_ROOT_PASSWORD: root
    ports:
      - "3306:3306"
    volumes:
      - ./database/complete_schema.sql:/docker-entrypoint-initdb.d/schema.sql
      - mysql_data:/var/lib/mysql

  tomcat:
    build:
      context: .
      dockerfile: Dockerfile.tomcat
    ports:
      - "8085:8080"
    depends_on:
      - mysql
    environment:
      DB_URL: jdbc:mysql://mysql:3306/smart_ims?useSSL=false&serverTimezone=UTC
      DB_USER: root
      DB_PASSWORD: root

  ai:
    build:
      context: .
      dockerfile: Dockerfile.ai
    ports:
      - "5000:5000"
    depends_on:
      - mysql
    environment:
      DB_HOST: mysql
      DB_USER: root
      DB_PASSWORD: root
      DB_NAME: smart_ims

volumes:
  mysql_data:
```

---

## 3. CI/CD Pipeline

### 3.1 GitHub Actions

```yaml
name: Smart IMS CI/CD

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up JDK 17
        uses: actions/setup-java@v3
        with:
          java-version: '17'
          distribution: 'temurin'
      - name: Build with Maven
        run: mvn clean package
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'
      - name: Install Python dependencies
        run: pip install -r ai/requirements.txt
      - name: Run Flask API tests
        run: python ai/api_tests/test_run.py
      - name: Upload WAR artifact
        uses: actions/upload-artifact@v3
        with:
          name: smart-ims
          path: target/smart-ims.war
```

---

## 4. Monitoring & Maintenance

### 4.1 Log Monitoring

```bash
# Tomcat access log
tail -f $TOMCAT_HOME/logs/localhost_access_log.*.txt

# Tomcat error log
tail -f $TOMCAT_HOME/logs/catalina.out

# Flask API log
journalctl -u smartims-ai -f
```

### 4.2 Database Backup

```bash
# Daily backup script
#!/bin/bash
BACKUP_DIR="/backups/mysql"
DATE=$(date +%Y%m%d_%H%M%S)
mysqldump -u root -p smart_ims > $BACKUP_DIR/smart_ims_$DATE.sql
gzip $BACKUP_DIR/smart_ims_$DATE.sql
find $BACKUP_DIR -name "*.sql.gz" -mtime +30 -delete
```

### 4.3 Health Check Endpoints

```bash
# Web application health
curl -o /dev/null -s -w "%{http_code}" http://localhost:8085/smart-ims/health

# AI API health
curl -o /dev/null -s -w "%{http_code}" http://localhost:5000/health

# Database connectivity
curl http://localhost:5000/health | jq .status
```

---

## 5. Security Checklist

- [ ] Change default passwords (admin/admin123, root/empty)
- [ ] Enable HTTPS with valid SSL certificate
- [ ] Configure firewall (allow only ports 443, 5000)
- [ ] Set up database user with minimal privileges
- [ ] Enable Tomcat security constraints in `web.xml`
- [ ] Use environment variables for secrets (not hardcoded)
- [ ] Configure log rotation to prevent disk full
- [ ] Set up automated database backups
- [ ] Enable fail2ban for brute force protection
- [ ] Regular security updates for all dependencies
