<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   Product product = (Product) request.getAttribute("product");
   List<Category> categories = (List<Category>) request.getAttribute("categories");
   boolean isEdit = product != null; %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title><%= isEdit ? "Edit" : "Add" %> Product - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h1 class="page-title"><%= isEdit ? "Edit" : "Add" %> Product</h1>
                <p class="text-white-50"><%= isEdit ? "Update product details" : "Enter new product information" %></p>
            </div>
            <a href="products" class="btn btn-outline-light"><i class="fas fa-arrow-left me-2"></i>Back to Products</a>
        </div>

        <div class="glass-card">
            <form action="products" method="POST" enctype="multipart/form-data">
                <input type="hidden" name="productId" value="<%= isEdit ? product.getProductId() : "" %>">
                <div class="row g-4">
                    <div class="col-md-6">
                        <label class="form-label text-white-50 small fw-semibold">Product Name</label>
                        <input type="text" name="name" class="form-control" value="<%= isEdit ? product.getName() : "" %>" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label text-white-50 small fw-semibold">Category</label>
                        <select name="categoryId" class="form-control" required>
                            <option value="">Select Category</option>
                            <% if (categories != null) for (Category c : categories) { %>
                                <option value="<%= c.getCategoryId() %>" <%= isEdit && c.getCategoryId() == product.getCategoryId() ? "selected" : "" %>>
                                    <%= c.getName() %>
                                </option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">Unit Price</label>
                        <input type="number" step="0.01" name="unitPrice" class="form-control" value="<%= isEdit ? product.getUnitPrice() : "" %>" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">Cost Price</label>
                        <input type="number" step="0.01" name="costPrice" class="form-control" value="<%= isEdit ? product.getCostPrice() : "" %>" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">Reorder Level</label>
                        <input type="number" name="reorderLevel" class="form-control" value="<%= isEdit ? product.getReorderLevel() : "" %>" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">Barcode</label>
                        <input type="text" name="barcode" class="form-control" value="<%= isEdit ? product.getBarcode() : "" %>">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">SKU</label>
                        <input type="text" name="sku" class="form-control" value="<%= isEdit ? product.getSku() : "" %>">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label text-white-50 small fw-semibold">Product Image</label>
                        <input type="file" name="image" class="form-control" accept="image/*">
                    </div>
                    <div class="col-12">
                        <label class="form-label text-white-50 small fw-semibold">Description</label>
                        <textarea name="description" class="form-control" rows="3"><%= isEdit ? product.getDescription() : "" %></textarea>
                    </div>
                </div>
                <div class="mt-4 text-end">
                    <a href="products" class="btn btn-outline-light me-2">Cancel</a>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-save me-2"></i><%= isEdit ? "Update" : "Save" %> Product</button>
                </div>
            </form>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/main.js"></script>
</body>
</html>