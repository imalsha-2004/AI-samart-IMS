<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Product> products = (List<Product>) request.getAttribute("products");
   List<Category> categories = (List<Category>) request.getAttribute("categories"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Products - Smart IMS</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
  <link href="css/style.css" rel="stylesheet">
</head>
<body>
<div class="bg-orb"></div><div class="bg-orb"></div><div class="bg-orb"></div>
<%@ include file="sidebar.jsp" %>

<div class="main-content">
  <div class="top-header">
    <div class="top-header-left">
      <button class="toggle-sidebar" id="toggleSidebar" onclick="App.toggleSidebar()"><i class="fas fa-bars"></i></button>
      <div>
        <h1>Products</h1>
        <p>Manage your product catalog</p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <div class="search-bar"><i class="fas fa-search"></i><input type="text" class="form-control" placeholder="Search products..."></div>
      <a href="products?action=new" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i>Add Product</a>
    </div>
  </div>

  <% 
    String errorMsg = request.getParameter("error");
    String successMsg = request.getParameter("success");
    if (errorMsg != null) { 
  %>
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
      <i class="fas fa-exclamation-circle me-2"></i><%= errorMsg %>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  <% } else if (successMsg != null) { %>
    <div class="alert alert-success alert-dismissible fade show" role="alert">
      <i class="fas fa-check-circle me-2"></i><%= successMsg %>
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  <% } %>

  <div class="glass-card animate-fade">
    <div class="glass-card-body p-0">
      <div class="table-wrap">
        <table class="table table-hover">
          <thead>
            <tr>
              <th>ID</th><th>Name</th><th>Category</th><th>Price</th><th>Cost</th><th>Stock</th><th>Status</th><th style="width:100px">Actions</th>
            </tr>
          </thead>
          <tbody>
            <% if (products != null) for (Product p : products) { %>
            <tr>
              <td><span class="text-muted">#<%= p.getProductId() %></span></td>
              <td>
                <div style="display:flex;align-items:center;gap:10px">
                  <div style="width:32px;height:32px;border-radius:8px;background:var(--gradient-1);display:flex;align-items:center;justify-content:center;font-size:12px;color:#fff;flex-shrink:0">
                    <i class="fas fa-box"></i>
                  </div>
                  <div>
                    <div style="font-weight:600;font-size:13px"><%= p.getName() %></div>
                    <div style="font-size:11px;color:var(--text-muted)"><%= p.getBarcode() != null ? p.getBarcode() : "No barcode" %></div>
                  </div>
                </div>
              </td>
              <td><span style="font-size:13px"><%= p.getCategoryName() != null ? p.getCategoryName() : "-" %></span></td>
              <td><span style="font-weight:600">$<%= String.format("%.2f", p.getUnitPrice()) %></span></td>
              <td><span class="text-muted">$<%= String.format("%.2f", p.getCostPrice()) %></span></td>
              <td>
                <div class="d-flex align-items-center gap-2" style="max-width:120px">
                  <div class="progress flex-grow-1" style="height:4px">
                    <div class="progress-bar" style="width:<%= Math.min(100, (p.getCurrentStock() > 0 ? p.getCurrentStock() : 50)) %>%"></div>
                  </div>
                  <span style="font-size:12px;font-weight:600"><%= p.getCurrentStock() %></span>
                </div>
              </td>
              <td><span class="badge badge-<%= "active".equals(p.getStatus()) ? "success" : "danger" %>"><%= p.getStatus() %></span></td>
              <td>
                <div class="d-flex gap-1">
                  <a href="products?action=edit&id=<%= p.getProductId() %>" class="btn btn-sm btn-glass"><i class="fas fa-edit"></i></a>
                  <form method="POST" action="products" style="display:inline" onsubmit="return confirm('Delete this product?')">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="<%= p.getProductId() %>">
                    <button class="btn btn-sm btn-glass" style="color:var(--danger)"><i class="fas fa-trash"></i></button>
                  </form>
                </div>
              </td>
            </tr>
            <% } %>
            <% if (products == null || products.isEmpty()) { %>
            <tr><td colspan="8"><div class="empty-state"><i class="fas fa-box"></i><h5>No products found</h5></div></td></tr>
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
