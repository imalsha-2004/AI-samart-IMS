package com.smartims.controller;

import com.smartims.model.Inventory;
import com.smartims.model.Product;
import com.smartims.service.InventoryService;
import com.smartims.service.ProductService;
import com.smartims.util.NotificationUtil;
import java.io.IOException;
import java.sql.Date;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/inventory")
public class InventoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private InventoryService inventoryService = new InventoryService();
    private ProductService productService = new ProductService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("low".equals(action)) {
            List<Inventory> lowStock = inventoryService.getLowStockItems();
            req.setAttribute("inventory", lowStock);
        } else if ("expiring".equals(action)) {
            List<Inventory> expiring = inventoryService.getExpiringItems(30);
            req.setAttribute("inventory", expiring);
        } else if ("overstock".equals(action)) {
            List<Inventory> overstock = inventoryService.getOverstockItems();
            req.setAttribute("inventory", overstock);
        } else {
            List<Inventory> allInv = inventoryService.getAllInventory();
            req.setAttribute("inventory", allInv);
        }

        List<Product> products = productService.getAllProducts();
        req.setAttribute("products", products);
        req.getRequestDispatcher("inventory.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        String action = req.getParameter("action");

        if ("add".equals(action)) {
            int productId = Integer.parseInt(req.getParameter("productId"));
            int quantity = Integer.parseInt(req.getParameter("quantity"));
            String batchNo = req.getParameter("batchNumber");
            String prodName = productService.getProductById(productId).map(p -> p.getName()).orElse("Unknown");
            inventoryService.addStock(productId, quantity, batchNo);
            NotificationUtil.notifyStockAdded(session, prodName, quantity);
        } else if ("update".equals(action)) {
            int inventoryId = Integer.parseInt(req.getParameter("inventoryId"));
            int productId = Integer.parseInt(req.getParameter("productId"));
            int quantity = Integer.parseInt(req.getParameter("quantity"));
            int minQty = Integer.parseInt(req.getParameter("minQuantity"));
            int maxQty = Integer.parseInt(req.getParameter("maxQuantity"));
            String batchNo = req.getParameter("batchNumber");
            String location = req.getParameter("location");
            String expiryStr = req.getParameter("expiryDate");

            Inventory existing = inventoryService.getByProductId(productId).orElse(null);

            Inventory inv = new Inventory();
            inv.setInventoryId(inventoryId);
            inv.setProductId(productId);
            inv.setQuantity(quantity);
            inv.setMinQuantity(minQty);
            inv.setMaxQuantity(maxQty);
            inv.setReorderQty(existing != null ? existing.getReorderQty() : 0);
            inv.setBatchNumber(batchNo);
            inv.setLocation(location);
            if (expiryStr != null && !expiryStr.isEmpty()) {
                inv.setExpiryDate(Date.valueOf(expiryStr));
            }
            inventoryService.updateStock(inv);
            String prodName = productService.getProductById(productId).map(p -> p.getName()).orElse("Unknown");
            NotificationUtil.notifyStockUpdated(session, prodName, quantity);
        } else if ("delete".equals(action)) {
            int inventoryId = Integer.parseInt(req.getParameter("id"));
            inventoryService.deleteInventory(inventoryId);
            NotificationUtil.notify(session, "Inventory Deleted", "Inventory record #" + inventoryId + " has been deleted.", "warning");
        }

        res.sendRedirect("inventory");
    }
}
