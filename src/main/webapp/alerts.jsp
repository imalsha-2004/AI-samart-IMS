<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Alert> alerts = (List<Alert>) request.getAttribute("alerts"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Alerts - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title"><i class="fas fa-bell me-2 text-warning"></i>Alerts</h1><p class="text-white-50">System alerts and notifications</p></div>
            <form action="alerts" method="POST"><input type="hidden" name="action" value="markAllRead"><button class="btn btn-glass" type="submit"><i class="fas fa-check-double me-2"></i>Mark All Read</button></form>
        </div>

        <div class="glass-card p-4">
            <% if (alerts != null && !alerts.isEmpty()) { %>
                <% for (Alert a : alerts) { %>
                <div class="alert-item p-3 mb-2 rounded-3 d-flex justify-content-between align-items-center" style="background:rgba(255,255,255,0.03);border-left:4px solid <%= a.getSeverity().equals("critical") ? "#ef4444" : a.getSeverity().equals("warning") ? "#f59e0b" : "#667eea" %>;">
                    <div class="d-flex gap-3 align-items-center">
                        <div style="font-size:24px;color:<%= a.getSeverity().equals("critical") ? "#ef4444" : a.getSeverity().equals("warning") ? "#f59e0b" : "#667eea" %>;">
                            <i class="fas fa-<%= a.getType().equals("low_stock") ? "exclamation-circle" : a.getType().equals("overstock") ? "arrow-up" : a.getType().equals("expiring") ? "clock" : "info-circle" %>"></i>
                        </div>
                        <div>
                            <div class="text-white"><%= a.getMessage() %></div>
                            <small class="text-white-50"><%= a.getType().replace("_", " ").toUpperCase() %> | <%= a.getCreatedAt() %></small>
                        </div>
                    </div>
                    <div class="d-flex gap-2">
                        <span class="badge bg-<%= a.getSeverity().equals("critical") ? "danger" : a.getSeverity().equals("warning") ? "warning" : "info" %>"><%= a.getSeverity() %></span>
                        <% if (!a.isIsRead()) { %>
                        <form action="alerts" method="POST"><input type="hidden" name="action" value="markRead"><input type="hidden" name="id" value="<%= a.getAlertId() %>"><button class="btn btn-sm btn-glass"><i class="fas fa-check"></i></button></form>
                        <% } %>
                    </div>
                </div>
                <% } %>
            <% } else { %>
            <div class="text-center py-5"><i class="fas fa-check-circle text-success" style="font-size:48px;"></i><p class="text-white-50 mt-3">No alerts at this time</p></div>
            <% } %>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
