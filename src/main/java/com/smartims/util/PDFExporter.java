package com.smartims.util;

import com.smartims.model.*;
import java.io.*;
import java.util.List;

public class PDFExporter {
    public static String exportSalesReport(List<Sales> sales, String filePath) {
        StringBuilder html = new StringBuilder();
        html.append("""
            <html><head><style>
                body { font-family: Arial; padding: 20px; }
                h1 { color: #333; }
                table { width: 100%%; border-collapse: collapse; margin-top: 20px; }
                th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                th { background-color: #667eea; color: white; }
                .total { font-weight: bold; font-size: 18px; margin-top: 20px; }
            </style></head><body>
            <h1>Smart IMS - Sales Report</h1>
            <p>Generated: """ + new java.util.Date() + "</p>"
        );
        html.append("<table><tr><th>Invoice</th><th>Customer</th><th>Date</th><th>Total</th><th>Payment</th></tr>");
        double grandTotal = 0;
        for (Sales s : sales) {
            html.append("<tr>")
                .append("<td>").append(s.getInvoiceNumber()).append("</td>")
                .append("<td>").append(s.getCustomerName()).append("</td>")
                .append("<td>").append(s.getSaleDate()).append("</td>")
                .append("<td>$").append(String.format("%.2f", s.getGrandTotal())).append("</td>")
                .append("<td>").append(s.getPaymentMethod()).append("</td>")
                .append("</tr>");
            grandTotal += s.getGrandTotal();
        }
        html.append("</table>");
        html.append("<p class='total'>Total Revenue: $").append(String.format("%.2f", grandTotal)).append("</p>");
        html.append("</body></html>");

        try {
            java.io.File parent = new java.io.File(filePath).getParentFile();
            if (parent != null && !parent.exists()) parent.mkdirs();
            try (PrintWriter out = new PrintWriter(new FileWriter(filePath))) {
                out.println(html);
                return filePath;
            }
        } catch (IOException e) {
            e.printStackTrace();
            return null;
        }
    }

    public static String exportInventoryReport(List<Inventory> items, String filePath) {
        StringBuilder html = new StringBuilder();
        html.append("""
            <html><head><style>
                body { font-family: Arial; padding: 20px; }
                h1 { color: #333; }
                table { width: 100%%; border-collapse: collapse; margin-top: 20px; }
                th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
                th { background-color: #667eea; color: white; }
            </style></head><body>
            <h1>Smart IMS - Inventory Report</h1>
            <p>Generated: """ + new java.util.Date() + "</p>"
        );
        html.append("<table><tr><th>Product</th><th>Quantity</th><th>Min</th><th>Max</th><th>Expiry</th><th>Location</th></tr>");
        for (Inventory i : items) {
            html.append("<tr>")
                .append("<td>").append(i.getProductName()).append("</td>")
                .append("<td>").append(i.getQuantity()).append("</td>")
                .append("<td>").append(i.getMinQuantity()).append("</td>")
                .append("<td>").append(i.getMaxQuantity()).append("</td>")
                .append("<td>").append(i.getExpiryDate() != null ? i.getExpiryDate().toString() : "N/A").append("</td>")
                .append("<td>").append(i.getLocation() != null ? i.getLocation() : "N/A").append("</td>")
                .append("</tr>");
        }
        html.append("</table></body></html>");

        try {
            java.io.File parent = new java.io.File(filePath).getParentFile();
            if (parent != null && !parent.exists()) parent.mkdirs();
            try (PrintWriter out = new PrintWriter(new FileWriter(filePath))) {
                out.println(html);
                return filePath;
            }
        } catch (IOException e) {
            e.printStackTrace();
            return null;
        }
    }
}
