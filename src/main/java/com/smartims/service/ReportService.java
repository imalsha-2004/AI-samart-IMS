package com.smartims.service;

import com.smartims.dao.*;
import com.smartims.model.*;
import java.sql.Date;
import java.util.*;

public class ReportService {

    private final SalesDAO salesDAO = new SalesDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();
    private final ProductDAO productDAO = new ProductDAO();

    public Map<String, Object> getDashboardStats() {
        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalProducts", productDAO.countActive());
        stats.put("totalSales", salesDAO.getTotalCount());
        stats.put("totalRevenue", salesDAO.getTotalRevenue());
        stats.put("todayRevenue", salesDAO.getTodayRevenue());
        stats.put("todaySales", salesDAO.getTodayCount());
        stats.put("lowStockCount", inventoryDAO.findLowStock().size());
        stats.put("overstockCount", inventoryDAO.findOverstock().size());
        stats.put("totalStockItems", inventoryDAO.count());
        stats.put("totalStockQty", inventoryDAO.getTotalQuantity());
        stats.put("totalStockValue", productDAO.getTotalStockValue());
        return stats;
    }

    public List<Sales> getDailySales(int days) {
        return salesDAO.getDailySales(days);
    }

    public List<Sales> getSalesByDateRange(Date from, Date to) {
        return salesDAO.findByDateRange(from, to);
    }

    public List<Inventory> getLowStockReport() {
        return inventoryDAO.findLowStock();
    }

    public List<Inventory> getOverstockReport() {
        return inventoryDAO.findOverstock();
    }

    public List<Inventory> getExpiryReport(int days) {
        return inventoryDAO.findExpiring(days);
    }

    public List<Object[]> getTopProducts(int days, int limit) {
        return salesDAO.getTopProducts(days, limit);
    }

    public Map<String, Double> getRevenueByCategory() {
        Map<String, Double> catRevenue = new LinkedHashMap<>();
        List<Object[]> catCounts = productDAO.getProductCountByCategory();
        double totalRevenue = salesDAO.getTotalRevenue();
        int totalCats = catCounts.size();

        for (int i = 0; i < catCounts.size(); i++) {
            Object[] row = catCounts.get(i);
            String name = (String) row[0];
            int count = (int) row[1];
            double proportion = totalCats > 0 ? (double) count / totalCats : 0;
            catRevenue.put(name, Math.round(totalRevenue * proportion * 100.0) / 100.0);
        }
        return catRevenue;
    }

    public Map<String, Integer> getPaymentMethodDistribution() {
        Map<String, Integer> dist = new LinkedHashMap<>();
        dist.put("cash", 0);
        dist.put("card", 0);
        dist.put("online", 0);

        List<Sales> allSales = salesDAO.findAll();
        for (Sales s : allSales) {
            String method = s.getPaymentMethod();
            dist.merge(method, 1, Integer::sum);
        }
        return dist;
    }
}
