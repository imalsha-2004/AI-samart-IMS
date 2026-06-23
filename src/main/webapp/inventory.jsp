<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Inventory> inventory = (List<Inventory>) request.getAttribute("inventory");
   List<Product> products = (List<Product>) request.getAttribute("products"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>Inventory - Smart IMS</title>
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
        <h1>Inventory</h1>
        <p>Track and manage stock levels</p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <div class="btn-group">
        <a href="inventory" class="btn btn-sm <%= request.getParameter("action") == null ? "btn-primary" : "btn-glass" %>">All</a>
        <a href="inventory?action=low" class="btn btn-sm <%= "low".equals(request.getParameter("action")) ? "btn-danger" : "btn-glass" %>">Low Stock</a>
        <a href="inventory?action=overstock" class="btn btn-sm <%= "overstock".equals(request.getParameter("action")) ? "btn-warning" : "btn-glass" %>">Overstock</a>
        <a href="inventory?action=expiring" class="btn btn-sm <%= "expiring".equals(request.getParameter("action")) ? "btn-info" : "btn-glass" %>">Expiring</a>
      </div>
      <button class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#addStockModal"><i class="fas fa-plus"></i>Add Stock</button>
    </div>
  </div>

  <%-- Stock stats --%>
  <div class="row g-3 mb-4">
    <div class="col-md-3">
      <div class="stat-card stat-accent animate-fade stagger-1">
        <div class="stat-glow"></div>
        <div class="stat-label">Total Items</div>
        <div class="stat-value"><%= inventory != null ? inventory.size() : 0 %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-success animate-fade stagger-2">
        <div class="stat-glow"></div>
        <div class="stat-label">In Stock</div>
        <div class="stat-value"><%= inventory != null ? inventory.stream().filter(i -> i.getQuantity() > i.getMinQuantity()).count() : 0 %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-warning animate-fade stagger-3">
        <div class="stat-glow"></div>
        <div class="stat-label">Low Stock</div>
        <div class="stat-value"><%= inventory != null ? inventory.stream().filter(i -> i.isLowStock() && i.getQuantity() > 0).count() : 0 %></div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="stat-card stat-danger animate-fade stagger-4">
        <div class="stat-glow"></div>
        <div class="stat-label">Out of Stock</div>
        <div class="stat-value"><%= inventory != null ? inventory.stream().filter(i -> i.getQuantity() <= 0).count() : 0 %></div>
      </div>
    </div>
  </div>

  <%-- Inventory Table --%>
  <div class="glass-card animate-fade">
    <div class="glass-card-body p-0">
      <div class="table-wrap">
        <table class="table table-hover">
          <thead>
            <tr>
              <th>Product</th><th>Category</th><th>Quantity</th><th>Min</th><th>Max</th><th>Status</th><th>Expiry</th><th>Location</th><th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <% if (inventory != null) for (Inventory inv : inventory) { %>
            <tr>
              <td>
                <div style="font-weight:600;font-size:13px"><%= inv.getProductName() != null ? inv.getProductName() : "Product #" + inv.getProductId() %></div>
              </td>
              <td><span style="font-size:13px"><%= inv.getCategoryName() != null ? inv.getCategoryName() : "-" %></span></td>
              <td>
                <div class="d-flex align-items-center gap-2" style="max-width:120px">
                  <div class="progress flex-grow-1" style="height:5px">
                    <% int pct = inv.getMaxQuantity() > 0 ? Math.min(100, inv.getQuantity() * 100 / inv.getMaxQuantity()) : 50; %>
                    <div class="progress-bar" style="width:<%= pct %>%;<%= inv.isLowStock() ? "background:var(--danger)" : inv.isOverstock() ? "background:var(--warning)" : "" %>"></div>
                  </div>
                  <span style="font-size:13px;font-weight:700"><%= inv.getQuantity() %></span>
                </div>
              </td>
              <td><%= inv.getMinQuantity() %></td>
              <td><%= inv.getMaxQuantity() %></td>
              <td>
                <% if (inv.getQuantity() <= 0) { %>
                  <span class="badge badge-danger">Out of Stock</span>
                <% } else if (inv.isLowStock()) { %>
                  <span class="badge badge-warning">Low Stock</span>
                <% } else if (inv.isOverstock()) { %>
                  <span class="badge badge-info">Overstock</span>
                <% } else { %>
                  <span class="badge badge-success">Normal</span>
                <% } %>
              </td>
              <td style="font-size:12px">
                <%= inv.getExpiryDate() != null ? inv.getExpiryDate().toString() : "<span class='text-muted'>N/A</span>" %>
                <% if (inv.isExpiringSoon(14)) { %><i class="fas fa-exclamation-triangle text-warning ms-1"></i><% } %>
              </td>
              <td style="font-size:12px"><%= inv.getLocation() != null ? inv.getLocation() : "-" %></td>
              <td>
                <button class="btn btn-sm btn-glass edit-stock-btn"
                  data-inv-id="<%= inv.getInventoryId() %>"
                  data-prod-id="<%= inv.getProductId() %>"
                  data-qty="<%= inv.getQuantity() %>"
                  data-min-qty="<%= inv.getMinQuantity() %>"
                  data-max-qty="<%= inv.getMaxQuantity() %>"
                  data-reorder-qty="<%= inv.getReorderQty() %>"
                  data-batch="<%= inv.getBatchNumber() != null ? inv.getBatchNumber().replace("\"", "&quot;") : "" %>"
                  data-location="<%= inv.getLocation() != null ? inv.getLocation().replace("\"", "&quot;") : "" %>"
                  data-expiry="<%= inv.getExpiryDate() != null ? inv.getExpiryDate().toString() : "" %>"
                  data-prod-name="<%= inv.getProductName() != null ? inv.getProductName().replace("\"", "&quot;") : "" %>"
                  title="Edit"><i class="fas fa-edit"></i></button>
                <form method="POST" action="inventory" style="display:inline" onsubmit="return confirm('Delete this inventory record?')">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="id" value="<%= inv.getInventoryId() %>">
                  <button class="btn btn-sm btn-glass" type="submit" style="color:var(--danger)" title="Delete"><i class="fas fa-trash"></i></button>
                </form>
              </td>
            </tr>
            <% } %>
            <% if (inventory == null || inventory.isEmpty()) { %>
            <tr><td colspan="9"><div class="empty-state"><i class="fas fa-warehouse"></i><h5>No inventory records</h5></div></td></tr>
            <% } %>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<%-- Add Stock Modal --%>
<div class="modal fade" id="addStockModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header"><h5 class="modal-title"><i class="fas fa-plus-circle me-2"></i>Add Stock</h5><button class="btn-close" data-bs-dismiss="modal"></button></div>
      <form method="POST" action="inventory">
        <div class="modal-body">
          <input type="hidden" name="action" value="add">
          <div class="mb-3">
            <label class="form-label">Product</label>
            <select name="productId" class="form-control" required>
              <option value="">Select product...</option>
              <% if (products != null) for (Product p : products) { %>
                <option value="<%= p.getProductId() %>"><%= p.getName() %></option>
              <% } %>
            </select>
          </div>
          <div class="mb-3">
            <label class="form-label">Quantity</label>
            <input type="number" name="quantity" class="form-control" min="1" required>
          </div>
          <div class="mb-3">
            <label class="form-label">Batch Number</label>
            <input type="text" name="batchNumber" class="form-control" placeholder="Optional">
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn btn-glass" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-primary"><i class="fas fa-save me-2"></i>Add Stock</button>
        </div>
      </form>
    </div>
  </div>
</div>

<%-- Edit Stock Modal --%>
<div class="modal fade" id="editStockModal" tabindex="-1">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header"><h5 class="modal-title"><i class="fas fa-edit me-2"></i>Edit Stock</h5><button class="btn-close" data-bs-dismiss="modal"></button></div>
      <form method="POST" action="inventory">
        <div class="modal-body">
          <input type="hidden" name="action" value="update">
          <input type="hidden" name="inventoryId" id="editInvId">
          <div class="mb-3">
            <label class="form-label">Product</label>
            <input type="text" id="editProdName" class="form-control" readonly>
            <input type="hidden" name="productId" id="editProdId">
          </div>
          <div class="mb-3">
            <label class="form-label">Quantity</label>
            <input type="number" name="quantity" id="editQty" class="form-control" min="0" required>
          </div>
          <div class="row g-2 mb-3">
            <div class="col-6">
              <label class="form-label">Min Quantity</label>
              <input type="number" name="minQuantity" id="editMinQty" class="form-control" min="0">
            </div>
            <div class="col-6">
              <label class="form-label">Max Quantity</label>
              <input type="number" name="maxQuantity" id="editMaxQty" class="form-control" min="0">
            </div>
          </div>
          <div class="mb-3">
            <label class="form-label">Location</label>
            <input type="text" name="location" id="editLocation" class="form-control" placeholder="e.g. Aisle 3, Shelf B">
          </div>
          <div class="mb-3">
            <label class="form-label">Batch Number</label>
            <input type="text" name="batchNumber" id="editBatch" class="form-control" placeholder="Optional">
          </div>
          <div class="mb-3">
            <label class="form-label">Expiry Date</label>
            <input type="date" name="expiryDate" id="editExpiry" class="form-control">
          </div>
        </div>
        <div class="modal-footer">
          <button class="btn btn-glass" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-primary"><i class="fas fa-save me-2"></i>Update Stock</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="js/main.js"></script>
<script>
document.querySelectorAll('.edit-stock-btn').forEach(function(btn) {
  btn.addEventListener('click', function() {
    document.getElementById('editInvId').value = this.dataset.invId;
    document.getElementById('editProdId').value = this.dataset.prodId;
    document.getElementById('editProdName').value = this.dataset.prodName;
    document.getElementById('editQty').value = this.dataset.qty;
    document.getElementById('editMinQty').value = this.dataset.minQty;
    document.getElementById('editMaxQty').value = this.dataset.maxQty;
    document.getElementById('editBatch').value = this.dataset.batch;
    document.getElementById('editLocation').value = this.dataset.location;
    document.getElementById('editExpiry').value = this.dataset.expiry;
    var modal = new bootstrap.Modal(document.getElementById('editStockModal'));
    modal.show();
  });
});
</script>
</body>
</html>
