package com.smartims.service;

import com.smartims.dao.*;
import com.smartims.exception.AppException;
import com.smartims.model.*;
import com.smartims.util.ValidationUtil;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.List;
import java.util.Optional;

public class SalesService {

    private final SalesDAO salesDAO = new SalesDAO();
    private final ProductDAO productDAO = new ProductDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();

    public List<Sales> getAllSales() {
        return salesDAO.findAll();
    }

    public Optional<Sales> getSaleById(int saleId) {
        return salesDAO.findById(saleId);
    }

    public List<Sales> getSalesByDateRange(Date from, Date to) {
        return salesDAO.findByDateRange(from, to);
    }

    public int createSale(Sales sale) {
        // Validate sale has items
        if (sale.getItems() == null || sale.getItems().isEmpty()) {
            throw new AppException(AppException.ErrorCode.SALE_EMPTY_CART,
                "Cannot create a sale with no items.");
        }

        // Validate each item has sufficient stock
        for (SalesItem item : sale.getItems()) {
            Optional<Inventory> inv = inventoryDAO.findByProductId(item.getProductId());
            if (inv.isEmpty()) {
                throw new AppException(AppException.ErrorCode.DB_NOT_FOUND,
                    "Product ID " + item.getProductId() + " not found in inventory.");
            }
            if (inv.get().getQuantity() < item.getQuantity()) {
                throw new AppException(AppException.ErrorCode.INV_INSUFFICIENT_STOCK,
                    "Insufficient stock for product ID " + item.getProductId() +
                    ". Available: " + inv.get().getQuantity() + ", requested: " + item.getQuantity());
            }
        }

        // Validate financials
        ValidationUtil.ValidationResult financialResult = ValidationUtil.validateSale(
            sale.getTotalAmount(), sale.getDiscount(), sale.getTax(), sale.getGrandTotal());
        if (!financialResult.isValid()) {
            throw new AppException(AppException.ErrorCode.VALIDATION_FAILED, financialResult.getErrorSummary());
        }

        // Generate invoice number
        if (sale.getInvoiceNumber() == null || sale.getInvoiceNumber().isEmpty()) {
            sale.setInvoiceNumber(generateInvoiceNumber());
        }

        return salesDAO.createSale(sale);
    }

    public double getTodayRevenue() {
        return salesDAO.getTodayRevenue();
    }

    public int getTodaySalesCount() {
        return salesDAO.getTodayCount();
    }

    public double getTotalRevenue() {
        return salesDAO.getTotalRevenue();
    }

    public int getTotalSalesCount() {
        return salesDAO.getTotalCount();
    }

    public List<Object[]> getTopProducts(int days, int limit) {
        return salesDAO.getTopProducts(days, limit);
    }

    public List<Sales> getDailySales(int days) {
        return salesDAO.getDailySales(days);
    }

    private String generateInvoiceNumber() {
        String prefix = "INV-" + new SimpleDateFormat("yyyyMMdd").format(new java.util.Date()) + "-";
        String last = salesDAO.getLatestInvoiceNumber();
        int seq = 1;
        if (last != null && last.startsWith(prefix)) {
            try {
                seq = Integer.parseInt(last.substring(last.lastIndexOf('-') + 1)) + 1;
            } catch (NumberFormatException ignored) {}
        }
        return prefix + String.format("%04d", seq);
    }
}
