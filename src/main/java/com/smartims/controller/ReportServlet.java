package com.smartims.controller;

import com.smartims.dao.*;
import com.smartims.model.*;
import com.smartims.service.ReportService;
import com.smartims.util.PDFExporter;
import java.io.IOException;
import java.sql.Date;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/reports")
public class ReportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ReportService reportService = new ReportService();
    private SalesDAO salesDAO = new SalesDAO();
    private InventoryDAO inventoryDAO = new InventoryDAO();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("daily".equals(action)) {
            List<Sales> sales = salesDAO.findByDateRange(Date.valueOf(java.time.LocalDate.now()), Date.valueOf(java.time.LocalDate.now()));
            req.setAttribute("sales", sales);
            req.setAttribute("reportType", "Daily Sales Report");
        } else if ("weekly".equals(action)) {
            Date from = Date.valueOf(java.time.LocalDate.now().minusDays(7));
            Date to = Date.valueOf(java.time.LocalDate.now());
            List<Sales> sales = salesDAO.findByDateRange(from, to);
            req.setAttribute("sales", sales);
            req.setAttribute("reportType", "Weekly Sales Report");
        } else if ("monthly".equals(action)) {
            Date from = Date.valueOf(java.time.LocalDate.now().minusDays(30));
            Date to = Date.valueOf(java.time.LocalDate.now());
            List<Sales> sales = salesDAO.findByDateRange(from, to);
            req.setAttribute("sales", sales);
            req.setAttribute("reportType", "Monthly Sales Report");
        } else if ("export-sales".equals(action)) {
            List<Sales> sales = salesDAO.findAll();
            String filePath = getServletContext().getRealPath("") + "reports/sales_export.html";
            String result = PDFExporter.exportSalesReport(sales, filePath);
            if (result != null) {
                res.sendRedirect(req.getContextPath() + "/reports/sales_export.html");
            } else {
                req.setAttribute("error", "Failed to export sales report.");
                req.getRequestDispatcher("reports.jsp").forward(req, res);
            }
            return;
        } else if ("export-inventory".equals(action)) {
            List<Inventory> inv = inventoryDAO.findAll();
            String filePath = getServletContext().getRealPath("") + "reports/inventory_export.html";
            String result = PDFExporter.exportInventoryReport(inv, filePath);
            if (result != null) {
                res.sendRedirect(req.getContextPath() + "/reports/inventory_export.html");
            } else {
                req.setAttribute("error", "Failed to export inventory report.");
                req.getRequestDispatcher("reports.jsp").forward(req, res);
            }
            return;
        } else {
            Map<String, Object> stats = reportService.getDashboardStats();
            req.setAttribute("stats", stats);
            req.setAttribute("reportType", "Overview");
        }

        req.getRequestDispatcher("reports.jsp").forward(req, res);
    }
}
