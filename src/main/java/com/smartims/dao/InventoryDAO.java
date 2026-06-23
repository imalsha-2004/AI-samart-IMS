package com.smartims.dao;

import com.smartims.model.Inventory;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class InventoryDAO {

    private static final String SELECT_ALL =
        "SELECT i.*, p.name as product_name, c.name as category_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "LEFT JOIN categories c ON p.category_id = c.category_id " +
        "WHERE p.status = 'active' ORDER BY p.name";

    private static final String SELECT_BY_PRODUCT_ID =
        "SELECT i.*, p.name as product_name, c.name as category_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "LEFT JOIN categories c ON p.category_id = c.category_id " +
        "WHERE i.product_id = ?";

    private static final String SELECT_BY_ID =
        "SELECT i.*, p.name as product_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id WHERE i.inventory_id = ?";

    private static final String UPSERT =
        "INSERT INTO inventory (product_id, quantity, min_quantity, max_quantity, reorder_qty, batch_number, location) " +
        "VALUES (?, ?, ?, ?, ?, ?, ?) " +
        "ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), batch_number = VALUES(batch_number)";

    private static final String UPDATE =
        "UPDATE inventory SET quantity=?, min_quantity=?, max_quantity=?, reorder_qty=?, " +
        "expiry_date=?, batch_number=?, location=? WHERE product_id=?";

    private static final String UPDATE_QUANTITY = "UPDATE inventory SET quantity = ? WHERE product_id = ?";
    private static final String REDUCE_STOCK = "UPDATE inventory SET quantity = quantity - ? WHERE product_id = ? AND quantity >= ?";
    private static final String ADD_STOCK = "UPDATE inventory SET quantity = quantity + ? WHERE product_id = ?";
    private static final String DELETE = "DELETE FROM inventory WHERE inventory_id = ?";

    // Special queries
    private static final String LOW_STOCK =
        "SELECT i.*, p.name as product_name, c.name as category_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "LEFT JOIN categories c ON p.category_id = c.category_id " +
        "WHERE i.quantity <= i.min_quantity AND p.status = 'active' ORDER BY i.quantity ASC";

    private static final String OVERSTOCK =
        "SELECT i.*, p.name as product_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "WHERE i.quantity >= i.max_quantity AND p.status = 'active' ORDER BY i.quantity DESC";

    private static final String EXPIRING =
        "SELECT i.*, p.name as product_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "WHERE i.expiry_date IS NOT NULL AND i.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL ? DAY) " +
        "AND p.status = 'active' ORDER BY i.expiry_date ASC";

    private static final String EXPIRED =
        "SELECT i.*, p.name as product_name FROM inventory i " +
        "JOIN products p ON i.product_id = p.product_id " +
        "WHERE i.expiry_date IS NOT NULL AND i.expiry_date < CURDATE() AND p.status = 'active'";

    private static final String COUNT_ACTIVE = "SELECT COUNT(*) FROM inventory i JOIN products p ON i.product_id=p.product_id WHERE p.status='active'";
    private static final String TOTAL_QTY = "SELECT COALESCE(SUM(i.quantity),0) FROM inventory i JOIN products p ON i.product_id=p.product_id WHERE p.status='active'";

    public List<Inventory> findAll() {
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ALL);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractInventory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching all inventory", e);
        }
        return list;
    }

    public Optional<Inventory> findByProductId(int productId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_PRODUCT_ID)) {
            stmt.setInt(1, productId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractInventory(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding inventory by product ID: " + productId, e);
        }
        return Optional.empty();
    }

    public Optional<Inventory> findById(int id) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_ID)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) return Optional.of(extractInventory(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding inventory by ID: " + id, e);
        }
        return Optional.empty();
    }

    public boolean addStock(int productId, int quantity, String batchNo) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(ADD_STOCK)) {
            stmt.setInt(1, quantity);
            stmt.setInt(2, productId);
            boolean updated = stmt.executeUpdate() > 0;
            if (updated && batchNo != null && !batchNo.isEmpty()) {
                try (PreparedStatement updateBatch = conn.prepareStatement(
                    "UPDATE inventory SET batch_number = ? WHERE product_id = ?")) {
                    updateBatch.setString(1, batchNo);
                    updateBatch.setInt(2, productId);
                    updateBatch.executeUpdate();
                }
            }
            return updated;
        } catch (SQLException e) {
            LoggerUtil.error("Error adding stock for product: " + productId, e);
            return false;
        }
    }

    public boolean upsertStock(int productId, int quantity, int minQty, int maxQty, int reorderQty, String batchNo, String location) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPSERT)) {
            stmt.setInt(1, productId);
            stmt.setInt(2, quantity);
            stmt.setInt(3, minQty);
            stmt.setInt(4, maxQty);
            stmt.setInt(5, reorderQty);
            stmt.setString(6, batchNo);
            stmt.setString(7, location);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error upserting stock for product: " + productId, e);
            return false;
        }
    }

    public boolean update(Inventory inv) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE)) {
            stmt.setInt(1, inv.getQuantity());
            stmt.setInt(2, inv.getMinQuantity());
            stmt.setInt(3, inv.getMaxQuantity());
            stmt.setInt(4, inv.getReorderQty());
            stmt.setDate(5, inv.getExpiryDate());
            stmt.setString(6, inv.getBatchNumber());
            stmt.setString(7, inv.getLocation());
            stmt.setInt(8, inv.getProductId());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error updating inventory for product: " + inv.getProductId(), e);
            return false;
        }
    }

    public boolean reduceStock(int productId, int quantity) {
        try {
            Connection conn = DBConnection.getConnection();
            try (PreparedStatement stmt = conn.prepareStatement(REDUCE_STOCK)) {
                stmt.setInt(1, quantity);
                stmt.setInt(2, productId);
                stmt.setInt(3, quantity);
                return stmt.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error reducing stock for product: " + productId, e);
            return false;
        }
    }

    public boolean updateQuantity(int productId, int quantity) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(UPDATE_QUANTITY)) {
            stmt.setInt(1, quantity);
            stmt.setInt(2, productId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error updating quantity for product: " + productId, e);
            return false;
        }
    }

    public boolean delete(int inventoryId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(DELETE)) {
            stmt.setInt(1, inventoryId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            LoggerUtil.error("Error deleting inventory: " + inventoryId, e);
            return false;
        }
    }

    // ========== SPECIAL QUERIES ==========

    public List<Inventory> findLowStock() {
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(LOW_STOCK);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractInventory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching low stock items", e);
        }
        return list;
    }

    public List<Inventory> findOverstock() {
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(OVERSTOCK);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractInventory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching overstock items", e);
        }
        return list;
    }

    public List<Inventory> findExpiring(int days) {
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(EXPIRING)) {
            stmt.setInt(1, days);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractInventory(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching expiring items", e);
        }
        return list;
    }

    public List<Inventory> findExpired() {
        List<Inventory> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(EXPIRED);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractInventory(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching expired items", e);
        }
        return list;
    }

    public int count() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(COUNT_ACTIVE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error counting inventory records", e);
        }
        return 0;
    }

    public int getTotalQuantity() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TOTAL_QTY);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error calculating total inventory quantity", e);
        }
        return 0;
    }

    private Inventory extractInventory(ResultSet rs) throws SQLException {
        Inventory i = new Inventory();
        i.setInventoryId(rs.getInt("inventory_id"));
        i.setProductId(rs.getInt("product_id"));
        i.setProductName(rs.getString("product_name"));
        try { i.setCategoryName(rs.getString("category_name")); } catch (SQLException ignored) {}
        i.setQuantity(rs.getInt("quantity"));
        i.setMinQuantity(rs.getInt("min_quantity"));
        i.setMaxQuantity(rs.getInt("max_quantity"));
        try { i.setReorderQty(rs.getInt("reorder_qty")); } catch (SQLException ignored) {}
        i.setExpiryDate(rs.getDate("expiry_date"));
        i.setBatchNumber(rs.getString("batch_number"));
        i.setLocation(rs.getString("location"));
        i.setLastUpdated(rs.getTimestamp("last_updated"));
        return i;
    }
}
