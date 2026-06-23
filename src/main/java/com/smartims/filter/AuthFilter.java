package com.smartims.filter;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

@WebFilter(urlPatterns = {"/*"})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        String path = req.getRequestURI().substring(req.getContextPath().length());

        boolean isPublic = path.equals("/login") || path.equals("/login.jsp")
            || path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/fonts/")
            || path.startsWith("/images/") || path.equals("/") || path.equals("/index.jsp")
            || path.equals("/error.jsp") || path.endsWith(".ico") || path.endsWith(".png")
            || path.endsWith(".jpg") || path.endsWith(".svg") || path.endsWith(".gif");

        if (isPublic) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        boolean loggedIn = (session != null && session.getAttribute("user") != null);

        if (loggedIn) {
            chain.doFilter(request, response);
        } else {
            res.sendRedirect(req.getContextPath() + "/login");
        }
    }

    @Override
    public void destroy() {}
}
