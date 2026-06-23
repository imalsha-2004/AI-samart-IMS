package com.smartims.controller;

import com.smartims.model.Notification;
import com.smartims.model.User;
import com.smartims.service.NotificationService;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/notifications")
public class NotificationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private NotificationService notificationService = new NotificationService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        User user = (User) session.getAttribute("user");
        String action = req.getParameter("action");

        if ("count".equals(action)) {
            res.setContentType("application/json");
            res.getWriter().write("{\"count\":" + notificationService.getUnreadNotificationCount(user.getUserId()) + "}");
            return;
        }

        List<Notification> notifications = notificationService.getNotificationsByUser(user.getUserId());
        req.setAttribute("notifications", notifications);
        req.getRequestDispatcher("notifications.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        User user = (User) session.getAttribute("user");
        String action = req.getParameter("action");

        if ("markRead".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            notificationService.markNotificationAsRead(id);
        } else if ("markAllRead".equals(action)) {
            notificationService.markAllNotificationsAsRead(user.getUserId());
        }
        res.sendRedirect("notifications");
    }
}
