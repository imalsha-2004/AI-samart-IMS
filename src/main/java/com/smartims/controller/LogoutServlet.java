package com.smartims.controller;

import com.smartims.util.NotificationUtil;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            NotificationUtil.notify(session, "Logout", "You have been logged out successfully.", "info");
            session.invalidate();
        }
        res.sendRedirect("login");
    }
}
