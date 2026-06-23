package com.smartims.exception;

public class AppException extends RuntimeException {

    private final ErrorCode errorCode;

    public AppException(ErrorCode errorCode, String message) {
        super(message);
        this.errorCode = errorCode;
    }

    public AppException(ErrorCode errorCode, String message, Throwable cause) {
        super(message, cause);
        this.errorCode = errorCode;
    }

    public ErrorCode getErrorCode() {
        return errorCode;
    }

    public String getErrorCodeString() {
        return errorCode != null ? errorCode.getCode() : "UNKNOWN";
    }

    public int getHttpStatus() {
        return errorCode != null ? errorCode.getHttpStatus() : 500;
    }

    public enum ErrorCode {
        // Authentication
        AUTH_INVALID_CREDENTIALS("AUTH_001", "Invalid username or password", 401),
        AUTH_SESSION_EXPIRED("AUTH_002", "Session expired. Please log in again.", 401),
        AUTH_UNAUTHORIZED("AUTH_003", "You do not have permission to perform this action.", 403),
        AUTH_ACCOUNT_DISABLED("AUTH_004", "Your account has been disabled.", 403),

        // Validation
        VALIDATION_FAILED("VAL_001", "Input validation failed", 400),
        VALIDATION_INVALID_EMAIL("VAL_002", "Invalid email format", 400),
        VALIDATION_INVALID_PRICE("VAL_003", "Invalid price value", 400),
        VALIDATION_INVALID_QUANTITY("VAL_004", "Invalid quantity value", 400),
        VALIDATION_MISSING_FIELD("VAL_005", "Required field is missing", 400),

        // Database
        DB_CONNECTION_FAILED("DB_001", "Database connection failed", 500),
        DB_QUERY_FAILED("DB_002", "Database query failed", 500),
        DB_CONSTRAINT_VIOLATION("DB_003", "Database constraint violation", 409),
        DB_DUPLICATE_ENTRY("DB_004", "Duplicate entry detected", 409),
        DB_NOT_FOUND("DB_005", "Record not found", 404),

        // Inventory
        INV_INSUFFICIENT_STOCK("INV_001", "Insufficient stock available", 409),
        INV_INVALID_STOCK("INV_002", "Invalid stock operation", 400),
        INV_PRODUCT_EXPIRED("INV_003", "Product has expired", 400),

        // Sales
        SALE_EMPTY_CART("SALE_001", "Cannot create sale with no items", 400),
        SALE_INVOICE_FAILED("SALE_002", "Failed to generate invoice", 500),

        // File
        FILE_UPLOAD_FAILED("FILE_001", "File upload failed", 500),
        FILE_INVALID_TYPE("FILE_002", "Invalid file type", 400),
        FILE_TOO_LARGE("FILE_003", "File exceeds maximum size", 400),

        // General
        INTERNAL_ERROR("GEN_001", "An internal error occurred", 500),
        OPERATION_FAILED("GEN_002", "Operation failed", 500),
        NOT_IMPLEMENTED("GEN_003", "Feature not implemented", 501);

        private final String code;
        private final String defaultMessage;
        private final int httpStatus;

        ErrorCode(String code, String defaultMessage, int httpStatus) {
            this.code = code;
            this.defaultMessage = defaultMessage;
            this.httpStatus = httpStatus;
        }

        public String getCode() { return code; }
        public String getDefaultMessage() { return defaultMessage; }
        public int getHttpStatus() { return httpStatus; }
    }
}
