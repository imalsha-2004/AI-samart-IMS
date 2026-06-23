package com.smartims.model;

import java.sql.Timestamp;
import java.sql.Date;
import java.util.Objects;

public class Inventory {
    private int inventoryId;
    private int productId;
    private String productName;
    private String categoryName;
    private int quantity;
    private int minQuantity;
    private int maxQuantity;
    private int reorderQty;
    private Date expiryDate;
    private String batchNumber;
    private String location;
    private Timestamp lastUpdated;

    public Inventory() {}

    public int getInventoryId() { return inventoryId; }
    public void setInventoryId(int inventoryId) { this.inventoryId = inventoryId; }
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public int getMinQuantity() { return minQuantity; }
    public void setMinQuantity(int minQuantity) { this.minQuantity = minQuantity; }
    public int getMaxQuantity() { return maxQuantity; }
    public void setMaxQuantity(int maxQuantity) { this.maxQuantity = maxQuantity; }
    public int getReorderQty() { return reorderQty; }
    public void setReorderQty(int reorderQty) { this.reorderQty = reorderQty; }
    public Date getExpiryDate() { return expiryDate; }
    public void setExpiryDate(Date expiryDate) { this.expiryDate = expiryDate; }
    public String getBatchNumber() { return batchNumber; }
    public void setBatchNumber(String batchNumber) { this.batchNumber = batchNumber; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public Timestamp getLastUpdated() { return lastUpdated; }
    public void setLastUpdated(Timestamp lastUpdated) { this.lastUpdated = lastUpdated; }

    // Computed status
    public String getStockStatus() {
        if (quantity <= 0) return "out_of_stock";
        if (quantity <= minQuantity) return "low_stock";
        if (quantity >= maxQuantity) return "overstock";
        return "normal";
    }

    public String getStockStatusLabel() {
        switch (getStockStatus()) {
            case "out_of_stock": return "Out of Stock";
            case "low_stock": return "Low Stock";
            case "overstock": return "Overstock";
            default: return "Normal";
        }
    }

    public boolean isLowStock() { return quantity <= minQuantity; }
    public boolean isOverstock() { return quantity >= maxQuantity; }
    public boolean isOutOfStock() { return quantity <= 0; }

    public long getDaysUntilExpiry() {
        if (expiryDate == null) return Long.MAX_VALUE;
        long diff = expiryDate.getTime() - System.currentTimeMillis();
        return diff / (1000 * 60 * 60 * 24);
    }

    public boolean isExpiringSoon(int days) {
        if (expiryDate == null) return false;
        return getDaysUntilExpiry() <= days && getDaysUntilExpiry() >= 0;
    }

    public boolean isExpired() {
        if (expiryDate == null) return false;
        return expiryDate.toLocalDate().isBefore(java.time.LocalDate.now());
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Inventory inventory = (Inventory) o;
        return inventoryId == inventory.inventoryId;
    }

    @Override
    public int hashCode() { return Objects.hash(inventoryId); }
}
