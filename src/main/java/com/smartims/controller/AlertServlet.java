package com.smartims.controller;

import com.smartims.model.Alert;
import com.smartims.service.AlertService;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/alerts")
public class AlertServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private AlertService alertService = new AlertService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("count".equals(action)) {
            res.setContentType("application/json");
            res.getWriter().write("{\"count\":" + alertService.getUnreadCount() + "}");
            return;
        }

        List<Alert> alerts = alertService.getAllAlerts();
        req.setAttribute("alerts", alerts);
        req.getRequestDispatcher("alerts.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        String action = req.getParameter("action");
        if ("markRead".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            alertService.markAlertAsRead(id);
        } else if ("markAllRead".equals(action)) {
            alertService.markAllAlertsAsRead();
        }
        res.sendRedirect("alerts");
    }
}
