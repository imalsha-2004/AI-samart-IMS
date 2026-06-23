package com.smartims.model;

import java.util.Objects;

public class SalesItem {
    private int itemId;
    private int saleId;
    private int productId;
    private String productName;
    private String productBarcode;
    private int quantity;
    private double unitPrice;
    private double totalPrice;

    public SalesItem() {}

    public int getItemId() { return itemId; }
    public void setItemId(int itemId) { this.itemId = itemId; }
    public int getSaleId() { return saleId; }
    public void setSaleId(int saleId) { this.saleId = saleId; }
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getProductBarcode() { return productBarcode; }
    public void setProductBarcode(String productBarcode) { this.productBarcode = productBarcode; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public double getUnitPrice() { return unitPrice; }
    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }
    public double getTotalPrice() { return totalPrice; }
    public void setTotalPrice(double totalPrice) { this.totalPrice = totalPrice; }

    public String getFormattedUnitPrice() { return String.format("$%.2f", unitPrice); }
    public String getFormattedTotalPrice() { return String.format("$%.2f", totalPrice); }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        SalesItem that = (SalesItem) o;
        return itemId == that.itemId;
    }

    @Override
    public int hashCode() { return Objects.hash(itemId); }
}
