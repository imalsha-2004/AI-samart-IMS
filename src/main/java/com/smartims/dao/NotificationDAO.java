package com.smartims.dao;

import com.smartims.model.Notification;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class NotificationDAO {

    private static final String SELECT_BY_USER =
        "SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC";

    private static final String SELECT_UNREAD_BY_USER =
        "SELECT * FROM notifications WHERE user_id = ? AND is_read = FALSE ORDER BY created_at DESC";

    private static final String SELECT_LATEST =
        "SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC LIMIT 10";

    private static final String INSERT =
        "INSERT INTO notifications (user_id, title, message, type) VALUES (?, ?, ?, ?)";

    private static final String MARK_READ = "UPDATE notifications SET is_read = TRUE WHERE notification_id = ?";
    private static final String MARK_ALL_READ_BY_USER =
        "UPDATE notifications SET is_read = TRUE WHERE user_id = ? AND is_read = FALSE";
    private static final String MARK_ALL_READ = "UPDATE notifications SET is_read = TRUE";

    private static final String COUNT_UNREAD_BY_USER =
        "SELECT COUNT(*) FROM notifications WHERE user_id = ? AND is_read = FALSE";
    private static final String COUNT_ALL = "SELECT COUNT(*) FROM notifications";

    public List<Notification> findByUser(int userId) {
        return findNotifications(SELECT_BY_USER, userId);
    }

    public List<Notification> findUnreadByUser(int userId) {
        return findNotifications(SELECT_UNREAD_BY_USER, userId);
    }

    public List<Notification> findLatest(int userId) {
        List<Notification> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_LATEST)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractNotification(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching latest notifications", e);
        }
        return list;
    }

    public boolean save(Notification note) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT)) {
            stmt.setInt(1, note.getUserId());
            stmt.setString(2, note.getTitle());
            stmt.setString(3, note.getMessage());
            stmt.setString(4, note.getType());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error saving notification", e);
            return false;
        }
    }

    public boolean markAsRead(int notificationId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(MARK_READ)) {
            stmt.setInt(1, notificationId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error marking notification as read: " + notificationId, e);
            return false;
        }
    }

    public boolean markAllAsRead(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(MARK_ALL_READ_BY_USER)) {
            stmt.setInt(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error marking all notifications as read for user: " + userId, e);
            return false;
        }
    }

    public int getUnreadCount(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_UNREAD_BY_USER)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error counting unread notifications for user: " + userId, e);
        }
        return 0;
    }

    public int getTotalCount() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_ALL);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting total notifications", e);
        }
        return 0;
    }

    private List<Notification> findNotifications(String sql, int userId) {
        List<Notification> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractNotification(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching notifications for user: " + userId, e);
        }
        return list;
    }

    private Notification extractNotification(ResultSet rs) throws SQLException {
        Notification n = new Notification();
        n.setNotificationId(rs.getInt("notification_id"));
        n.setUserId(rs.getInt("user_id"));
        n.setTitle(rs.getString("title"));
        n.setMessage(rs.getString("message"));
        n.setType(rs.getString("type"));
        n.setIsRead(rs.getBoolean("is_read"));
        n.setCreatedAt(rs.getTimestamp("created_at"));
        return n;
    }
}
