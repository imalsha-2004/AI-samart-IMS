package com.smartims.util;

import java.util.regex.Pattern;

public class ValidationUtil {

    private static final Pattern EMAIL_PATTERN =
        Pattern.compile("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE_PATTERN =
        Pattern.compile("^\\+?[0-9]{7,15}$");
    private static final Pattern ALPHANUMERIC_PATTERN =
        Pattern.compile("^[A-Za-z0-9 _.-]+$");
    private static final Pattern NUMERIC_PATTERN =
        Pattern.compile("^\\d+$");
    private static final Pattern DECIMAL_PATTERN =
        Pattern.compile("^\\d+(\\.\\d{1,2})?$");

    private ValidationUtil() {}

    public static boolean isNullOrEmpty(String value) {
        return value == null || value.trim().isEmpty();
    }

    public static boolean isValidEmail(String email) {
        if (isNullOrEmpty(email)) return false;
        return EMAIL_PATTERN.matcher(email).matches() && email.length() <= 100;
    }

    public static boolean isValidPhone(String phone) {
        if (isNullOrEmpty(phone)) return true;
        return PHONE_PATTERN.matcher(phone).matches();
    }

    public static boolean isValidPrice(double price) {
        return price > 0 && price <= 999999.99;
    }

    public static boolean isValidQuantity(int quantity) {
        return quantity >= 0 && quantity <= 999999;
    }

    public static boolean isValidPercentage(double percent) {
        return percent >= 0 && percent <= 100;
    }

    public static boolean isValidPositiveInt(String value) {
        if (isNullOrEmpty(value)) return false;
        return NUMERIC_PATTERN.matcher(value).matches();
    }

    public static boolean isValidDecimal(String value) {
        if (isNullOrEmpty(value)) return false;
        return DECIMAL_PATTERN.matcher(value).matches();
    }

    public static boolean isValidLength(String value, int min, int max) {
        if (value == null) return false;
        int len = value.trim().length();
        return len >= min && len <= max;
    }

    public static String sanitizeInput(String input) {
        if (input == null) return null;
        return input
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#x27;")
            .replace("/", "&#x2F;");
    }

    public static String sanitizeForSQL(String input) {
        if (input == null) return null;
        return input
            .replace("\\", "\\\\")
            .replace("'", "\\'")
            .replace("\"", "\\\"")
            .replace("\0", "\\0")
            .replace("\n", "\\n")
            .replace("\r", "\\r")
            .replace("'", "''");
    }

    public static ValidationResult validateProduct(String name, double price, double cost, int reorderLevel) {
        ValidationResult result = new ValidationResult();

        if (isNullOrEmpty(name) || !isValidLength(name, 2, 200)) {
            result.addError("Product name must be between 2 and 200 characters.");
        }
        if (!isValidPrice(price)) {
            result.addError("Unit price must be greater than 0 and less than $1,000,000.");
        }
        if (!isValidPrice(cost)) {
            result.addError("Cost price must be greater than 0.");
        }
        if (cost > price) {
            result.addError("Cost price must not exceed unit price.");
        }
        if (reorderLevel < 0 || reorderLevel > 10000) {
            result.addError("Reorder level must be between 0 and 10,000.");
        }

        return result;
    }

    public static ValidationResult validateSale(double total, double discount, double tax, double grandTotal) {
        ValidationResult result = new ValidationResult();

        if (total < 0) result.addError("Total amount cannot be negative.");
        if (discount < 0) result.addError("Discount cannot be negative.");
        if (tax < 0) result.addError("Tax cannot be negative.");
        if (grandTotal < 0) result.addError("Grand total cannot be negative.");

        if (discount > total * 0.30) {
            result.addError("Discount exceeds 30% of total amount.");
        }

        return result;
    }

    public static class ValidationResult {
        private final java.util.List<String> errors = new java.util.ArrayList<>();
        private final java.util.List<String> warnings = new java.util.ArrayList<>();

        public void addError(String error) { errors.add(error); }
        public void addWarning(String warning) { warnings.add(warning); }
        public boolean hasErrors() { return !errors.isEmpty(); }
        public boolean hasWarnings() { return !warnings.isEmpty(); }
        public boolean isValid() { return errors.isEmpty(); }
        public java.util.List<String> getErrors() { return errors; }
        public java.util.List<String> getWarnings() { return warnings; }

        public String getErrorSummary() {
            if (!hasErrors()) return null;
            return String.join("; ", errors);
        }

        public String getWarningSummary() {
            if (!hasWarnings()) return null;
            return String.join("; ", warnings);
        }
    }
}
