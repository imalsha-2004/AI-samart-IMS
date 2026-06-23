<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; } %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Analytics - Smart IMS</title>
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
        <h1><i class="fas fa-chart-line me-2" style="color:var(--accent)"></i>Analytics</h1>
        <p>Deep data insights and business intelligence</p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <select class="form-control form-control-sm" style="width:auto;padding:6px 12px!important">
        <option>Last 7 Days</option><option>Last 30 Days</option><option>Last Quarter</option><option>This Year</option>
      </select>
    </div>
  </div>

  <%-- KPI Row --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-accent animate-fade stagger-1">
        <div class="stat-glow"></div>
        <div class="stat-label">Revenue Growth</div>
        <div class="stat-value">+23.5%</div>
        <div class="stat-change up"><i class="fas fa-arrow-up"></i> vs last period</div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-success animate-fade stagger-2">
        <div class="stat-glow"></div>
        <div class="stat-label">Conversion Rate</div>
        <div class="stat-value">68.2%</div>
        <div class="stat-change up"><i class="fas fa-arrow-up"></i> +4.1%</div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-warning animate-fade stagger-3">
        <div class="stat-glow"></div>
        <div class="stat-label">Avg Order Value</div>
        <div class="stat-value">$142</div>
        <div class="stat-change up"><i class="fas fa-arrow-up"></i> +$12</div>
      </div>
    </div>
    <div class="col-xl-3 col-md-6">
      <div class="stat-card stat-info animate-fade stagger-4">
        <div class="stat-glow"></div>
        <div class="stat-label">Customer Retention</div>
        <div class="stat-value">87%</div>
        <div class="stat-change up"><i class="fas fa-arrow-up"></i> +5%</div>
      </div>
    </div>
  </div>

  <%-- Charts Row --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-8">
      <div class="glass-card animate-fade stagger-5">
        <div class="glass-card-body">
          <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 style="font-size:15px;font-weight:600;margin:0">Monthly Revenue <span style="font-weight:400;color:var(--text-muted);font-size:12px">(Year-over-Year)</span></h5>
          </div>
          <div class="chart-container" style="height:300px"><canvas id="monthlyChart"></canvas></div>
        </div>
      </div>
    </div>
    <div class="col-xl-4">
      <div class="glass-card animate-fade stagger-6">
        <div class="glass-card-body">
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px">Top Insights</h5>
          <div class="list-group">
            <div class="list-group-item d-flex align-items-center gap-3">
              <div style="width:32px;height:32px;border-radius:8px;background:rgba(108,92,231,0.15);display:flex;align-items:center;justify-content:center;color:var(--accent)"><i class="fas fa-trophy"></i></div>
              <div><div style="font-size:13px;font-weight:500">Best Day: Saturday</div><div style="font-size:11px;color:var(--text-muted)">25% more sales than average</div></div>
            </div>
            <div class="list-group-item d-flex align-items-center gap-3">
              <div style="width:32px;height:32px;border-radius:8px;background:rgba(0,184,148,0.15);display:flex;align-items:center;justify-content:center;color:var(--success)"><i class="fas fa-chart-line"></i></div>
              <div><div style="font-size:13px;font-weight:500">Top Category: Electronics</div><div style="font-size:11px;color:var(--text-muted)">32% of total revenue</div></div>
            </div>
            <div class="list-group-item d-flex align-items-center gap-3">
              <div style="width:32px;height:32px;border-radius:8px;background:rgba(253,203,110,0.15);display:flex;align-items:center;justify-content:center;color:var(--warning)"><i class="fas fa-clock"></i></div>
              <div><div style="font-size:13px;font-weight:500">Peak Hours: 10AM-2PM</div><div style="font-size:11px;color:var(--text-muted)">40% of daily transactions</div></div>
            </div>
            <div class="list-group-item d-flex align-items-center gap-3">
              <div style="width:32px;height:32px;border-radius:8px;background:rgba(255,118,117,0.15);display:flex;align-items:center;justify-content:center;color:var(--danger)"><i class="fas fa-exclamation-triangle"></i></div>
              <div><div style="font-size:13px;font-weight:500">At Risk: 12 Products</div><div style="font-size:11px;color:var(--text-muted)">Low stock or declining sales</div></div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>

  <%-- Bottom Row --%>
  <div class="row g-3">
    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-7">
        <div class="glass-card-body">
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px">Payment Method Distribution</h5>
          <div class="row g-3">
            <div class="col-4 text-center">
              <div style="width:56px;height:56px;border-radius:14px;background:rgba(0,184,148,0.15);display:flex;align-items:center;justify-content:center;margin:0 auto 8px;font-size:24px;color:var(--success)"><i class="fas fa-money-bill-wave"></i></div>
              <div style="font-size:20px;font-weight:700">45%</div>
              <div style="font-size:12px;color:var(--text-muted)">Cash</div>
            </div>
            <div class="col-4 text-center">
              <div style="width:56px;height:56px;border-radius:14px;background:rgba(108,92,231,0.15);display:flex;align-items:center;justify-content:center;margin:0 auto 8px;font-size:24px;color:var(--accent)"><i class="fas fa-credit-card"></i></div>
              <div style="font-size:20px;font-weight:700">35%</div>
              <div style="font-size:12px;color:var(--text-muted)">Card</div>
            </div>
            <div class="col-4 text-center">
              <div style="width:56px;height:56px;border-radius:14px;background:rgba(116,185,255,0.15);display:flex;align-items:center;justify-content:center;margin:0 auto 8px;font-size:24px;color:var(--info)"><i class="fas fa-mobile-alt"></i></div>
              <div style="font-size:20px;font-weight:700">20%</div>
              <div style="font-size:12px;color:var(--text-muted)">Online</div>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-8">
        <div class="glass-card-body">
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px">Quick Actions</h5>
          <div class="row g-2">
            <div class="col-6"><a href="<%= request.getContextPath() %>/sales?action=new" class="btn btn-glass w-100 py-3"><i class="fas fa-plus-circle mb-1 d-block" style="font-size:20px"></i>New Sale</a></div>
            <div class="col-6"><a href="<%= request.getContextPath() %>/products?action=new" class="btn btn-glass w-100 py-3"><i class="fas fa-box mb-1 d-block" style="font-size:20px"></i>Add Product</a></div>
            <div class="col-6"><a href="<%= request.getContextPath() %>/reports?action=export-sales" class="btn btn-glass w-100 py-3"><i class="fas fa-file-export mb-1 d-block" style="font-size:20px"></i>Export Report</a></div>
            <div class="col-6"><a href="<%= request.getContextPath() %>/ai" class="btn btn-glass w-100 py-3"><i class="fas fa-robot mb-1 d-block" style="font-size:20px"></i>AI Insights</a></div>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
</body>
</html>
