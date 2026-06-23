package com.smartims.controller;

import com.smartims.model.*;
import com.smartims.service.ProductService;
import com.smartims.util.NotificationUtil;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/products")
@MultipartConfig(maxFileSize = 16177215)
public class ProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ProductService productService = new ProductService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("edit".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            Product product = productService.getProductById(id).orElse(null);
            List<Category> categories = productService.getAllCategories();
            req.setAttribute("product", product);
            req.setAttribute("categories", categories);
            req.getRequestDispatcher("product-form.jsp").forward(req, res);
        } else if ("search".equals(action)) {
            String keyword = req.getParameter("q");
            List<Product> products = productService.searchProducts(keyword);
            req.setAttribute("products", products);
            req.getRequestDispatcher("products.jsp").forward(req, res);
        } else if ("barcode".equals(action)) {
            String barcode = req.getParameter("barcode");
            java.util.Optional<Product> opt = productService.getProductByBarcode(barcode);
            if (opt.isPresent()) {
                Product product = opt.get();
                res.setContentType("application/json");
                res.getWriter().write("{\"found\":true,\"id\":" + product.getProductId()
                    + ",\"name\":\"" + product.getName() + "\",\"price\":" + product.getUnitPrice() + "}");
            } else {
                res.setContentType("application/json");
                res.getWriter().write("{\"found\":false}");
            }
        } else if ("new".equals(action)) {
            List<Category> categories = productService.getAllCategories();
            req.setAttribute("categories", categories);
            req.getRequestDispatcher("product-form.jsp").forward(req, res);
        } else {
            List<Product> products = productService.getAllProducts();
            List<Category> categories = productService.getAllCategories();
            req.setAttribute("products", products);
            req.setAttribute("categories", categories);
            req.getRequestDispatcher("products.jsp").forward(req, res);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String contentType = req.getContentType();
        boolean isMultipart = contentType != null && contentType.toLowerCase().startsWith("multipart/");
        if (isMultipart) {
            req.getParts();
        }

        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            String prodName = productService.getProductById(id).map(p -> p.getName()).orElse("Unknown");
            productService.deleteProduct(id);
            NotificationUtil.notifyProductDeleted(session, prodName);
            res.sendRedirect("products");
            return;
        }

        String idStr = req.getParameter("productId");
        String name = req.getParameter("name");
        int categoryId = Integer.parseInt(req.getParameter("categoryId"));
        String description = req.getParameter("description");
        String barcode = req.getParameter("barcode");
        String sku = req.getParameter("sku");
        double unitPrice = Double.parseDouble(req.getParameter("unitPrice"));
        double costPrice = Double.parseDouble(req.getParameter("costPrice"));
        int reorderLevel = Integer.parseInt(req.getParameter("reorderLevel"));

        Product product = new Product();
        product.setCategoryId(categoryId);
        product.setName(name);
        product.setDescription(description);
        product.setBarcode(barcode);
        product.setSku(sku);
        product.setUnitPrice(unitPrice);
        product.setCostPrice(costPrice);
        product.setReorderLevel(reorderLevel);

        if (isMultipart) {
            try {
                Part filePart = req.getPart("image");
                if (filePart != null && filePart.getSize() > 0) {
                    String uploadDir = getServletContext().getRealPath("") + "images";
                    java.io.File dir = new java.io.File(uploadDir);
                    if (!dir.exists()) dir.mkdirs();
                    String fileName = "prod_" + System.currentTimeMillis() + ".jpg";
                    String uploadPath = uploadDir + java.io.File.separator + fileName;
                    filePart.write(uploadPath);
                    product.setImageUrl("images/" + fileName);
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        try {
            if (idStr != null && !idStr.isEmpty()) {
                product.setProductId(Integer.parseInt(idStr));
                product.setStatus("active");
                productService.updateProduct(product);
                NotificationUtil.notifyProductUpdated(session, product.getName());
            } else {
                productService.saveProduct(product);
                NotificationUtil.notifyProductCreated(session, product.getName());
            }
        } catch (com.smartims.exception.AppException e) {
            res.sendRedirect("products?error=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
            return;
        }
        res.sendRedirect("products");
    }
}
