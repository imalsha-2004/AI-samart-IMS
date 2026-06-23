<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Sales> sales = (List<Sales>) request.getAttribute("sales"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Sales History - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title">Sales History</h1><p class="text-white-50">View and manage sales transactions</p></div>
            <div class="d-flex gap-2">
                <a href="sales?action=export" class="btn btn-glass"><i class="fas fa-file-export me-2"></i>Export</a>
                <a href="sales?action=new" class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;"><i class="fas fa-plus me-2"></i>New Sale</a>
            </div>
        </div>

        <div class="glass-card p-4">
            <div class="table-responsive">
                <table class="table table-dark table-hover align-middle">
                    <thead><tr><th>Invoice</th><th>Customer</th><th>Date</th><th>Items</th><th>Total</th><th>Discount</th><th>Grand Total</th><th>Payment</th><th>Actions</th></tr></thead>
                    <tbody>
                        <% if (sales != null) for (Sales s : sales) { %>
                        <tr>
                            <td><span class="badge bg-secondary"><%= s.getInvoiceNumber() %></span></td>
                            <td><%= s.getCustomerName() != null ? s.getCustomerName() : "Walk-in" %></td>
                            <td><%= s.getSaleDate() %></td>
                            <td><a href="sales?action=view&id=<%= s.getSaleId() %>" class="btn btn-sm btn-glass">View</a></td>
                            <td>$<%= String.format("%.2f", s.getTotalAmount()) %></td>
                            <td>$<%= String.format("%.2f", s.getDiscount()) %></td>
                            <td class="fw-bold text-success">$<%= String.format("%.2f", s.getGrandTotal()) %></td>
                            <td><span class="badge bg-<%= s.getPaymentMethod().equals("cash") ? "success" : s.getPaymentMethod().equals("card") ? "info" : "warning" %>"><%= s.getPaymentMethod() %></span></td>
                            <td><a href="sales?action=view&id=<%= s.getSaleId() %>" class="btn btn-sm btn-glass"><i class="fas fa-eye"></i></a></td>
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
