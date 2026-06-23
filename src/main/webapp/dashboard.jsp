<%@ page import="java.util.*, com.smartims.model.*" %>
<% User authUser = (User) session.getAttribute("user"); if (authUser == null) { response.sendRedirect("login"); return; }
   Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
   List<Sales> dailySales = (List<Sales>) request.getAttribute("dailySales");
   List<Alert> alerts = (List<Alert>) request.getAttribute("alerts");
   List<Inventory> lowStock = (List<Inventory>) request.getAttribute("lowStock"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Dashboard - Smart IMS</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
  <link href="css/style.css" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="bg-orb"></div><div class="bg-orb"></div><div class="bg-orb"></div>
<%@ include file="sidebar.jsp" %>

<div class="main-content">
  <div class="top-header">
    <div class="top-header-left">
      <button class="toggle-sidebar" id="toggleSidebar" onclick="App.toggleSidebar()"><i class="fas fa-bars"></i></button>
      <div>
        <h1>Dashboard</h1>
        <p>Welcome back, <%= authUser.getFullName() %> &mdash; here's your overview</p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <div class="dropdown">
        <button class="btn btn-glass btn-sm" data-bs-toggle="dropdown"><i class="fas fa-bell"></i></button>
        <div class="dropdown-menu dropdown-menu-end" style="width:300px">
          <div style="padding:10px 14px;font-weight:600;font-size:13px">Notifications</div>
          <div class="dropdown-divider"></div>
          <div style="padding:20px;text-align:center;color:var(--text-muted);font-size:13px">No new notifications</div>
        </div>
      </div>
      <a href="<%= request.getContextPath() %>/logout" class="btn btn-outline btn-sm"><i class="fas fa-sign-out-alt"></i>Logout</a>
    </div>
  </div>

  <%-- STAT CARDS --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-accent animate-fade stagger-1">
        <div class="stat-glow"></div><i class="fas fa-dollar-sign stat-bg-icon"></i>
        <div class="stat-row">
          <div class="stat-info">
            <div class="stat-label">Total Revenue</div>
            <div class="stat-value"><span data-count="<%= stats != null && stats.get("totalRevenue") != null ? ((Number)stats.get("totalRevenue")).intValue() : 0 %>" data-currency>0</span></div>
            <div class="stat-change up"><i class="fas fa-arrow-up"></i> 12.5% vs last month</div>
          </div>
          <div class="stat-icon-wrap"><i class="fas fa-dollar-sign"></i></div>
        </div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-success animate-fade stagger-2">
        <div class="stat-glow"></div><i class="fas fa-shopping-cart stat-bg-icon"></i>
        <div class="stat-row">
          <div class="stat-info">
            <div class="stat-label">Total Sales</div>
            <div class="stat-value"><span data-count="<%= stats != null && stats.get("totalSales") != null ? ((Number)stats.get("totalSales")).intValue() : 0 %>">0</span></div>
            <div class="stat-change up"><i class="fas fa-arrow-up"></i> 8.3% vs last month</div>
          </div>
          <div class="stat-icon-wrap"><i class="fas fa-shopping-cart"></i></div>
        </div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-warning animate-fade stagger-3">
        <div class="stat-glow"></div><i class="fas fa-boxes stat-bg-icon"></i>
        <div class="stat-row">
          <div class="stat-info">
            <div class="stat-label">Products</div>
            <div class="stat-value"><span data-count="<%= stats != null && stats.get("totalProducts") != null ? ((Number)stats.get("totalProducts")).intValue() : 0 %>">0</span></div>
            <div class="stat-change up"><i class="fas fa-arrow-up"></i> 3 added this month</div>
          </div>
          <div class="stat-icon-wrap"><i class="fas fa-boxes"></i></div>
        </div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-info animate-fade stagger-4">
        <div class="stat-glow"></div><i class="fas fa-users stat-bg-icon"></i>
        <div class="stat-row">
          <div class="stat-info">
            <div class="stat-label">Active Users</div>
            <div class="stat-value"><span data-count="<%= stats != null && stats.get("activeUsers") != null ? ((Number)stats.get("activeUsers")).intValue() : 0 %>">0</span></div>
            <div class="stat-change up"><i class="fas fa-arrow-up"></i> 2 online now</div>
          </div>
          <div class="stat-icon-wrap"><i class="fas fa-users"></i></div>
        </div>
      </div>
    </div>
  </div>

  <%-- CHARTS ROW --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-8">
      <div class="glass-card animate-fade stagger-5">
        <div class="glass-card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 style="font-size:15px;font-weight:600;margin:0">Weekly Revenue</h5>
            <div class="d-flex gap-2">
              <span style="font-size:12px;color:var(--text-muted)"><span style="display:inline-block;width:10px;height:10px;border-radius:50%;background:#6c5ce7;margin-right:4px"></span>This Week</span>
            </div>
          </div>
          <div class="chart-container" style="height:280px"><canvas id="revenueChart"></canvas></div>
        </div>
      </div>
    </div>
    <div class="col-xl-4">
      <div class="glass-card animate-fade stagger-6">
        <div class="glass-card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 style="font-size:15px;font-weight:600;margin:0">Categories</h5>
          </div>
          <div class="chart-container" style="height:260px"><canvas id="categoryChart"></canvas></div>
        </div>
      </div>
    </div>
  </div>

  <%-- ALERTS + LOW STOCK --%>
  <div class="row g-3">
    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-7">
        <div class="glass-card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 style="font-size:15px;font-weight:600;margin:0"><i class="fas fa-bell text-warning me-2"></i>Recent Alerts</h5>
            <a href="<%= request.getContextPath() %>/alerts" class="btn btn-sm btn-glass">View All</a>
          </div>
          <% if (alerts != null && !alerts.isEmpty()) { int alertCount = 0; for (Alert a : alerts) { if (alertCount++ >= 5) break; %>
            <div class="alert-item alert-<%= a.getSeverity() %>">
              <div class="alert-icon"><i class="fas fa-exclamation-triangle" style="color:<%= "critical".equals(a.getSeverity()) ? "var(--danger)" : "var(--warning)" %>"></i></div>
              <div>
                <div class="alert-text"><%= a.getMessage() %></div>
                <div class="alert-time"><%= a.getCreatedAt() != null ? new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm").format(a.getCreatedAt()) : "" %></div>
              </div>
            </div>
          <% } } else { %>
            <div class="empty-state"><i class="fas fa-check-circle" style="color:var(--success)"></i><h5>All clear! No alerts.</h5></div>
          <% } %>
        </div>
      </div>
    </div>
    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-8">
        <div class="glass-card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 style="font-size:15px;font-weight:600;margin:0"><i class="fas fa-exclamation-triangle text-danger me-2"></i>Low Stock Items</h5>
            <a href="<%= request.getContextPath() %>/inventory?action=low" class="btn btn-sm btn-glass">View All</a>
          </div>
          <% if (lowStock != null && !lowStock.isEmpty()) { int lsCount = 0; for (Inventory i : lowStock) { if (lsCount++ >= 5) break; %>
            <div class="d-flex align-items-center justify-content-between py-2" style="border-bottom:1px solid var(--glass-border)">
              <div>
                <div style="font-size:13px;font-weight:500"><%= i.getProductName() %></div>
                <div style="font-size:11px;color:var(--text-muted)">Min: <%= i.getMinQuantity() %> units</div>
              </div>
              <div class="text-end">
                <span class="badge badge-danger"><%= i.getQuantity() %> left</span>
              </div>
            </div>
          <% } } else { %>
            <div class="empty-state"><i class="fas fa-check-circle" style="color:var(--success)"></i><h5>Stock levels are healthy</h5></div>
          <% } %>
        </div>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
