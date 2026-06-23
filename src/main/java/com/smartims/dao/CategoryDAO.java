package com.smartims.dao;

import com.smartims.model.Category;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class CategoryDAO {

    private static final String SELECT_ALL = "SELECT * FROM categories WHERE status='active' ORDER BY name";
    private static final String SELECT_ALL_INCL_INACTIVE = "SELECT * FROM categories ORDER BY name";
    private static final String SELECT_BY_ID = "SELECT * FROM categories WHERE category_id = ?";
    private static final String INSERT = "INSERT INTO categories (name, description) VALUES (?, ?)";
    private static final String UPDATE = "UPDATE categories SET name=?, description=?, status=? WHERE category_id=?";
    private static final String DELETE = "DELETE FROM categories WHERE category_id=?";
    private static final String SOFT_DELETE = "UPDATE categories SET status='inactive' WHERE category_id=?";
    private static final String COUNT = "SELECT COUNT(*) FROM categories WHERE status='active'";
    private static final String PRODUCT_COUNT = "SELECT COUNT(*) FROM products WHERE category_id=? AND status='active'";

    public List<Category> findAll() {
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ALL);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractCategory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching all categories", e);
        }
        return list;
    }

    public List<Category> findAllIncludingInactive() {
        List<Category> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ALL_INCL_INACTIVE);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractCategory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching all categories (incl inactive)", e);
        }
        return list;
    }

    public Optional<Category> findById(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_ID)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractCategory(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding category by ID: " + id, e);
        }
        return Optional.empty();
    }

    public int save(Category category) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setString(1, category.getName());
            stmt.setString(2, category.getDescription());
            int affected = stmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error saving category: " + category.getName(), e);
        }
        return -1;
    }

    public boolean update(Category category) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE)) {
            stmt.setString(1, category.getName());
            stmt.setString(2, category.getDescription());
            stmt.setString(3, category.getStatus());
            stmt.setInt(4, category.getCategoryId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error updating category: " + category.getCategoryId(), e);
            return false;
        }
    }

    public boolean delete(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(DELETE)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error deleting category: " + id, e);
            return false;
        }
    }

    public boolean softDelete(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SOFT_DELETE)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error soft-deleting category: " + id, e);
            return false;
        }
    }

    public int count() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting categories", e);
        }
        return 0;
    }

    public int getProductCount(int categoryId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(PRODUCT_COUNT)) {
            stmt.setInt(1, categoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error counting products in category: " + categoryId, e);
        }
        return 0;
    }

    private Category extractCategory(ResultSet rs) throws SQLException {
        Category c = new Category();
        c.setCategoryId(rs.getInt("category_id"));
        c.setName(rs.getString("name"));
        c.setDescription(rs.getString("description"));
        c.setStatus(rs.getString("status"));
        c.setCreatedAt(rs.getTimestamp("created_at"));
        c.setUpdatedAt(rs.getTimestamp("updated_at"));
        return c;
    }
}
