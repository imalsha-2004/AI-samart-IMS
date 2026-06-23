package com.smartims.model;

import java.sql.Timestamp;
import java.util.Objects;

public class Notification {
    private int notificationId;
    private int userId;
    private String title;
    private String message;
    private String type;
    private boolean isRead;
    private Timestamp createdAt;

    public Notification() {}

    public int getNotificationId() { return notificationId; }
    public void setNotificationId(int notificationId) { this.notificationId = notificationId; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    public boolean isIsRead() { return isRead; }
    public void setIsRead(boolean isRead) { this.isRead = isRead; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getTypeIcon() {
        switch (type) {
            case "success": return "check-circle";
            case "warning": return "exclamation-circle";
            case "error": return "times-circle";
            default: return "info-circle";
        }
    }

    public String getTypeColor() {
        switch (type) {
            case "success": return "#10b981";
            case "warning": return "#f59e0b";
            case "error": return "#ef4444";
            default: return "#3b82f6";
        }
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Notification that = (Notification) o;
        return notificationId == that.notificationId;
    }

    @Override
    public int hashCode() { return Objects.hash(notificationId); }
}
