package com.smartims.dao;

import com.smartims.model.Alert;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AlertDAO {

    private static final String SELECT_ALL =
        "SELECT a.*, p.name as product_name FROM alerts a " +
        "LEFT JOIN products p ON a.product_id = p.product_id ORDER BY a.created_at DESC";

    private static final String SELECT_UNREAD =
        "SELECT a.*, p.name as product_name FROM alerts a " +
        "LEFT JOIN products p ON a.product_id = p.product_id " +
        "WHERE a.is_read = FALSE ORDER BY a.created_at DESC";

    private static final String SELECT_CRITICAL =
        "SELECT a.*, p.name as product_name FROM alerts a " +
        "LEFT JOIN products p ON a.product_id = p.product_id " +
        "WHERE a.severity = 'critical' AND a.is_read = FALSE ORDER BY a.created_at DESC";

    private static final String SELECT_BY_TYPE =
        "SELECT a.*, p.name as product_name FROM alerts a " +
        "LEFT JOIN products p ON a.product_id = p.product_id " +
        "WHERE a.type = ? ORDER BY a.created_at DESC LIMIT 50";

    private static final String INSERT =
        "INSERT INTO alerts (product_id, type, message, severity) VALUES (?, ?, ?, ?)";

    private static final String MARK_READ = "UPDATE alerts SET is_read = TRUE WHERE alert_id = ?";
    private static final String MARK_ALL_READ = "UPDATE alerts SET is_read = TRUE WHERE is_read = FALSE";
    private static final String DELETE_OLD = "DELETE FROM alerts WHERE created_at < DATE_SUB(CURDATE(), INTERVAL 90 DAY)";
    private static final String COUNT_UNREAD = "SELECT COUNT(*) FROM alerts WHERE is_read = FALSE";
    private static final String COUNT_BY_SEVERITY =
        "SELECT severity, COUNT(*) as count FROM alerts WHERE is_read = FALSE GROUP BY severity";

    public List<Alert> findAll() {
        return findAlerts(SELECT_ALL);
    }

    public List<Alert> findUnread() {
        return findAlerts(SELECT_UNREAD);
    }

    public List<Alert> findCritical() {
        return findAlerts(SELECT_CRITICAL);
    }

    public List<Alert> findByType(String type) {
        List<Alert> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_TYPE)) {
            stmt.setString(1, type);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractAlert(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching alerts by type: " + type, e);
        }
        return list;
    }

    public boolean save(Alert alert) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT)) {
            if (alert.getProductId() != null) stmt.setInt(1, alert.getProductId());
            else stmt.setNull(1, Types.INTEGER);
            stmt.setString(2, alert.getType());
            stmt.setString(3, alert.getMessage());
            stmt.setString(4, alert.getSeverity());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error saving alert", e);
            return false;
        }
    }

    public boolean markAsRead(int alertId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(MARK_READ)) {
            stmt.setInt(1, alertId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error marking alert as read: " + alertId, e);
            return false;
        }
    }

    public boolean markAllAsRead() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(MARK_ALL_READ)) {
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error marking all alerts as read", e);
            return false;
        }
    }

    public boolean cleanOldAlerts() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(DELETE_OLD)) {
            int deleted = stmt.executeUpdate();
            LoggerUtil.info("Cleaned up {} old alerts", deleted);
            return true;
        } catch (SQLException e) {
            LoggerUtil.error("Error cleaning old alerts", e);
            return false;
        }
    }

    public int getUnreadCount() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_UNREAD);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting unread alerts", e);
        }
        return 0;
    }

    public List<Object[]> getCountBySeverity() {
        List<Object[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_BY_SEVERITY);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(new Object[]{rs.getString("severity"), rs.getInt("count")});
        } catch (SQLException e) {
            LoggerUtil.error("Error counting alerts by severity", e);
        }
        return list;
    }

    private List<Alert> findAlerts(String sql) {
        List<Alert> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractAlert(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching alerts", e);
        }
        return list;
    }

    private Alert extractAlert(ResultSet rs) throws SQLException {
        Alert a = new Alert();
        a.setAlertId(rs.getInt("alert_id"));
        a.setProductId(rs.getObject("product_id") != null ? rs.getInt("product_id") : null);
        try { a.setProductName(rs.getString("product_name")); } catch (SQLException ignored) {}
        a.setType(rs.getString("type"));
        a.setMessage(rs.getString("message"));
        a.setSeverity(rs.getString("severity"));
        a.setIsRead(rs.getBoolean("is_read"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        return a;
    }
}
