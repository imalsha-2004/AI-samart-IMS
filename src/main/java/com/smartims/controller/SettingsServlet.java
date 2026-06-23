package com.smartims.controller;

import com.smartims.model.User;
import com.smartims.service.UserService;
import com.smartims.util.NotificationUtil;
import com.smartims.util.PasswordUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserService userService = new UserService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        req.getRequestDispatcher("settings.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        User user = (User) session.getAttribute("user");

        String action = req.getParameter("action");
        if ("profile".equals(action)) {
            String fullName = req.getParameter("fullName");
            String email = req.getParameter("email");
            String phone = req.getParameter("phone");
            if (fullName == null || fullName.trim().isEmpty()) {
                req.setAttribute("error", "Full name is required");
                req.getRequestDispatcher("settings.jsp").forward(req, res);
                return;
            }
            if (email == null || !email.matches("^[\\w.%+-]+@[\\w.-]+\\.[a-zA-Z]{2,}$")) {
                req.setAttribute("error", "Valid email is required");
                req.getRequestDispatcher("settings.jsp").forward(req, res);
                return;
            }
            user.setFullName(fullName.trim());
            user.setEmail(email.trim());
            user.setPhone(phone != null ? phone.trim() : "");
            userService.updateUser(user);
            session.setAttribute("user", user);
            NotificationUtil.notify(session, "Profile Updated", "Your profile has been updated successfully.", "info");
            req.setAttribute("success", "Profile updated successfully");
        } else if ("password".equals(action)) {
            String currentPwd = req.getParameter("currentPassword");
            String newPwd = req.getParameter("newPassword");
            String confirmPwd = req.getParameter("confirmPassword");
            if (newPwd == null || !newPwd.equals(confirmPwd)) {
                req.setAttribute("error", "Passwords do not match");
                req.getRequestDispatcher("settings.jsp").forward(req, res);
                return;
            }
            if (!PasswordUtil.isStrongPassword(newPwd)) {
                req.setAttribute("error", "New password must be at least 8 characters with uppercase, lowercase, digit, and special character");
                req.getRequestDispatcher("settings.jsp").forward(req, res);
                return;
            }
            if (!PasswordUtil.verifyPassword(currentPwd, user.getPassword())) {
                req.setAttribute("error", "Current password is incorrect");
                req.getRequestDispatcher("settings.jsp").forward(req, res);
                return;
            }
            try {
                userService.changePassword(user.getUserId(), currentPwd, newPwd);
                NotificationUtil.notify(session, "Password Changed", "Your password has been changed successfully.", "info");
                req.setAttribute("success", "Password changed successfully");
            } catch (Exception e) {
                req.setAttribute("error", "Password change failed: " + e.getMessage());
            }
        }

        req.getRequestDispatcher("settings.jsp").forward(req, res);
    }
}
