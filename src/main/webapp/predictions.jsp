<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<AIPrediction> predictions = (List<AIPrediction>) request.getAttribute("predictions");
   String successMsg = (String) request.getAttribute("success"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Predictions - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title"><i class="fas fa-brain me-2 text-purple"></i>AI Predictions</h1><p class="text-white-50">Machine learning powered predictions and analytics</p></div>
            <a href="ai?action=generate-predictions" class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;"><i class="fas fa-sync-alt me-2"></i>Generate Predictions</a>
        </div>
        <% if (successMsg != null) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle me-2"></i><%= successMsg %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <% } %>

        <div class="row g-3 mb-4">
            <div class="col-md-4"><div class="glass-card p-4 text-center"><h2 class="text-primary fw-bold"><%= predictions != null ? predictions.size() : 0 %></h2><small class="text-white-50">Total Predictions</small></div></div>
            <div class="col-md-4"><div class="glass-card p-4 text-center">
                <h2 class="text-success fw-bold"><%= predictions != null ? predictions.stream().filter(p -> "restock".equals(p.getPredictionType())).count() : 0 %></h2>
                <small class="text-white-50">Restock Predictions</small>
            </div></div>
            <div class="col-md-4"><div class="glass-card p-4 text-center">
                <h2 class="text-info fw-bold"><%= predictions != null ? predictions.stream().filter(p -> "trend".equals(p.getPredictionType())).count() : 0 %></h2>
                <small class="text-white-50">Trend Analysis</small>
            </div></div>
        </div>

        <div class="glass-card p-4">
            <div class="table-responsive">
                <table class="table table-dark table-hover align-middle">
                    <thead><tr><th>Product</th><th>Type</th><th>Value</th><th>Confidence</th><th>Days Left</th><th>Restock Qty</th><th>Analysis</th><th>Date</th></tr></thead>
                    <tbody>
                        <% if (predictions != null) for (AIPrediction p : predictions) { %>
                        <tr>
                            <td class="fw-semibold"><%= p.getProductName() %></td>
                            <td><span class="badge bg-<%= p.getPredictionType().equals("restock") ? "warning" : p.getPredictionType().equals("trend") ? "info" : "success" %>"><%= p.getPredictionType() %></span></td>
                            <td><%= String.format("%.2f", p.getPredictedValue()) %></td>
                            <td><%= String.format("%.0f", p.getConfidenceScore() * 100) %>%</td>
                            <td><%= p.getDaysRemaining() != null ? p.getDaysRemaining() + " days" : "N/A" %></td>
                            <td><%= p.getRecommendedQty() != null ? p.getRecommendedQty() + " units" : "N/A" %></td>
                            <td><small><%= p.getAnalysisResult() != null ? p.getAnalysisResult() : "" %></small></td>
                            <td><small><%= p.getPredictionDate() %></small></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
