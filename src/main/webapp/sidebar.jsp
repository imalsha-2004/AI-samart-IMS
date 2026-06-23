<%@ page import="com.smartims.model.User" %>
<%
  User sidebarUser = (User) session.getAttribute("user");
  if (sidebarUser == null) { response.sendRedirect("login"); return; }
  String cp = request.getContextPath();
  String uri = request.getRequestURI();
%>
<div class="sidebar-overlay" id="sidebarOverlay"></div>
<aside class="sidebar" id="sidebar">
  <div class="sidebar-brand">
    <div class="brand-icon"><i class="fas fa-cubes"></i></div>
    <div>
      <h5>Smart IMS</h5>
      <small>AI Inventory System</small>
    </div>
  </div>

  <nav class="sidebar-nav">
    <div class="nav-label">Main</div>
    <a href="<%=cp%>/dashboard" class="<%= uri.contains("dashboard") ? "active" : "" %>">
      <i class="fas fa-th-large"></i><span>Dashboard</span>
    </a>
    <a href="<%=cp%>/products" class="<%= uri.contains("products") || uri.contains("product-form") ? "active" : "" %>">
      <i class="fas fa-box"></i><span>Products</span>
    </a>
    <a href="<%=cp%>/categories" class="<%= uri.contains("categories") ? "active" : "" %>">
      <i class="fas fa-tags"></i><span>Categories</span>
    </a>
    <a href="<%=cp%>/inventory" class="<%= uri.contains("inventory") ? "active" : "" %>">
      <i class="fas fa-warehouse"></i><span>Inventory</span>
      <span class="badge" id="alertBadge" style="display:none">0</span>
    </a>

    <div class="nav-label">Sales & Reports</div>
    <a href="<%=cp%>/sales" class="<%= uri.contains("sales") || uri.contains("sale-") ? "active" : "" %>">
      <i class="fas fa-shopping-cart"></i><span>Sales</span>
    </a>
    <a href="<%=cp%>/reports" class="<%= uri.contains("reports") ? "active" : "" %>">
      <i class="fas fa-chart-bar"></i><span>Reports</span>
    </a>
    <a href="<%=cp%>/analytics.jsp" class="<%= uri.contains("analytics") ? "active" : "" %>">
      <i class="fas fa-chart-line"></i><span>Analytics</span>
    </a>

    <div class="nav-label">AI & Insights</div>
    <a href="<%=cp%>/ai" class="<%= uri.contains("ai") || uri.contains("predictions") ? "active" : "" %>">
      <i class="fas fa-robot"></i><span>AI Dashboard</span>
    </a>
    <a href="<%=cp%>/alerts" class="<%= uri.contains("alerts") ? "active" : "" %>">
      <i class="fas fa-bell"></i><span>Alerts</span>
      <span class="badge" id="notifBadge" style="display:none">0</span>
    </a>

    <div class="nav-label">System</div>
    <a href="<%=cp%>/users" class="<%= uri.contains("users") ? "active" : "" %>">
      <i class="fas fa-users"></i><span>Users</span>
    </a>
    <a href="<%=cp%>/settings" class="<%= uri.contains("settings") ? "active" : "" %>">
      <i class="fas fa-cog"></i><span>Settings</span>
    </a>
  </nav>

  <script>const CTX = '<%= cp %>';</script>
  <div class="sidebar-footer">
    <div class="avatar"><%= sidebarUser.getFullName() != null ? sidebarUser.getFullName().charAt(0) : 'U' %></div>
    <div style="flex:1;min-width:0">
      <div style="font-size:13px;font-weight:600;color:var(--text)"><%= sidebarUser.getFullName() %></div>
      <div style="font-size:11px;color:var(--text-muted)"><%= sidebarUser.getRole() %></div>
    </div>
    <a href="<%=cp%>/logout" style="color:var(--text-muted);font-size:16px;text-decoration:none" title="Logout">
      <i class="fas fa-sign-out-alt"></i>
    </a>
  </div>
</aside>
<div id="toastContainer"></div>
<%
  String toastMsg = (String) session.getAttribute("toast_msg");
  String toastType = (String) session.getAttribute("toast_type");
  if (toastMsg != null) {
    session.removeAttribute("toast_msg");
    session.removeAttribute("toast_type");
  }
%>
<% if (toastMsg != null) { %>
<script>
(function(){
  var msg = '<%= toastMsg.replace("\\", "\\\\").replace("'", "\\'") %>';
  var type = '<%= toastType != null ? toastType : "info" %>';
  var icons = {success:'fa-check-circle',error:'fa-times-circle',warning:'fa-exclamation-circle',info:'fa-info-circle'};
  var colors = {success:'rgba(0,184,148,0.9)',error:'rgba(255,118,117,0.9)',warning:'rgba(253,203,110,0.9)',info:'rgba(108,92,231,0.9)'};
  var container = document.getElementById('toastContainer');
  if (container) {
    var toast = document.createElement('div');
    toast.style.cssText = 'padding:12px 20px;border-radius:10px;background:'+(colors[type]||colors.info)+';color:#fff;font-size:13px;font-weight:500;backdrop-filter:blur(10px);box-shadow:0 8px 32px rgba(0,0,0,0.3);display:flex;align-items:center;gap:10px;min-width:200px;pointer-events:auto;animation:fadeIn .3s;';
    toast.innerHTML = '<i class="fas '+(icons[type]||icons.info)+'"></i><span>'+msg+'</span>';
    container.appendChild(toast);
    setTimeout(function(){
      toast.style.opacity='0';toast.style.transform='translateX(40px)';toast.style.transition='all 0.3s';
      setTimeout(function(){toast.remove()},300);
    },3000);
  }
})();
</script>
<% } %>
