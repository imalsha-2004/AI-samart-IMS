<%@ page import="com.smartims.model.User" %>
<%
    User indexUser = (User) session.getAttribute("user");
    if (indexUser != null) {
        response.sendRedirect("dashboard");
    } else {
        response.sendRedirect("login");
    }
%>
