<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Notification> notifications = (List<Notification>) request.getAttribute("notifications"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Notifications - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title"><i class="fas fa-envelope me-2 text-info"></i>Notifications</h1><p class="text-white-50">System notifications and updates</p></div>
            <form action="notifications" method="POST"><input type="hidden" name="action" value="markAllRead"><button class="btn btn-glass" type="submit"><i class="fas fa-check-double me-2"></i>Mark All Read</button></form>
        </div>

        <div class="glass-card p-4">
            <% if (notifications != null && !notifications.isEmpty()) { %>
                <% for (Notification n : notifications) { %>
                <div class="d-flex gap-3 p-3 mb-2 rounded-3 align-items-center" style="background:rgba(255,255,255,0.03);<%= !n.isIsRead() ? "border-left:4px solid #667eea;" : "" %>">
                    <div style="width:40px;height:40px;border-radius:10px;display:flex;align-items:center;justify-content:center;background:<%= n.getType().equals("success") ? "rgba(16,185,129,0.2)" : n.getType().equals("warning") ? "rgba(245,158,11,0.2)" : n.getType().equals("error") ? "rgba(239,68,68,0.2)" : "rgba(102,126,234,0.2)" %>">
                        <i class="fas fa-<%= n.getType().equals("success") ? "check-circle text-success" : n.getType().equals("warning") ? "exclamation-circle text-warning" : n.getType().equals("error") ? "times-circle text-danger" : "info-circle text-info" %>"></i>
                    </div>
                    <div class="flex-grow-1">
                        <div class="text-white fw-semibold"><%= n.getTitle() %></div>
                        <div class="text-white-50 small"><%= n.getMessage() %></div>
                        <small class="text-white-50"><%= n.getCreatedAt() %></small>
                    </div>
                    <% if (!n.isIsRead()) { %>
                    <form action="notifications" method="POST"><input type="hidden" name="action" value="markRead"><input type="hidden" name="id" value="<%= n.getNotificationId() %>"><button class="btn btn-sm btn-glass"><i class="fas fa-check"></i></button></form>
                    <% } %>
                </div>
                <% } %>
            <% } else { %>
            <div class="text-center py-5"><i class="fas fa-bell-slash text-white-50" style="font-size:48px;"></i><p class="text-white-50 mt-3">No notifications</p></div>
            <% } %>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
