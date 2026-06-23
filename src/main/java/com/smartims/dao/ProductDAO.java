package com.smartims.dao;

import com.smartims.model.Product;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class ProductDAO {

    // Basic CRUD
    private static final String SELECT_ALL =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id " +
        "WHERE p.status = 'active' ORDER BY p.name";

    private static final String SELECT_ALL_INCLUDING_INACTIVE =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id ORDER BY p.name";

    private static final String SELECT_BY_ID =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id WHERE p.product_id = ?";

    private static final String SELECT_BY_BARCODE =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id WHERE p.barcode = ?";

    private static final String SELECT_BY_SKU =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id WHERE p.sku = ?";

    private static final String SEARCH =
        "SELECT p.*, c.name as category_name FROM products p " +
        "LEFT JOIN categories c ON p.category_id = c.category_id " +
        "WHERE (p.name LIKE ? OR p.barcode LIKE ? OR p.sku LIKE ?) AND p.status = 'active' " +
        "ORDER BY p.name";

    private static final String INSERT =
        "INSERT INTO products (category_id, name, description, barcode, sku, unit_price, cost_price, reorder_level, image_url) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String UPDATE =
        "UPDATE products SET category_id=?, name=?, description=?, barcode=?, sku=?, " +
        "unit_price=?, cost_price=?, reorder_level=?, image_url=?, status=? WHERE product_id=?";

    private static final String SOFT_DELETE = "UPDATE products SET status='inactive' WHERE product_id=?";
    private static final String HARD_DELETE = "DELETE FROM products WHERE product_id=?";

    // Count / Stats
    private static final String COUNT_ACTIVE = "SELECT COUNT(*) FROM products WHERE status='active'";
    private static final String COUNT_BY_CATEGORY =
        "SELECT c.name, COUNT(p.product_id) as count FROM categories c " +
        "LEFT JOIN products p ON c.category_id = p.category_id " +
        "WHERE c.status='active' GROUP BY c.name ORDER BY count DESC";
    private static final String TOTAL_STOCK_VALUE =
        "SELECT COALESCE(SUM(p.unit_price * i.quantity), 0) FROM products p " +
        "JOIN inventory i ON p.product_id = i.product_id WHERE p.status='active'";
    private static final String LOW_STOCK_COUNT =
        "SELECT COUNT(*) FROM inventory i JOIN products p ON i.product_id=p.product_id " +
        "WHERE i.quantity <= i.min_quantity AND p.status='active'";

    public List<Product> findAll() {
        return findProducts(SELECT_ALL);
    }

    public List<Product> findAllIncludingInactive() {
        return findProducts(SELECT_ALL_INCLUDING_INACTIVE);
    }

    public Optional<Product> findById(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_ID)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractProduct(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding product by ID: " + id, e);
        }
        return Optional.empty();
    }

    public Optional<Product> findByBarcode(String barcode) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_BARCODE)) {
            stmt.setString(1, barcode);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractProduct(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding product by barcode: " + barcode, e);
        }
        return Optional.empty();
    }

    public Optional<Product> findBySku(String sku) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_SKU)) {
            stmt.setString(1, sku);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractProduct(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding product by SKU: " + sku, e);
        }
        return Optional.empty();
    }

    public List<Product> search(String keyword) {
        List<Product> list = new ArrayList<>();
        String searchTerm = "%" + keyword.trim() + "%";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SEARCH)) {
            stmt.setString(1, searchTerm);
            stmt.setString(2, searchTerm);
            stmt.setString(3, searchTerm);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractProduct(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error searching products with keyword: " + keyword, e);
        }
        return list;
    }

    public List<Product> findByCategory(int categoryId) {
        String sql = SELECT_ALL.replace("WHERE p.status = 'active'",
            "WHERE p.category_id = ? AND p.status = 'active'");
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, categoryId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractProduct(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding products by category: " + categoryId, e);
        }
        return list;
    }

    public int save(Product product) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(INSERT, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, product.getCategoryId());
            stmt.setString(2, product.getName());
            stmt.setString(3, product.getDescription());
            stmt.setString(4, product.getBarcode());
            stmt.setString(5, product.getSku());
            stmt.setDouble(6, product.getUnitPrice());
            stmt.setDouble(7, product.getCostPrice());
            stmt.setInt(8, product.getReorderLevel());
            stmt.setString(9, product.getImageUrl());
            int affected = stmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (rs.next()) return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error saving product: " + product.getName(), e);
        }
        return -1;
    }

    public boolean update(Product product) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE)) {
            stmt.setInt(1, product.getCategoryId());
            stmt.setString(2, product.getName());
            stmt.setString(3, product.getDescription());
            stmt.setString(4, product.getBarcode());
            stmt.setString(5, product.getSku());
            stmt.setDouble(6, product.getUnitPrice());
            stmt.setDouble(7, product.getCostPrice());
            stmt.setInt(8, product.getReorderLevel());
            stmt.setString(9, product.getImageUrl());
            stmt.setString(10, product.getStatus());
            stmt.setInt(11, product.getProductId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error updating product: " + product.getProductId(), e);
            return false;
        }
    }

    public boolean softDelete(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SOFT_DELETE)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error soft-deleting product: " + id, e);
            return false;
        }
    }

    public boolean hardDelete(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(HARD_DELETE)) {
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error hard-deleting product: " + id, e);
            return false;
        }
    }

    // ========== STATISTICS ==========

    public int countActive() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_ACTIVE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting active products", e);
        }
        return 0;
    }

    public double getTotalStockValue() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TOTAL_STOCK_VALUE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error calculating total stock value", e);
        }
        return 0;
    }

    public int getLowStockCount() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(LOW_STOCK_COUNT);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting low stock products", e);
        }
        return 0;
    }

    public List<Object[]> getProductCountByCategory() {
        List<Object[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_BY_CATEGORY);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(new Object[]{rs.getString("name"), rs.getInt("count")});
        } catch (SQLException e) {
            LoggerUtil.error("Error getting product count by category", e);
        }
        return list;
    }

    // ========== BATCH OPERATIONS ==========

    public int[] batchInsert(List<Product> products) {
        String sql = INSERT;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            conn.setAutoCommit(false);
            for (Product p : products) {
                stmt.setInt(1, p.getCategoryId());
                stmt.setString(2, p.getName());
                stmt.setString(3, p.getDescription());
                stmt.setString(4, p.getBarcode());
                stmt.setString(5, p.getSku());
                stmt.setDouble(6, p.getUnitPrice());
                stmt.setDouble(7, p.getCostPrice());
                stmt.setInt(8, p.getReorderLevel());
                stmt.setString(9, p.getImageUrl());
                stmt.addBatch();
            }
            int[] results = stmt.executeBatch();
            conn.commit();
            return results;
        } catch (SQLException e) {
            LoggerUtil.error("Error in batch product insert", e);
            return new int[0];
        }
    }

    // ========== HELPERS ==========

    private List<Product> findProducts(String sql) {
        List<Product> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractProduct(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error executing product query", e);
        }
        return list;
    }

    private Product extractProduct(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setProductId(rs.getInt("product_id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setName(rs.getString("name"));
        p.setDescription(rs.getString("description"));
        p.setBarcode(rs.getString("barcode"));
        p.setSku(rs.getString("sku"));
        p.setUnitPrice(rs.getDouble("unit_price"));
        p.setCostPrice(rs.getDouble("cost_price"));
        p.setReorderLevel(rs.getInt("reorder_level"));
        p.setImageUrl(rs.getString("image_url"));
        p.setStatus(rs.getString("status"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        return p;
    }
}
