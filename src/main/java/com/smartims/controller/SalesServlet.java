package com.smartims.controller;

import com.smartims.model.*;
import com.smartims.service.ProductService;
import com.smartims.service.SalesService;
import com.smartims.util.LoggerUtil;
import com.smartims.util.NotificationUtil;
import com.smartims.util.PDFExporter;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/sales")
public class SalesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private SalesService salesService = new SalesService();
    private ProductService productService = new ProductService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("new".equals(action)) {
            List<Product> products = productService.getAllProducts();
            req.setAttribute("products", products);
            req.getRequestDispatcher("sale-form.jsp").forward(req, res);
        } else if ("view".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            Sales sale = salesService.getSaleById(id).orElse(null);
            req.setAttribute("sale", sale);
            req.getRequestDispatcher("sale-view.jsp").forward(req, res);
        } else if ("export".equals(action)) {
            List<Sales> sales = salesService.getAllSales();
            String ts = String.valueOf(System.currentTimeMillis());
            String filePath = getServletContext().getRealPath("") + "reports/sales_report_" + ts + ".html";
            String result = PDFExporter.exportSalesReport(sales, filePath);
            if (result == null) {
                req.setAttribute("error", "Failed to generate sales export");
                req.getRequestDispatcher("sales.jsp").forward(req, res);
                return;
            }
            res.setContentType("text/html");
            res.sendRedirect("reports/sales_report_" + ts + ".html");
        } else {
            List<Sales> sales = salesService.getAllSales();
            req.setAttribute("sales", sales);
            req.getRequestDispatcher("sales.jsp").forward(req, res);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        String action = req.getParameter("action");
        if ("create".equals(action)) {
            try {
                User user = (User) session.getAttribute("user");

                Sales sale = new Sales();
                sale.setUserId(user.getUserId());
                sale.setInvoiceNumber("INV-" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()));
                sale.setCustomerName(req.getParameter("customerName"));
                sale.setCustomerEmail(req.getParameter("customerEmail"));
                sale.setCustomerPhone(req.getParameter("customerPhone"));
                sale.setPaymentMethod(req.getParameter("paymentMethod"));

                String[] productIds = req.getParameterValues("productId[]");
                String[] quantities = req.getParameterValues("quantity[]");
                String[] prices = req.getParameterValues("price[]");

                if (productIds == null || productIds.length == 0) {
                    req.setAttribute("products", productService.getAllProducts());
                    req.setAttribute("error", "Please add at least one item to the sale.");
                    req.getRequestDispatcher("sale-form.jsp").forward(req, res);
                    return;
                }

                List<SalesItem> items = new ArrayList<>();
                double total = 0;

                for (int i = 0; i < productIds.length; i++) {
                    int pid = Integer.parseInt(productIds[i]);
                    int qty = Integer.parseInt(quantities[i]);
                    double price = Double.parseDouble(prices[i]);

                    SalesItem item = new SalesItem();
                    item.setProductId(pid);
                    item.setQuantity(qty);
                    item.setUnitPrice(price);
                    item.setTotalPrice(price * qty);
                    items.add(item);
                    total += price * qty;
                }

                double discount = Double.parseDouble(req.getParameter("discount") != null ? req.getParameter("discount") : "0");
                double tax = Double.parseDouble(req.getParameter("tax") != null ? req.getParameter("tax") : "0");
                double grandTotal = total - discount + tax;

                sale.setTotalAmount(total);
                sale.setDiscount(discount);
                sale.setTax(tax);
                sale.setGrandTotal(grandTotal);
                sale.setItems(items);

                int saleId = salesService.createSale(sale);
                if (saleId > 0) {
                    NotificationUtil.notifySaleCreated(session, sale.getInvoiceNumber(), grandTotal);
                    res.sendRedirect("sales?action=view&id=" + saleId);
                } else {
                    req.setAttribute("products", productService.getAllProducts());
                    req.setAttribute("error", "Failed to create sale due to a database error.");
                    req.getRequestDispatcher("sale-form.jsp").forward(req, res);
                }
            } catch (Exception e) {
                LoggerUtil.error("Error creating sale", e);
                req.setAttribute("products", productService.getAllProducts());
                req.setAttribute("error", "Error creating sale: " + e.getMessage());
                req.getRequestDispatcher("sale-form.jsp").forward(req, res);
            }
        }
    }
}
