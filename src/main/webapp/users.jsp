<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   if (!"admin".equals(user.getRole())) { response.sendRedirect("dashboard"); return; }
   List<User> users = (List<User>) request.getAttribute("users");
   User editUser = (User) request.getAttribute("editUser");
   String error = (String) request.getAttribute("error");
   String success = (String) request.getAttribute("success"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>User Management - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title"><i class="fas fa-users-cog me-2"></i>User Management</h1><p class="text-white-50">Manage system users and roles</p></div>
            <button class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;" data-bs-toggle="modal" data-bs-target="#userModal"><i class="fas fa-plus me-2"></i>Add User</button>
        </div>

        <% if (error != null) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert"><i class="fas fa-exclamation-circle me-2"></i><%= error %><button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button></div>
        <% } %>
        <% if (success != null) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert"><i class="fas fa-check-circle me-2"></i><%= success %><button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button></div>
        <% } %>

        <div class="glass-card p-4">
            <div class="table-responsive">
                <table class="table table-dark table-hover align-middle">
                    <thead><tr><th>Username</th><th>Full Name</th><th>Email</th><th>Role</th><th>Status</th><th>Actions</th></tr></thead>
                    <tbody>
                        <% if (users != null) for (User u : users) { %>
                        <tr>
                            <td><%= u.getUsername() %></td>
                            <td><%= u.getFullName() %></td>
                            <td><%= u.getEmail() %></td>
                            <td><span class="badge bg-<%= "admin".equals(u.getRole()) ? "danger" : "info" %>"><%= u.getRole() %></span></td>
                            <td><span class="badge bg-<%= "active".equals(u.getStatus()) ? "success" : "secondary" %>"><%= u.getStatus() %></span></td>
                            <td>
                                <button class="btn btn-sm btn-glass me-1" onclick="openEditModal(<%= u.getUserId() %>,'<%= u.getUsername() %>','<%= u.getFullName() != null ? u.getFullName().replace("'","\\'") : "" %>','<%= u.getEmail() != null ? u.getEmail().replace("'","\\'") : "" %>','<%= u.getPhone() != null ? u.getPhone().replace("'","\\'") : "" %>','<%= u.getRole() %>','<%= u.getStatus() %>')" title="Edit"><i class="fas fa-edit text-info"></i></button>
                                <form action="users" method="POST" style="display:inline" onsubmit="return confirm('Delete user <%= u.getUsername() %>?')">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= u.getUserId() %>">
                                    <button class="btn btn-sm btn-glass" type="submit" <%= u.getUserId() == user.getUserId() ? "disabled" : "" %> title="Delete"><i class="fas fa-trash text-<%= u.getUserId() == user.getUserId() ? "secondary" : "danger" %>"></i></button>
                                </form>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add User Modal -->
    <div class="modal fade" id="userModal" tabindex="-1">
        <div class="modal-dialog"><div class="modal-content glass-card">
            <div class="modal-header border-0"><h5 class="text-white">Add User</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
            <div class="modal-body">
                <form action="users" method="POST">
                    <div class="mb-3"><label class="form-label text-white-50">Username</label><input type="text" name="username" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Password</label><input type="password" name="password" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Full Name</label><input type="text" name="fullName" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Email</label><input type="email" name="email" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Phone</label><input type="text" name="phone" class="form-control"></div>
                    <div class="mb-3"><label class="form-label text-white-50">Role</label>
                        <select name="role" class="form-control"><option value="staff">Staff</option><option value="admin">Admin</option></select>
                    </div>
                    <button type="submit" class="btn btn-primary w-100" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;">Add User</button>
                </form>
            </div>
        </div></div>
    </div>

    <!-- Edit User Modal -->
    <div class="modal fade" id="editUserModal" tabindex="-1">
        <div class="modal-dialog"><div class="modal-content glass-card">
            <div class="modal-header border-0"><h5 class="text-white">Edit User</h5><button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button></div>
            <div class="modal-body">
                <form action="users" method="POST">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="userId" id="editUserId">
                    <div class="mb-3"><label class="form-label text-white-50">Username</label><input type="text" name="username" id="editUsername" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Password (leave blank to keep current)</label><input type="password" name="password" class="form-control"></div>
                    <div class="mb-3"><label class="form-label text-white-50">Full Name</label><input type="text" name="fullName" id="editFullName" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Email</label><input type="email" name="email" id="editEmail" class="form-control" required></div>
                    <div class="mb-3"><label class="form-label text-white-50">Phone</label><input type="text" name="phone" id="editPhone" class="form-control"></div>
                    <div class="mb-3"><label class="form-label text-white-50">Role</label>
                        <select name="role" id="editRole" class="form-control"><option value="staff">Staff</option><option value="admin">Admin</option></select>
                    </div>
                    <div class="mb-3"><label class="form-label text-white-50">Status</label>
                        <select name="status" id="editStatus" class="form-control"><option value="active">Active</option><option value="inactive">Inactive</option></select>
                    </div>
                    <button type="submit" class="btn btn-primary w-100" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;">Update User</button>
                </form>
            </div>
        </div></div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script>
    function openEditModal(id, username, fullName, email, phone, role, status) {
        document.getElementById('editUserId').value = id;
        document.getElementById('editUsername').value = username;
        document.getElementById('editFullName').value = fullName;
        document.getElementById('editEmail').value = email;
        document.getElementById('editPhone').value = phone;
        document.getElementById('editRole').value = role;
        document.getElementById('editStatus').value = status || 'active';
        new bootstrap.Modal(document.getElementById('editUserModal')).show();
    }
    </script>
</body>
</html>
