package com.smartims.controller;

import com.smartims.model.User;
import com.smartims.service.UserService;
import com.smartims.util.NotificationUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserService userService = new UserService();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            res.sendRedirect(req.getContextPath() + "/dashboard");
        } else {
            req.getRequestDispatcher("login.jsp").forward(req, res);
        }
    }

    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            req.setAttribute("error", "Please enter username and password");
            req.getRequestDispatcher("login.jsp").forward(req, res);
            return;
        }

        java.util.Optional<User> optUser = userService.authenticate(username, password);

        if (optUser.isPresent()) {
            User user = optUser.get();
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            session.setMaxInactiveInterval(1800);
            NotificationUtil.notify(session, "Login", "Welcome back, " + user.getFullName() + "!", "success");
            res.sendRedirect(req.getContextPath() + "/dashboard");
        } else {
            req.setAttribute("error", "Invalid username or password");
            req.getRequestDispatcher("login.jsp").forward(req, res);
        }
    }
}
