<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Smart IMS - Login</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
  <link href="css/style.css" rel="stylesheet">
  <style>
    body { background: var(--bg-primary); }
    .login-logo { width: 70px; height: 70px; background: var(--gradient-1); border-radius: 20px; display: flex; align-items: center; justify-content: center; margin: 0 auto 16px; font-size: 30px; color: #fff; box-shadow: 0 10px 40px rgba(108,92,231,0.3); }
    .login-input { background: rgba(255,255,255,0.04) !important; border: 1px solid rgba(255,255,255,0.08) !important; color: #fff !important; border-radius: 12px !important; padding: 14px 16px !important; font-size: 14px !important; }
    .login-input:focus { border-color: var(--accent) !important; box-shadow: 0 0 0 3px rgba(108,92,231,0.15) !important; }
    .login-input::placeholder { color: rgba(255,255,255,0.3) !important; }
    .login-btn { background: var(--gradient-1); border: none; border-radius: 12px; padding: 14px; font-weight: 600; font-size: 15px; color: #fff; width: 100%; transition: all .3s; }
    .login-btn:hover { transform: translateY(-2px); box-shadow: 0 10px 40px rgba(108,92,231,0.4); }
    .particle { position: absolute; width: 4px; height: 4px; background: rgba(108,92,231,0.4); border-radius: 50%; animation: particleFloat 15s infinite; }
    @keyframes particleFloat { 0%,100% { transform: translateY(0) translateX(0); opacity: 0; } 10% { opacity: 1; } 90% { opacity: 1; } 100% { transform: translateY(-100vh) translateX(100px); opacity: 0; } }
  </style>
</head>
<body class="login-page">
  <div class="bg-shapes">
    <div class="shape"></div><div class="shape"></div><div class="shape"></div>
    <% for (int i = 0; i < 20; i++) { %>
      <div class="particle" style="left:<%= Math.random()*100 %>%width:<%= 2+Math.random()*4 %>px;height:<%= 2+Math.random()*4 %>px;animation-delay:<%= Math.random()*15 %>s;animation-duration:<%= 10+Math.random()*15 %>s"></div>
    <% } %>
  </div>

  <div class="login-card">
    <div class="login-card-inner">
      <div class="login-logo"><i class="fas fa-cubes"></i></div>
      <h3 style="text-align:center;font-weight:700;margin-bottom:4px">Welcome Back</h3>
      <p style="text-align:center;color:var(--text-muted);font-size:13px;margin-bottom:28px">Sign in to your Smart IMS account</p>

      <% if (request.getAttribute("error") != null) { %>
        <div style="background:rgba(255,118,117,0.1);border:1px solid rgba(255,118,117,0.2);border-radius:12px;padding:12px 16px;color:var(--danger);font-size:13px;margin-bottom:20px;display:flex;align-items:center;gap:10px">
          <i class="fas fa-exclamation-circle"></i><span><%= request.getAttribute("error") %></span>
        </div>
      <% } %>

      <form action="login" method="POST">
        <div class="mb-3">
          <label class="form-label">Username</label>
          <div style="position:relative">
            <i class="fas fa-user" style="position:absolute;left:16px;top:50%;transform:translateY(-50%);color:var(--text-muted);font-size:14px;z-index:5"></i>
            <input type="text" name="username" class="login-input form-control" style="padding-left:44px!important" placeholder="Enter username" required>
          </div>
        </div>
        <div class="mb-4">
          <label class="form-label">Password</label>
          <div style="position:relative">
            <i class="fas fa-lock" style="position:absolute;left:16px;top:50%;transform:translateY(-50%);color:var(--text-muted);font-size:14px;z-index:5"></i>
            <input type="password" name="password" class="login-input form-control" style="padding-left:44px!important" placeholder="Enter password" required>
          </div>
        </div>
        <button type="submit" class="login-btn"><i class="fas fa-sign-in-alt me-2"></i>Sign In</button>
      </form>

      <div style="text-align:center;margin-top:20px">
        <small style="color:var(--text-dim);font-size:12px">Default: <span style="color:var(--text-muted)">admin / admin123</span></small>
      </div>

      <div style="text-align:center;margin-top:12px">
        <small style="color:var(--text-dim);font-size:11px">
          <i class="fas fa-robot me-1"></i>AI-Powered Smart Inventory Management System v2.0
        </small>
      </div>
    </div>
  </div>

  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
  <script>
    document.querySelector('form').addEventListener('submit', function(e) {
      const btn = this.querySelector('.login-btn');
      btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Signing in...';
      btn.disabled = true;
    });
  </script>
</body>
</html>
