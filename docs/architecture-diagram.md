# Smart IMS - System Architecture

## High-Level Architecture (Mermaid)

```mermaid
graph TB
    subgraph "CLIENT LAYER"
        WB[Web Browser<br/>HTML/CSS/JS]
        MB[Mobile Browser<br/>Responsive]
        RC[REST Client<br/>API Testing]
    end

    subgraph "WEB LAYER - Apache Tomcat 10 (Port 8085)"
        JSP[JSP Pages<br/>20 Pages]
        CSS[Static Assets<br/>CSS / JS / Images]
        AF[AuthFilter<br/>@WebFilter /*]
    end

    subgraph "APPLICATION LAYER - Java Servlets"
        direction TB
        SC[Controllers<br/>13 Servlets]
        SV[Services<br/>10 Service Classes]
        DAO[Data Access<br/>8 DAO Classes]
        UTIL[Utilities<br/>6 Utility Classes]
    end

    subgraph "AI/ML LAYER - Python Flask (Port 5000)"
        direction TB
        FL[Flask API<br/>14 Endpoints]
        PR[Predictor<br/>Restock]
        FC[Forecaster<br/>Trend Analysis]
        AN[Analyzer<br/>Stock Classification]
        RC[Recommender<br/>Market Basket]
        AL[Alerter<br/>Intelligent Alerts]
        CB[Chatbot<br/>NLP Engine]
    end

    subgraph "DATA LAYER"
        DB[(MySQL 8<br/>XAMPP)]
        FS[(File System<br/>Images / Reports)]
    end

    WB --> JSP
    MB --> JSP
    RC --> SC

    JSP --> SC
    SC --> AF
    AF --> SC

    SC --> SV
    SV --> DAO
    DAO --> DB
    SV --> UTIL

    AIService[in AIService.java] --> FL
    FL --> PR
    FL --> FC
    FL --> AN
    FL --> RC
    FL --> AL
    FL --> CB
    PR --> DB
    FC --> DB
    AN --> DB
    RC --> DB

    DB --> FS
```

## Technology Stack

```mermaid
graph LR
    subgraph FRONTEND
        HTML[HTML5]
        CSS[CSS3 / Glassmorphism]
        JS[JavaScript / Chart.js]
        BS[Bootstrap 5]
        FA[Font Awesome 6]
    end

    subgraph BACKEND
        JAVA[Java 17 / Jakarta EE]
        SERV[Jakarta Servlets 6.0]
        JDBC[MySQL Connector/J]
        JSTL[JSTL 3.0]
        TOM[Apache Tomcat 10.1]
        MAV[Maven 3.9]
    end

    subgraph AI_ENGINE
        PY[Python 3.14]
        FL_AI[Flask 3.0]
        PD[Pandas]
        NP[NumPy]
        SKL[Scikit-learn 1.8]
        JBL[Joblib]
    end

    subgraph DATABASE
        MYSQL[MySQL 8.0<br/>MariaDB 10.4]
        XAMPP[XAMPP Control Panel]
    end

    HTML --> JSP[JSP Rendering]
    CSS --> JSP
    JS --> JSP
    BS --> CSS
    FA --> CSS

    SERV --> JAVA
    JDBC --> SERV
    JSTL --> JSP
    TOM --> SERV
    MAV --> TOM

    FL_AI --> PY
    PD --> FL_AI
    NP --> FL_AI
    SKL --> FL_AI
    JBL --> SKL

    JDBC --> MYSQL
    JAVA --> MYSQL
    PY --> MYSQL
```

## Data Flow

```mermaid
sequenceDiagram
    participant User as Web Browser
    participant Tomcat as Tomcat Server
    participant Auth as AuthFilter
    participant Servlet as Controller Servlet
    participant Service as Service Layer
    participant DAO as DAO Layer
    participant DB as MySQL Database
    participant Flask as Flask AI API
    participant ML as ML Models

    User->>Tomcat: HTTP Request
    Tomcat->>Auth: Filter Chain
    Auth->>Auth: Check Session / Public Path?
    alt Unauthenticated & Not Public
        Auth-->>User: Redirect to /login
    else Authenticated or Public
        Auth->>Servlet: Forward Request
        Servlet->>Service: Business Logic Call
        Service->>DAO: Data Access Call
        DAO->>DB: SQL Query (PreparedStatement)
        DB-->>DAO: Result Set
        DAO-->>Service: Java Objects
        Service-->>Servlet: Processed Data
        Servlet->>JSP: Set Attributes & Forward
        JSP-->>User: HTML Response
    end

    Note over Servlet,Flask: AI Prediction Flow (AIServlet)
    Servlet->>Flask: HTTP GET /predict/restock/{id}
    Flask->>ML: Load Model & Predict
    ML-->>Flask: Prediction Result
    Flask-->>Servlet: JSON Response
    Servlet-->>User: AI Dashboard Page
```

## Security Architecture

```mermaid
graph TB
    subgraph SECURITY_LAYERS
        L1[Layer 1: SQL Injection Prevention<br/>PreparedStatements + Input Validation]
        L2[Layer 2: Authentication<br/>SHA-256 Password Hashing + Session Management]
        L3[Layer 3: Authorization<br/>AuthFilter @WebFilter /* + Role-Based Access]
        L4[Layer 4: XSS Prevention<br/>Output Encoding + Input Sanitization]
        L5[Layer 5: Session Security<br/>30-min Timeout + HttpOnly Cookies]
        L6[Layer 6: Error Handling<br/>Global Error Pages + Structured Logging]
    end

    REQ[HTTP Request] --> L1
    L1 --> L2
    L2 --> L3
    L3 --> L4
    L4 --> L5
    L5 --> L6
    L6 --> RESP[HTTP Response]
```

## Component Diagram

```mermaid
graph TB
    subgraph "Java Backend (Tomcat 10)"
        CONFIG["AppConstants.java<br/>Central Config"]
        MODEL["10 POJO Models<br/>User, Product, Sales, etc."]
        DAO_LAYER["8 DAO Classes<br/>JDBC + PreparedStatements"]
        SERV_LAYER["10 Service Classes<br/>Business Logic + Validation"]
        CTRL_LAYER["13 Controller Servlets<br/>@WebServlet Annotations"]
        FILTER["AuthFilter<br/>@WebFilter(/*)"]
        LISTENER["AppListener<br/>Startup/Shutdown"]
        UTIL_LAYER["6 Utilities<br/>DB, Email, PDF, Password, Logging, Validation"]
    end

    subgraph "Python AI (Flask on Port 5000)"
        APP_PY["app.py<br/>14 REST Endpoints"]
        CONFIG_PY["config.py<br/>DB + ML Config"]
        PREDICTOR["predictor.py<br/>RandomForest + Fallback"]
        FORECASTER["forecaster.py<br/>GradientBoosting + Fallback"]
        ANALYZER["analyzer.py<br/>RandomForest Classifier"]
        RECOMMENDER["recommender.py<br/>Frequently Bought Together"]
        ALERTER["alerter.py<br/>5 Alert Types"]
        CHATBOT["chatbot.py<br/>14 NLP Intents"]
        DATABASE_PY["database.py<br/>MySQL Connector"]
    end

    subgraph "Database (MySQL 8 / MariaDB 10.4)"
        DB_SCHEMA["smart_ims<br/>12 Tables"]
        TRIGGERS["5 Triggers<br/>auto-stock, alerts, audit"]
        PROCEDURES["5 Stored Procedures<br/>GenerateSalesData, Reports, etc."]
        INDEXES["44 Indexes<br/>Performance Optimization"]
    end

    subgraph "Frontend (JSP + Bootstrap 5)"
        PAGES["20 JSP Pages<br/>Dashboard, Products, Sales, etc."]
        JS_MAIN["main.js<br/>Charts, Theme, Sidebar"]
        JS_AI["ai-dashboard.js<br/>AI Visualization"]
        CSS["style.css<br/>550+ lines Glassmorphism"]
    end

    CTRL_LAYER --> SERV_LAYER
    SERV_LAYER --> DAO_LAYER
    DAO_LAYER --> MODEL
    SERV_LAYER --> UTIL_LAYER
    FILTER --> CTRL_LAYER
    LISTENER --> CONFIG

    APP_PY --> PREDICTOR
    APP_PY --> FORECASTER
    APP_PY --> ANALYZER
    APP_PY --> RECOMMENDER
    APP_PY --> ALERTER
    APP_PY --> CHATBOT
    ALL_AI_SERVICES --> DATABASE_PY
    ALL_AI_SERVICES --> CONFIG_PY

    DAO_LAYER --> DB_SCHEMA
    DATABASE_PY --> DB_SCHEMA
    DB_SCHEMA --> TRIGGERS
    DB_SCHEMA --> PROCEDURES
    DB_SCHEMA --> INDEXES

    PAGES --> JS_MAIN
    PAGES --> JS_AI
    PAGES --> CSS
    CTRL_LAYER --> PAGES
    AIService --> APP_PY
```

## Directory Structure

```
SmartInventoryIMS/
├── pom.xml                          # Maven build (Jakarta Servlet 6.0, JDK 17)
├── .env                             # Environment config (DB, Flask)
├── database/
│   ├── complete_schema.sql          # Full schema + 63 products + triggers + procs
│   └── smart_ims.sql                # Lightweight schema version
├── ai/
│   ├── app.py                       # Flask server (14 endpoints)
│   ├── config.py                    # AI/ML configuration
│   ├── requirements.txt             # Python dependencies
│   ├── models/                      # Trained ML models (.pkl files)
│   ├── services/                    # 7 AI service modules
│   ├── training/                    # 4 model training scripts
│   ├── api_tests/                   # API regression tests
│   └── sample_data/                 # Generated training data
├── src/main/java/com/smartims/
│   ├── config/AppConstants.java     # Centralized app config
│   ├── controller/                  # 13 Servlet controllers
│   ├── service/                     # 10 Business service classes
│   ├── dao/                         # 8 Data Access Objects
│   ├── model/                       # 10 Java POJO models
│   ├── util/                        # 6 Utility classes
│   ├── filter/AuthFilter.java       # Auth filter
│   ├── listener/AppListener.java    # App lifecycle
│   └── exception/AppException.java  # Custom exceptions
├── src/main/webapp/
│   ├── *.jsp (20 files)             # JSP pages
│   ├── WEB-INF/web.xml              # Deployment descriptor
│   ├── css/style.css                # Glassmorphism styles
│   ├── js/main.js                   # Client-side logic
│   └── js/ai-dashboard.js           # AI dashboard visualizations
├── docs/                            # Project documentation
└── tests/                           # Test files
```
