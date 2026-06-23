package com.smartims.dao;

import com.smartims.config.AppConstants;
import com.smartims.model.User;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class UserDAO {

    private static final String SELECT_BY_ID = "SELECT * FROM users WHERE user_id = ?";
    private static final String SELECT_BY_USERNAME = "SELECT * FROM users WHERE username = ?";
    private static final String AUTHENTICATE = "SELECT * FROM users WHERE username = ? AND password = ? AND status = 'active'";
    private static final String SELECT_ALL = "SELECT * FROM users ORDER BY created_at DESC";
    private static final String SELECT_ACTIVE = "SELECT * FROM users WHERE status = 'active' ORDER BY full_name";
    private static final String INSERT = "INSERT INTO users (username, password, full_name, email, phone, role) VALUES (?, ?, ?, ?, ?, ?)";
    private static final String UPDATE = "UPDATE users SET full_name=?, email=?, phone=?, role=?, status=? WHERE user_id=?";
    private static final String DELETE = "DELETE FROM users WHERE user_id = ?";
    private static final String UPDATE_PASSWORD = "UPDATE users SET password = ? WHERE user_id = ?";
    private static final String UPDATE_LAST_LOGIN = "UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE user_id = ?";
    private static final String COUNT_BY_ROLE = "SELECT role, COUNT(*) as count FROM users GROUP BY role";

    public Optional<User> findById(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_ID)) {
            stmt.setInt(1, userId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractUser(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding user by ID: " + userId, e);
        }
        return Optional.empty();
    }

    public Optional<User> findByUsername(String username) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_USERNAME)) {
            stmt.setString(1, username);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractUser(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding user by username: " + username, e);
        }
        return Optional.empty();
    }

    public Optional<User> authenticate(String username, String hashedPassword) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(AUTHENTICATE)) {
            stmt.setString(1, username);
            stmt.setString(2, hashedPassword);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = extractUser(rs);
                    updateLastLogin(user.getUserId());
                    LoggerUtil.logAction(username, "LOGIN", "User logged in successfully");
                    return Optional.of(user);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Authentication error for user: " + username, e);
        }
        return Optional.empty();
    }

    public List<User> findAll() {
        List<User> users = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ALL);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) users.add(extractUser(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching all users", e);
        }
        return users;
    }

    public List<User> findActiveUsers() {
        List<User> users = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ACTIVE);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) users.add(extractUser(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching active users", e);
        }
        return users;
    }

    public int save(User user) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, user.getUsername());
            stmt.setString(2, user.getPassword());
            stmt.setString(3, user.getFullName());
            stmt.setString(4, user.getEmail());
            stmt.setString(5, user.getPhone());
            stmt.setString(6, user.getRole());
            int affected = stmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error saving user: " + user.getUsername(), e);
        }
        return -1;
    }

    public boolean update(User user) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE)) {
            stmt.setString(1, user.getFullName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPhone());
            stmt.setString(4, user.getRole());
            stmt.setString(5, user.getStatus());
            stmt.setInt(6, user.getUserId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error updating user: " + user.getUserId(), e);
            return false;
        }
    }

    public boolean delete(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(DELETE)) {
            stmt.setInt(1, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error deleting user: " + userId, e);
            return false;
        }
    }

    public boolean changePassword(int userId, String newHashedPassword) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE_PASSWORD)) {
            stmt.setString(1, newHashedPassword);
            stmt.setInt(2, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error changing password for user: " + userId, e);
            return false;
        }
    }

    private void updateLastLogin(int userId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE_LAST_LOGIN)) {
            stmt.setInt(1, userId);
            stmt.executeUpdate();
        } catch (SQLException e) {
            LoggerUtil.warning("Failed to update last login for user: " + userId);
        }
    }

    public int getStaffCount() {
        int count = 0;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_BY_ROLE);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) count += rs.getInt("count");
            return count;
        } catch (SQLException e) {
            LoggerUtil.error("Error counting users by role", e);
            return 0;
        }
    }

    public boolean isUsernameTaken(String username, int excludeUserId) {
        String sql = "SELECT COUNT(*) FROM users WHERE username = ? AND user_id != ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, username);
            stmt.setInt(2, excludeUserId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error checking username availability", e);
            return true;
        }
    }

    private User extractUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setUserId(rs.getInt("user_id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setFullName(rs.getString("full_name"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setRole(rs.getString("role"));
        user.setStatus(rs.getString("status"));
        user.setLastLogin(rs.getTimestamp("last_login"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        user.setUpdatedAt(rs.getTimestamp("updated_at"));
        return user;
    }
}
