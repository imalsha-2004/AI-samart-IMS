<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Category> categories = (List<Category>) request.getAttribute("categories"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Categories - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title">Categories</h1><p class="text-white-50">Manage product categories</p></div>
            <button class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;" data-bs-toggle="modal" data-bs-target="#catModal"><i class="fas fa-plus me-2"></i>Add Category</button>
        </div>
        <div class="row g-3">
            <% if (categories != null) for (Category c : categories) { %>
            <div class="col-xl-3 col-md-4 col-sm-6">
                <div class="glass-card p-4 text-center">
                    <div style="width:50px;height:50px;background:linear-gradient(135deg,#667eea,#764ba2);border-radius:14px;display:flex;align-items:center;justify-content:center;margin:0 auto 12px;">
                        <i class="fas fa-tag text-white"></i>
                    </div>
                    <h6 class="text-white fw-semibold"><%= c.getName() %></h6>
                    <small class="text-white-50"><%= c.getDescription() != null ? c.getDescription() : "" %></small>
                    <div class="mt-3"><a href="categories?action=delete&id=<%= c.getCategoryId() %>" class="btn btn-sm btn-glass" onclick="return confirm('Delete?')"><i class="fas fa-trash text-danger"></i></a></div>
                </div>
            </div>
            <% } %>
        </div>
    </div>

    <div class="modal fade" id="catModal" tabindex="-1">
        <div class="modal-dialog"><div class="modal-content glass-card">
            <div class="modal-header border-0"><h5 class="text-white">Add Category</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
            <div class="modal-body">
                <form action="categories" method="POST">
                    <div class="mb-3"><label class="form-label text-white-50">Name</label><input type="text" name="name" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Description</label><textarea name="description" class="form-control" rows="2"></textarea></div>
                    <button type="submit" class="btn btn-primary w-100" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;">Save</button>
                </form>
            </div>
        </div></div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
