package com.smartims.service;

import com.smartims.dao.InventoryDAO;
import com.smartims.exception.AppException;
import com.smartims.model.Inventory;
import java.util.List;
import java.util.Optional;

public class InventoryService {

    private final InventoryDAO inventoryDAO = new InventoryDAO();

    public List<Inventory> getAllInventory() {
        return inventoryDAO.findAll();
    }

    public Optional<Inventory> getByProductId(int productId) {
        return inventoryDAO.findByProductId(productId);
    }

    public boolean addStock(int productId, int quantity, String batchNo) {
        if (quantity <= 0) {
            throw new AppException(AppException.ErrorCode.VALIDATION_INVALID_QUANTITY,
                "Stock quantity must be greater than 0.");
        }
        return inventoryDAO.addStock(productId, quantity, batchNo);
    }

    public boolean updateStock(Inventory inv) {
        if (inv.getQuantity() < 0) {
            throw new AppException(AppException.ErrorCode.VALIDATION_INVALID_QUANTITY,
                "Stock quantity cannot be negative.");
        }
        return inventoryDAO.update(inv);
    }

    public boolean updateQuantity(int productId, int quantity) {
        if (quantity < 0) {
            throw new AppException(AppException.ErrorCode.VALIDATION_INVALID_QUANTITY,
                "Quantity cannot be negative.");
        }
        return inventoryDAO.updateQuantity(productId, quantity);
    }

    public boolean deleteInventory(int inventoryId) {
        return inventoryDAO.delete(inventoryId);
    }

    public boolean reduceStock(int productId, int quantity) {
        if (quantity <= 0) {
            throw new AppException(AppException.ErrorCode.VALIDATION_INVALID_QUANTITY,
                "Reduction quantity must be greater than 0.");
        }
        Optional<Inventory> inv = inventoryDAO.findByProductId(productId);
        if (inv.isPresent() && inv.get().getQuantity() < quantity) {
            throw new AppException(AppException.ErrorCode.INV_INSUFFICIENT_STOCK,
                "Insufficient stock. Available: " + inv.get().getQuantity() + ", Requested: " + quantity);
        }
        return inventoryDAO.reduceStock(productId, quantity);
    }

    public List<Inventory> getLowStockItems() {
        return inventoryDAO.findLowStock();
    }

    public List<Inventory> getOverstockItems() {
        return inventoryDAO.findOverstock();
    }

    public List<Inventory> getExpiringItems(int days) {
        return inventoryDAO.findExpiring(days);
    }

    public List<Inventory> getExpiredItems() {
        return inventoryDAO.findExpired();
    }

    public int getTotalItems() {
        return inventoryDAO.count();
    }

    public int getTotalQuantity() {
        return inventoryDAO.getTotalQuantity();
    }
}
