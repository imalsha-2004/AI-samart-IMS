<%@ page import="com.smartims.model.User" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; } %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Settings - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title"><i class="fas fa-cog me-2"></i>Settings</h1><p class="text-white-50">Manage your account settings</p></div>
        </div>

        <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success bg-success bg-opacity-10 border-success border-opacity-25 text-success">${success}</div>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger bg-danger bg-opacity-10 border-danger border-opacity-25 text-danger">${error}</div>
        <% } %>

        <div class="row g-3">
            <div class="col-xl-6">
                <div class="glass-card p-4">
                    <h5 class="text-white fw-semibold mb-3"><i class="fas fa-user me-2 text-primary"></i>Profile Settings</h5>
                    <form action="settings" method="POST">
                        <input type="hidden" name="action" value="profile">
                        <div class="mb-3"><label class="form-label text-white-50">Full Name</label><input type="text" name="fullName" class="form-control" value="<%= user.getFullName() %>"></div>
                        <div class="mb-3"><label class="form-label text-white-50">Email</label><input type="email" name="email" class="form-control" value="<%= user.getEmail() %>"></div>
                        <div class="mb-3"><label class="form-label text-white-50">Phone</label><input type="text" name="phone" class="form-control" value="<%= user.getPhone() != null ? user.getPhone() : "" %>"></div>
                        <button type="submit" class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;">Update Profile</button>
                    </form>
                </div>
            </div>
            <div class="col-xl-6">
                <div class="glass-card p-4">
                    <h5 class="text-white fw-semibold mb-3"><i class="fas fa-lock me-2 text-warning"></i>Change Password</h5>
                    <form action="settings" method="POST">
                        <input type="hidden" name="action" value="password">
                        <div class="mb-3"><label class="form-label text-white-50">Current Password</label><input type="password" name="currentPassword" class="form-control" required></div>
                        <div class="mb-3"><label class="form-label text-white-50">New Password</label><input type="password" name="newPassword" class="form-control" required></div>
                        <div class="mb-3"><label class="form-label text-white-50">Confirm Password</label><input type="password" name="confirmPassword" class="form-control" required></div>
                        <button type="submit" class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;">Change Password</button>
                    </form>
                </div>
            </div>
        </div>

        <div class="glass-card p-4 mt-4">
            <h5 class="text-white fw-semibold mb-3"><i class="fas fa-palette me-2 text-info"></i>Appearance</h5>
            <div class="d-flex gap-3 align-items-center">
                <span class="text-white-50">Theme:</span>
                <button class="btn btn-glass" onclick="localStorage.setItem('theme','dark');document.documentElement.setAttribute('data-bs-theme','dark')"><i class="fas fa-moon me-2"></i>Dark</button>
                <button class="btn btn-glass" onclick="localStorage.setItem('theme','light');document.documentElement.setAttribute('data-bs-theme','light')"><i class="fas fa-sun me-2"></i>Light</button>
            </div>
        </div>

        <div class="glass-card p-4 mt-3">
            <h5 class="text-white fw-semibold mb-3"><i class="fas fa-info-circle me-2 text-secondary"></i>System Information</h5>
            <div class="row g-3">
                <div class="col-md-3"><small class="text-white-50">Application</small><div class="text-white">Smart IMS v2.0</div></div>
                <div class="col-md-3"><small class="text-white-50">User Role</small><div class="text-white"><%= user.getRole().toUpperCase() %></div></div>
                <div class="col-md-3"><small class="text-white-50">Account Status</small><div class="text-success">ACTIVE</div></div>
                <div class="col-md-3"><small class="text-white-50">AI Engine</small><div class="text-info">Flask + Scikit-learn</div></div>
            </div>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/main.js"></script>
    <script>
        document.querySelector('form[action="settings"]:last-of-type')?.addEventListener('submit', function(e) {
            const pwd = this.querySelector('input[name="newPassword"]').value;
            const confirm = this.querySelector('input[name="confirmPassword"]').value;
            if (pwd !== confirm) { e.preventDefault(); alert('Passwords do not match!'); }
        });
    </script>
</body>
</html>
