package com.smartims.controller;

import com.smartims.model.User;
import com.smartims.service.UserService;
import com.smartims.util.NotificationUtil;
import com.smartims.util.PasswordUtil;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/users")
public class UserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserService userService = new UserService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"admin".equals(currentUser.getRole())) {
            res.sendRedirect("dashboard");
            return;
        }

        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            if (id == currentUser.getUserId()) {
                req.setAttribute("error", "Cannot delete your own account");
            } else {
                try {
                    userService.deleteUser(id);
                    req.setAttribute("success", "User deleted successfully");
                    NotificationUtil.notify(session, "User Deleted", "User account #" + id + " has been removed.", "warning");
                } catch (Exception e) {
                    req.setAttribute("error", "Failed to delete user: " + e.getMessage());
                }
            }
        } else if ("edit".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            User editUser = userService.getUserById(id).orElse(null);
            req.setAttribute("editUser", editUser);
        }

        List<User> users = userService.getAllUsers();
        req.setAttribute("users", users);
        req.getRequestDispatcher("users.jsp").forward(req, res);
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (!"admin".equals(currentUser.getRole())) {
            res.sendRedirect("dashboard");
            return;
        }
        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            if (id == currentUser.getUserId()) {
                req.setAttribute("error", "Cannot delete your own account");
                req.getRequestDispatcher("users.jsp").forward(req, res);
                return;
            }
            userService.deleteUser(id);
            NotificationUtil.notify(session, "User Deleted", "User account deleted successfully.", "warning");
            res.sendRedirect("users");
            return;
        }

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String role = req.getParameter("role");
        String status = req.getParameter("status");

        User user = new User();
        user.setUsername(username);
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPhone(phone);
        user.setRole(role);

        if ("update".equals(action)) {
            int userId = Integer.parseInt(req.getParameter("userId"));
            user.setUserId(userId);
            user.setStatus(status != null ? status : "active");
            User existing = userService.getUserById(userId).orElse(null);
            if (existing == null) {
                req.setAttribute("error", "User not found.");
                req.getRequestDispatcher("users.jsp").forward(req, res);
                return;
            }
            try {
                if (password != null && !password.isEmpty()) {
                    user.setPassword(PasswordUtil.hashPassword(password));
                } else {
                    user.setPassword(existing.getPassword());
                }
                userService.updateUser(user);
                if (password != null && !password.isEmpty()) {
                    userService.setPassword(userId, password);
                }
            } catch (Exception e) {
                req.setAttribute("error", "Update failed: " + e.getMessage());
                List<User> users = userService.getAllUsers();
                req.setAttribute("users", users);
                req.getRequestDispatcher("users.jsp").forward(req, res);
                return;
            }
            NotificationUtil.notify(session, "User Updated", "User \"" + fullName + "\" has been updated.", "info");
        } else {
            user.setPassword(password);
            try {
                userService.saveUser(user);
                NotificationUtil.notify(session, "User Created", "New user \"" + fullName + "\" has been added.", "success");
            } catch (Exception e) {
                req.setAttribute("error", "Failed to add user: " + e.getMessage());
                List<User> users = userService.getAllUsers();
                req.setAttribute("users", users);
                req.getRequestDispatcher("users.jsp").forward(req, res);
                return;
            }
        }
        res.sendRedirect("users");
    }
}
