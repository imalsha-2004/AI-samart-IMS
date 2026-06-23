package com.smartims.model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

public class Sales {
    private int saleId;
    private int userId;
    private String userName;
    private String invoiceNumber;
    private String customerName;
    private String customerEmail;
    private String customerPhone;
    private double totalAmount;
    private double discount;
    private double tax;
    private double grandTotal;
    private String paymentMethod;
    private Timestamp saleDate;

    private List<SalesItem> items;

    public Sales() {
        this.items = new ArrayList<>();
    }

    public int getSaleId() { return saleId; }
    public void setSaleId(int saleId) { this.saleId = saleId; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }
    public String getInvoiceNumber() { return invoiceNumber; }
    public void setInvoiceNumber(String invoiceNumber) { this.invoiceNumber = invoiceNumber; }
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }
    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public double getDiscount() { return discount; }
    public void setDiscount(double discount) { this.discount = discount; }
    public double getTax() { return tax; }
    public void setTax(double tax) { this.tax = tax; }
    public double getGrandTotal() { return grandTotal; }
    public void setGrandTotal(double grandTotal) { this.grandTotal = grandTotal; }
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
    public Timestamp getSaleDate() { return saleDate; }
    public void setSaleDate(Timestamp saleDate) { this.saleDate = saleDate; }

    public List<SalesItem> getItems() { return items; }
    public void setItems(List<SalesItem> items) { this.items = items; }

    public void addItem(SalesItem item) {
        if (this.items == null) this.items = new ArrayList<>();
        this.items.add(item);
    }

    public int getItemCount() {
        return items != null ? items.size() : 0;
    }

    public String getFormattedDate() {
        if (saleDate == null) return "";
        return new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(saleDate);
    }

    public String getFormattedGrandTotal() {
        return String.format("$%.2f", grandTotal);
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Sales sales = (Sales) o;
        return saleId == sales.saleId;
    }

    @Override
    public int hashCode() { return Objects.hash(saleId); }
}
