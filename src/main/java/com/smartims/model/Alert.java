package com.smartims.model;

import java.sql.Timestamp;
import java.util.Objects;

public class Alert {
    private int alertId;
    private Integer productId;
    private String productName;
    private String type;
    private String message;
    private String severity;
    private boolean isRead;
    private Timestamp createdAt;

    public Alert() {}

    public int getAlertId() { return alertId; }
    public void setAlertId(int alertId) { this.alertId = alertId; }
    public Integer getProductId() { return productId; }
    public void setProductId(Integer productId) { this.productId = productId; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public String getSeverity() { return severity; }
    public void setSeverity(String severity) { this.severity = severity; }
    public boolean isIsRead() { return isRead; }
    public void setIsRead(boolean isRead) { this.isRead = isRead; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getTypeLabel() {
        switch (type) {
            case "low_stock": return "Low Stock";
            case "overstock": return "Overstock";
            case "expiring": return "Expiring Soon";
            case "sales_drop": return "Sales Drop";
            case "prediction": return "AI Prediction";
            default: return type;
        }
    }

    public String getSeverityBadgeClass() {
        switch (severity) {
            case "critical": return "danger";
            case "warning": return "warning";
            case "info": return "info";
            default: return "secondary";
        }
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Alert alert = (Alert) o;
        return alertId == alert.alertId;
    }

    @Override
    public int hashCode() { return Objects.hash(alertId); }
}
