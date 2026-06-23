<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<AIPrediction> restockPreds = (List<AIPrediction>) request.getAttribute("restockPredictions");
   List<AIPrediction> trendPreds = (List<AIPrediction>) request.getAttribute("trendPredictions");
   List<AIPrediction> stockAnalysis = (List<AIPrediction>) request.getAttribute("stockAnalysis");
   List<Product> products = (List<Product>) request.getAttribute("products"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
  <title>AI Dashboard - Smart IMS</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
  <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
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
        <h1><i class="fas fa-robot gradient-text me-2"></i>AI Insights</h1>
        <p>Machine learning powered inventory intelligence</p>
      </div>
    </div>
    <div class="top-header-right">
      <button class="btn btn-glass btn-sm" onclick="App.toggleTheme()"><i class="fas fa-moon"></i></button>
      <button class="btn btn-primary btn-sm" onclick="analyzeStockMovement()"><i class="fas fa-sync-alt"></i>Run Analysis</button>
      <button class="btn btn-success btn-sm" id="reportBtn" onclick="generateReport()"><i class="fas fa-file-pdf me-1"></i>Generate Report</button>
    </div>
  </div>

  <%-- AI Stats --%>
  <div class="row g-3 mb-4">
    <div class="col-md-3">
      <div class="prediction-card animate-fade stagger-1">
        <div class="prediction-glow" style="background:var(--accent)"></div>
        <div class="prediction-value gradient-text"><%= restockPreds != null ? restockPreds.size() : 0 %></div>
        <div class="prediction-label">Restock Predictions</div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="prediction-card animate-fade stagger-2">
        <div class="prediction-glow" style="background:var(--success)"></div>
        <div class="prediction-value" style="color:var(--success)"><%= trendPreds != null ? trendPreds.size() : 0 %></div>
        <div class="prediction-label">Trend Forecasts</div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="prediction-card animate-fade stagger-3">
        <div class="prediction-glow" style="background:var(--warning)"></div>
        <div class="prediction-value" style="color:var(--warning)"><%= stockAnalysis != null ? stockAnalysis.size() : 0 %></div>
        <div class="prediction-label">Stock Analyses</div>
      </div>
    </div>
    <div class="col-md-3">
      <div class="prediction-card animate-fade stagger-4">
        <div class="prediction-glow" style="background:var(--info)"></div>
        <div class="prediction-value" style="color:var(--info)"><%= products != null ? products.size() : 0 %></div>
        <div class="prediction-label">Products Analyzed</div>
      </div>
    </div>
  </div>

  <%-- AI Features Grid --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-5" style="height:100%">
        <div class="glass-card-body">
          <div class="d-flex align-items-center gap-3 mb-3">
            <div style="width:40px;height:40px;border-radius:12px;background:rgba(108,92,231,0.15);display:flex;align-items:center;justify-content:center;color:var(--accent);font-size:18px"><i class="fas fa-boxes"></i></div>
            <div><h5 style="font-size:14px;font-weight:600;margin:0">Restock Predictions</h5><small style="color:var(--text-muted);font-size:11px">AI-driven reorder recommendations</small></div>
          </div>
          <div class="prediction-grid">
            <% if (restockPreds != null) for (int i = 0; i < Math.min(4, restockPreds.size()); i++) { AIPrediction p = restockPreds.get(i); %>
            <div style="background:var(--surface);border-radius:10px;padding:12px">
              <div style="font-size:12px;font-weight:600"><%= p.getProductName() != null ? p.getProductName() : "Product" %></div>
              <div style="font-size:20px;font-weight:700;color:var(--accent)"><%= p.getRecommendedQty() != null ? p.getRecommendedQty() : 0 %></div>
              <div style="font-size:11px;color:var(--text-muted)">Recommended qty</div>
            </div>
            <% } %>
            <% if (restockPreds == null || restockPreds.isEmpty()) { %>
            <div class="empty-state" style="padding:20px"><i class="fas fa-robot"></i><h5>No predictions yet</h5><p style="font-size:12px">Run stock analysis to generate predictions</p></div>
            <% } %>
          </div>
          <a href="<%= request.getContextPath() %>/ai?action=predictions" class="btn btn-sm btn-glass mt-3 w-100">View All Predictions</a>
        </div>
      </div>
    </div>

    <div class="col-xl-6">
      <div class="glass-card animate-fade stagger-6" style="height:100%">
        <div class="glass-card-body">
          <div class="d-flex align-items-center gap-3 mb-3">
            <div style="width:40px;height:40px;border-radius:12px;background:rgba(0,184,148,0.15);display:flex;align-items:center;justify-content:center;color:var(--success);font-size:18px"><i class="fas fa-chart-line"></i></div>
            <div><h5 style="font-size:14px;font-weight:600;margin:0">Sales Trends</h5><small style="color:var(--text-muted);font-size:11px">AI pattern recognition & forecasting</small></div>
          </div>
          <div class="chart-container" style="height:200px"><canvas id="aiTrendChart"></canvas></div>
          <div style="margin-top:12px">
            <% String trendDir = "N/A"; String trendConf = "N/A"; if (trendPreds != null && !trendPreds.isEmpty()) {
               AIPrediction tp = trendPreds.get(0);
               String ar = tp.getAnalysisResult();
               if (ar != null) {
                 if (ar.contains("Trend: upward")) trendDir = "Upward";
                 else if (ar.contains("Trend: downward")) trendDir = "Downward";
                 else if (ar.contains("Trend: flat")) trendDir = "Flat";
                 trendConf = String.format("%.0f", Math.min(tp.getConfidenceScore() * 10, 95)) + "%";
               }
            } %>
            <div class="d-flex justify-content-between mb-2"><span style="font-size:12px;color:var(--text-muted)">Trend Direction</span><span class="badge badge-<%= trendDir.equals("Upward") ? "success" : trendDir.equals("Downward") ? "danger" : "secondary" %>"><%= trendDir %> <% if (trendDir.equals("Upward")) { %><i class="fas fa-arrow-up"></i><% } else if (trendDir.equals("Downward")) { %><i class="fas fa-arrow-down"></i><% } %></span></div>
            <div class="d-flex justify-content-between mb-2"><span style="font-size:12px;color:var(--text-muted)">Forecast Confidence</span><span style="font-size:13px;font-weight:600"><%= trendConf %></span></div>
            <a href="<%= request.getContextPath() %>/ai?action=predictions" class="btn btn-sm btn-glass w-100">View Trends</a>
          </div>
        </div>
      </div>
    </div>
  </div>

  <%-- AI Assistant (Maximised) --%>
  <div class="row g-3 mb-4">
    <div class="col-xl-12">
      <div class="glass-card animate-fade stagger-7">
        <div class="glass-card-body">
          <div class="d-flex align-items-center justify-content-between mb-3">
            <div class="d-flex align-items-center gap-3">
              <div style="width:44px;height:44px;border-radius:12px;background:rgba(253,203,110,0.15);display:flex;align-items:center;justify-content:center;color:var(--warning);font-size:20px"><i class="fas fa-robot"></i></div>
              <div><h5 style="font-size:15px;font-weight:600;margin:0">AI Assistant</h5><small style="color:var(--text-muted);font-size:12px">Ask me anything about inventory, sales, stock, or predictions</small></div>
            </div>
            <div>
              <button class="btn btn-sm btn-glass me-2" onclick="clearChat()" title="Clear chat"><i class="fas fa-eraser"></i></button>
              <span id="botStatus" style="font-size:11px;color:var(--text-muted)"><i class="fas fa-circle text-success" style="font-size:8px"></i> Online</span>
            </div>
          </div>
          <div class="chat-container" id="chatContainer" style="height:320px;overflow-y:auto;background:var(--surface);border-radius:12px;padding:16px;margin-bottom:12px">
            <div class="chat-msg bot">
              <div style="width:30px;height:30px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:13px;color:#fff;flex-shrink:0"><i class="fas fa-robot"></i></div>
              <div class="bubble">Hello! I'm your AI assistant. Ask me about stock, sales, products, or predictions!</div>
            </div>
          </div>
          <div class="input-group">
            <input type="text" id="chatInput" class="form-control" placeholder="Ask AI anything..." onkeydown="if(event.key==='Enter')sendChatMessage()" style="font-size:14px">
            <button class="btn btn-primary" onclick="sendChatMessage()" id="sendBtn"><i class="fas fa-paper-plane"></i></button>
          </div>
        </div>
      </div>
    </div>
  </div>

  <%-- Stock Analysis Result --%>
  <div class="glass-card animate-fade stagger-8">
    <div class="glass-card-body" id="stockAnalysisResult">
      <h5 style="font-size:15px;font-weight:600;margin-bottom:16px"><i class="fas fa-chart-pie me-2 text-info"></i>Stock Movement Analysis</h5>
      <div class="row g-3">
        <div class="col-md-4 text-center">
          <div style="font-size:36px;font-weight:800;color:var(--success)">0</div>
          <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Fast Moving</div>
        </div>
        <div class="col-md-4 text-center">
          <div style="font-size:36px;font-weight:800;color:var(--warning)">0</div>
          <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Slow Moving</div>
        </div>
        <div class="col-md-4 text-center">
          <div style="font-size:36px;font-weight:800;color:var(--danger)">0</div>
          <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Dead Stock</div>
        </div>
      </div>
      <div class="text-center mt-3">
        <button class="btn btn-primary" onclick="analyzeStockMovement()"><i class="fas fa-play me-2"></i>Run Full Analysis</button>
      </div>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>const CTX = '${pageContext.request.contextPath}';</script>
<script src="${pageContext.request.contextPath}/js/main.js"></script>
<script src="${pageContext.request.contextPath}/js/ai-dashboard.js"></script>
<script src="${pageContext.request.contextPath}/js/report.js"></script>
</body>
</html>
