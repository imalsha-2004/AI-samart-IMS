package com.smartims.controller;

import com.smartims.dao.*;
import com.smartims.model.*;
import com.smartims.service.ReportService;
import java.io.IOException;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ReportService reportService = new ReportService();
    private AlertDAO alertDAO = new AlertDAO();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        Map<String, Object> stats = reportService.getDashboardStats();
        List<Sales> dailySales = reportService.getDailySales(30);
        List<Alert> alerts = alertDAO.findUnread();
        List<Inventory> lowStock = new InventoryDAO().findLowStock();

        req.setAttribute("stats", stats);
        req.setAttribute("dailySales", dailySales);
        req.setAttribute("alerts", alerts);
        req.setAttribute("lowStock", lowStock);
        req.getRequestDispatcher("dashboard.jsp").forward(req, res);
    }
}
