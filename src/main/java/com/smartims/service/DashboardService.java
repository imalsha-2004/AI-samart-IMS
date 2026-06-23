package com.smartims.service;

import com.smartims.dao.*;
import java.util.*;

public class DashboardService {

    private final ProductDAO productDAO = new ProductDAO();
    private final SalesDAO salesDAO = new SalesDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final UserDAO userDAO = new UserDAO();
    private final AlertDAO alertDAO = new AlertDAO();

    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalProducts", productDAO.countActive());
        stats.put("totalSales", salesDAO.getTotalCount());
        stats.put("totalRevenue", salesDAO.getTotalRevenue());
        stats.put("todayRevenue", salesDAO.getTodayRevenue());
        stats.put("todaySales", salesDAO.getTodayCount());
        stats.put("totalStockValue", productDAO.getTotalStockValue());
        stats.put("lowStockCount", inventoryDAO.findLowStock().size());
        stats.put("overstockCount", inventoryDAO.findOverstock().size());
        stats.put("totalStockItems", inventoryDAO.count());
        stats.put("totalStockQty", inventoryDAO.getTotalQuantity());
        stats.put("unreadAlerts", alertDAO.getUnreadCount());
        stats.put("unreadNotifications", 0);
        return stats;
    }

    public Map<String, Object> getChartData() {
        Map<String, Object> charts = new LinkedHashMap<>();

        // Daily sales for last 30 days
        charts.put("dailySales", salesDAO.getDailySales(30));

        // Top 10 products
        charts.put("topProducts", salesDAO.getTopProducts(30, 10));

        // Low stock count
        charts.put("lowStockCount", inventoryDAO.findLowStock().size());

        return charts;
    }
}
