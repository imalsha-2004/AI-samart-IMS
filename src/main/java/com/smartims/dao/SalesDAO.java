package com.smartims.dao;

import com.smartims.model.Sales;
import com.smartims.model.SalesItem;
import com.smartims.util.DBConnection;
import com.smartims.util.LoggerUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

public class SalesDAO {

    // Sale headers
    private static final String SELECT_ALL =
        "SELECT s.*, u.full_name as user_name FROM sales s " +
        "LEFT JOIN users u ON s.user_id = u.user_id ORDER BY s.sale_date DESC";

    private static final String SELECT_BY_ID =
        "SELECT s.*, u.full_name as user_name FROM sales s " +
        "LEFT JOIN users u ON s.user_id = u.user_id WHERE s.sale_id = ?";

    private static final String INSERT_SALE =
        "INSERT INTO sales (user_id, invoice_number, customer_name, customer_email, customer_phone, " +
        "total_amount, discount, tax, grand_total, payment_method) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    private static final String INSERT_ITEM =
        "INSERT INTO sales_items (sale_id, product_id, quantity, unit_price, total_price) VALUES (?, ?, ?, ?, ?)";

    // Date range queries
    private static final String SELECT_BY_DATE_RANGE =
        "SELECT s.*, u.full_name as user_name FROM sales s " +
        "LEFT JOIN users u ON s.user_id = u.user_id " +
        "WHERE DATE(s.sale_date) BETWEEN ? AND ? ORDER BY s.sale_date DESC";

    private static final String SELECT_ITEMS_BY_SALE =
        "SELECT si.*, p.name as product_name, p.barcode as product_barcode FROM sales_items si " +
        "LEFT JOIN products p ON si.product_id = p.product_id WHERE si.sale_id = ?";

    private static final String SELECT_DAILY_SALES =
        "SELECT DATE(s.sale_date) as sale_day, COUNT(*) as sale_count, " +
        "COALESCE(SUM(s.grand_total), 0) as daily_revenue " +
        "FROM sales s WHERE s.sale_date >= DATE_SUB(CURDATE(), INTERVAL ? DAY) " +
        "GROUP BY DATE(s.sale_date) ORDER BY sale_day";

    private static final String SELECT_TOP_PRODUCTS =
        "SELECT p.product_id, p.name, SUM(si.quantity) as total_qty, " +
        "SUM(si.total_price) as total_revenue, COUNT(DISTINCT s.sale_id) as sale_count " +
        "FROM sales_items si JOIN products p ON si.product_id = p.product_id " +
        "JOIN sales s ON si.sale_id = s.sale_id " +
        "WHERE s.sale_date >= DATE_SUB(CURDATE(), INTERVAL ? DAY) " +
        "GROUP BY p.product_id, p.name ORDER BY total_qty DESC LIMIT ?";

    // Stats
    private static final String TODAY_REVENUE = "SELECT COALESCE(SUM(grand_total),0) FROM sales WHERE DATE(sale_date) = CURDATE()";
    private static final String TODAY_COUNT = "SELECT COUNT(*) FROM sales WHERE DATE(sale_date) = CURDATE()";
    private static final String TOTAL_REVENUE = "SELECT COALESCE(SUM(grand_total),0) FROM sales";
    private static final String TOTAL_COUNT = "SELECT COUNT(*) FROM sales";
    private static final String LATEST_INVOICE = "SELECT invoice_number FROM sales ORDER BY sale_id DESC LIMIT 1";

    public List<Sales> findAll() {
        List<Sales> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ALL);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractSales(rs));
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching all sales", e);
        }
        return list;
    }

    public Optional<Sales> findById(int saleId) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_ID)) {
            stmt.setInt(1, saleId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Sales sale = extractSales(rs);
                    sale.setItems(findItemsBySaleId(saleId));
                    return Optional.of(sale);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error finding sale by ID: " + saleId, e);
        }
        return Optional.empty();
    }

    public List<Sales> findByDateRange(Date from, Date to) {
        List<Sales> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_BY_DATE_RANGE)) {
            stmt.setDate(1, from);
            stmt.setDate(2, to);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractSales(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching sales by date range", e);
        }
        return list;
    }

    public List<SalesItem> findItemsBySaleId(int saleId) {
        List<SalesItem> items = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_ITEMS_BY_SALE)) {
            stmt.setInt(1, saleId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) items.add(extractItem(rs));
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error fetching items for sale: " + saleId, e);
        }
        return items;
    }

    /**
     * Creates a sale with all its items in a single transaction.
     * Returns the generated sale ID, or -1 on failure.
     */
    public int createSale(Sales sale) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Insert sale header
            int saleId;
            try (PreparedStatement stmt = conn.prepareStatement(INSERT_SALE, Statement.RETURN_GENERATED_KEYS)) {
                stmt.setInt(1, sale.getUserId());
                stmt.setString(2, sale.getInvoiceNumber());
                stmt.setString(3, sale.getCustomerName());
                stmt.setString(4, sale.getCustomerEmail());
                stmt.setString(5, sale.getCustomerPhone());
                stmt.setDouble(6, sale.getTotalAmount());
                stmt.setDouble(7, sale.getDiscount());
                stmt.setDouble(8, sale.getTax());
                stmt.setDouble(9, sale.getGrandTotal());
                stmt.setString(10, sale.getPaymentMethod());
                stmt.executeUpdate();

                try (ResultSet rs = stmt.getGeneratedKeys()) {
                    if (!rs.next()) throw new SQLException("Failed to get sale ID");
                    saleId = rs.getInt(1);
                }
            }

            // 2. Insert sale items (inventory reduction handled by DB trigger after_sale_item_insert)
            try (PreparedStatement itemStmt = conn.prepareStatement(INSERT_ITEM)) {
                for (SalesItem item : sale.getItems()) {
                    itemStmt.setInt(1, saleId);
                    itemStmt.setInt(2, item.getProductId());
                    itemStmt.setInt(3, item.getQuantity());
                    itemStmt.setDouble(4, item.getUnitPrice());
                    itemStmt.setDouble(5, item.getTotalPrice());
                    itemStmt.addBatch();
                }
                itemStmt.executeBatch();
            }

            conn.commit();
            LoggerUtil.logAction("system", "SALE_CREATE", "Sale " + sale.getInvoiceNumber() + " created with " +
                sale.getItems().size() + " items, total $" + sale.getGrandTotal());
            return saleId;

        } catch (SQLException e) {
            LoggerUtil.error("Error creating sale", e);
            if (conn != null) DBConnection.rollback(conn);
            return -1;
        } finally {
            if (conn != null) {
                DBConnection.setTransactionMode(conn, true);
                try { conn.close(); } catch (SQLException ignored) {}
            }
        }
    }

    // ========== STATISTICS ==========

    public double getTodayRevenue() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TODAY_REVENUE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error getting today's revenue", e);
        }
        return 0;
    }

    public int getTodayCount() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TODAY_COUNT);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error getting today's sale count", e);
        }
        return 0;
    }

    public double getTotalRevenue() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TOTAL_REVENUE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error getting total revenue", e);
        }
        return 0;
    }

    public int getTotalCount() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(TOTAL_COUNT);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error getting total sale count", e);
        }
        return 0;
    }

    public String getLatestInvoiceNumber() {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(LATEST_INVOICE);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getString(1);
        } catch (SQLException e) {
            LoggerUtil.error("Error getting latest invoice number", e);
        }
        return null;
    }

    public List<Sales> getDailySales(int days) {
        List<Sales> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_DAILY_SALES)) {
            stmt.setInt(1, days);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Sales s = new Sales();
                    s.setSaleDate(Timestamp.valueOf(rs.getString("sale_day") + " 00:00:00"));
                    s.setGrandTotal(rs.getDouble("daily_revenue"));
                    s.setTotalAmount(rs.getDouble("sale_count"));
                    list.add(s);
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error getting daily sales", e);
        }
        return list;
    }

    public List<Object[]> getTopProducts(int days, int limit) {
        List<Object[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(SELECT_TOP_PRODUCTS)) {
            stmt.setInt(1, days);
            stmt.setInt(2, limit);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(new Object[]{
                        rs.getInt("product_id"),
                        rs.getString("name"),
                        rs.getInt("total_qty"),
                        rs.getDouble("total_revenue"),
                        rs.getInt("sale_count")
                    });
                }
            }
        } catch (SQLException e) {
            LoggerUtil.error("Error getting top products", e);
        }
        return list;
    }

    // ========== EXTRACTORS ==========

    private Sales extractSales(ResultSet rs) throws SQLException {
        Sales s = new Sales();
        s.setSaleId(rs.getInt("sale_id"));
        s.setUserId(rs.getInt("user_id"));
        s.setUserName(rs.getString("user_name"));
        s.setInvoiceNumber(rs.getString("invoice_number"));
        s.setCustomerName(rs.getString("customer_name"));
        s.setCustomerEmail(rs.getString("customer_email"));
        s.setCustomerPhone(rs.getString("customer_phone"));
        s.setTotalAmount(rs.getDouble("total_amount"));
        s.setDiscount(rs.getDouble("discount"));
        s.setTax(rs.getDouble("tax"));
        s.setGrandTotal(rs.getDouble("grand_total"));
        s.setPaymentMethod(rs.getString("payment_method"));
        s.setSaleDate(rs.getTimestamp("sale_date"));
        return s;
    }

    private SalesItem extractItem(ResultSet rs) throws SQLException {
        SalesItem item = new SalesItem();
        item.setItemId(rs.getInt("item_id"));
        item.setSaleId(rs.getInt("sale_id"));
        item.setProductId(rs.getInt("product_id"));
        try { item.setProductName(rs.getString("product_name")); } catch (SQLException ignored) {}
        try { item.setProductBarcode(rs.getString("product_barcode")); } catch (SQLException ignored) {}
        item.setQuantity(rs.getInt("quantity"));
        item.setUnitPrice(rs.getDouble("unit_price"));
        item.setTotalPrice(rs.getDouble("total_price"));
        return item;
    }
}
