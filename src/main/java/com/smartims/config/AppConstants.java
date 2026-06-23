package com.smartims.config;

public final class AppConstants {

    private AppConstants() {}

    // Database
    public static final String DB_URL = getEnv("DB_URL", "jdbc:mysql://localhost:3306/smart_ims?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8");
    public static final String DB_USER = getEnv("DB_USER", "root");
    public static final String DB_PASSWORD = getEnv("DB_PASSWORD", "");
    public static final String DB_DRIVER = getEnv("DB_DRIVER", "com.mysql.cj.jdbc.Driver");

    // Session
    public static final int SESSION_TIMEOUT_SECONDS = 1800;
    public static final String SESSION_USER_ATTR = "user";

    // Pagination
    public static final int DEFAULT_PAGE_SIZE = 25;
    public static final int DEFAULT_PAGE = 1;

    // Tax & Discount
    public static final double DEFAULT_TAX_RATE = 0.08;
    public static final double MAX_DISCOUNT_PERCENT = 0.30;

    // Inventory
    public static final int DEFAULT_MIN_STOCK = 10;
    public static final int DEFAULT_MAX_STOCK = 500;
    public static final int EXPIRY_WARNING_DAYS = 14;

    // File uploads
    public static final long MAX_FILE_SIZE = 5 * 1024 * 1024;
    public static final String UPLOAD_DIR = "uploads";
    public static final String ALLOWED_IMAGE_TYPES = "jpg,jpeg,png,gif,webp";

    // Roles
    public static final String ROLE_ADMIN = "admin";
    public static final String ROLE_STAFF = "staff";

    // Status
    public static final String STATUS_ACTIVE = "active";
    public static final String STATUS_INACTIVE = "inactive";

    // Sales
    public static final String PAYMENT_CASH = "cash";
    public static final String PAYMENT_CARD = "card";
    public static final String PAYMENT_ONLINE = "online";

    // Alerts
    public static final String ALERT_LOW_STOCK = "low_stock";
    public static final String ALERT_OVERSTOCK = "overstock";
    public static final String ALERT_EXPIRING = "expiring";
    public static final String ALERT_SALES_DROP = "sales_drop";
    public static final String ALERT_PREDICTION = "prediction";

    // Severity
    public static final String SEVERITY_INFO = "info";
    public static final String SEVERITY_WARNING = "warning";
    public static final String SEVERITY_CRITICAL = "critical";

    private static String getEnv(String key, String defaultValue) {
        String value = System.getenv(key);
        return value != null && !value.isEmpty() ? value : defaultValue;
    }
}
