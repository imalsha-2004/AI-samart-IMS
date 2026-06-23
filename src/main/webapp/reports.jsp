<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
   List<Sales> sales = (List<Sales>) request.getAttribute("sales");
   String reportType = (String) request.getAttribute("reportType"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Reports - Smart IMS</title>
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
        <h1>Reports</h1>
        <p><%= reportType != null ? reportType : "Sales & Inventory Analytics" %></p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <div class="btn-group">
        <a href="reports?action=daily" class="btn btn-sm <%= "daily".equals(request.getParameter("action")) ? "btn-primary" : "btn-glass" %>">Daily</a>
        <a href="reports?action=weekly" class="btn btn-sm <%= "weekly".equals(request.getParameter("action")) ? "btn-primary" : "btn-glass" %>">Weekly</a>
        <a href="reports?action=monthly" class="btn btn-sm <%= "monthly".equals(request.getParameter("action")) ? "btn-primary" : "btn-glass" %>">Monthly</a>
      </div>
      <div class="dropdown">
        <button class="btn btn-glass btn-sm" data-bs-toggle="dropdown"><i class="fas fa-download"></i>Export</button>
        <div class="dropdown-menu dropdown-menu-end">
          <a class="dropdown-item" href="reports?action=export-sales"><i class="fas fa-file-export"></i>Sales Report</a>
          <a class="dropdown-item" href="reports?action=export-inventory"><i class="fas fa-file-export"></i>Inventory Report</a>
        </div>
      </div>
    </div>
  </div>

  <%-- KPI cards --%>
  <div class="row g-3 mb-4">
    <div class="col-md-3">
      <div class="stat-card stat-accent animate-fade stagger-1">
        <div class="stat-glow"></div>
        <div class="stat-label">Total Revenue</div>
        <div class="stat-value" style="font-size:24px">$<%= stats != null && stats.get("totalRevenue") != null ? String.format("%,.0f", stats.get("totalRevenue")) : "0" %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-success animate-fade stagger-2">
        <div class="stat-glow"></div>
        <div class="stat-label">Total Sales</div>
        <div class="stat-value"><%= stats != null && stats.get("totalSales") != null ? stats.get("totalSales") : "0" %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-warning animate-fade stagger-3">
        <div class="stat-glow"></div>
        <div class="stat-label">Avg Order Value</div>
        <div class="stat-value" style="font-size:24px">$<%= stats != null && stats.get("avgOrderValue") != null ? String.format("%,.2f", stats.get("avgOrderValue")) : "0" %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-info animate-fade stagger-4">
        <div class="stat-glow"></div>
        <div class="stat-label">Products</div>
        <div class="stat-value"><%= stats != null && stats.get("totalProducts") != null ? stats.get("totalProducts") : "0" %></div>
      </div>
    </div>
  </div>

  <%-- Charts --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-8">
      <div class="glass-card animate-fade stagger-5">
        <div class="glass-card-body">
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px">Sales Trend <span style="font-size:12px;font-weight:400;color:var(--text-muted)">(Monthly)</span></h5>
          <div class="chart-container" style="height:300px"><canvas id="salesTrendChart"></canvas></div>
        </div>
      </div>
    </div>
    <div class="col-xl-4">
      <div class="glass-card animate-fade stagger-6">
        <div class="glass-card-body">
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px">Stock Distribution</h5>
          <div class="chart-container" style="height:280px"><canvas id="stockPieChart"></canvas></div>
        </div>
      </div>
    </div>
  </div>

  <%-- Sales table --%>
  <div class="glass-card animate-fade stagger-7">
    <div class="glass-card-body">
      <h5 style="font-size:15px;font-weight:600;margin-bottom:16px"><%= reportType != null ? reportType : "Recent Sales" %></h5>
      <div class="table-wrap">
        <table class="table table-hover">
          <thead>
            <tr>
              <th>Invoice</th><th>Customer</th><th>Date</th><th>Amount</th><th>Discount</th><th>Total</th><th>Payment</th>
            </tr>
          </thead>
          <tbody>
            <% if (sales != null) for (Sales s : sales) { %>
            <tr>
              <td><span class="text-muted"><%= s.getInvoiceNumber() %></span></td>
              <td><%= s.getCustomerName() != null ? s.getCustomerName() : "Walk-in" %></td>
              <td style="font-size:12px"><%= s.getFormattedDate() %></td>
              <td>$<%= String.format("%.2f", s.getTotalAmount()) %></td>
              <td>$<%= String.format("%.2f", s.getDiscount()) %></td>
              <td style="font-weight:600">$<%= String.format("%.2f", s.getGrandTotal()) %></td>
              <td><span class="badge badge-<%= "cash".equals(s.getPaymentMethod()) ? "success" : "card".equals(s.getPaymentMethod()) ? "info" : "warning" %>"><%= s.getPaymentMethod() %></span></td>
            </tr>
            <% } %>
            <% if (sales == null || sales.isEmpty()) { %>
            <tr><td colspan="7"><div class="empty-state"><i class="fas fa-chart-bar"></i><h5>No sales data</h5></div></td></tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
