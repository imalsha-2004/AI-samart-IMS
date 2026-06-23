package com.smartims.controller;

import com.smartims.model.Category;
import com.smartims.service.CategoryService;
import com.smartims.util.NotificationUtil;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/categories")
public class CategoryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private CategoryService categoryService = new CategoryService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        List<Category> categories = categoryService.getAllCategories();
        req.setAttribute("categories", categories);
        req.getRequestDispatcher("categories.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            String catName = categoryService.getCategoryById(id).map(c -> c.getName()).orElse("Unknown");
            try {
                categoryService.deleteCategory(id);
                NotificationUtil.notifyCategoryDeleted(session, catName);
            } catch (Exception e) {
                req.setAttribute("error", "Cannot delete category: products may reference it");
                req.getRequestDispatcher("categories.jsp").forward(req, res);
                return;
            }
        } else {
            String name = req.getParameter("name");
            String description = req.getParameter("description");
            if (name == null || name.trim().isEmpty()) {
                req.setAttribute("error", "Category name is required");
                req.getRequestDispatcher("categories.jsp").forward(req, res);
                return;
            }
            Category cat = new Category();
            cat.setName(name.trim());
            cat.setDescription(description != null ? description.trim() : "");
            categoryService.saveCategory(cat);
            NotificationUtil.notifyCategoryCreated(session, name.trim());
        }
        res.sendRedirect("categories");
    }
}
