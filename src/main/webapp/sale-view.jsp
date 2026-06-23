<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   Sales sale = (Sales) request.getAttribute("sale"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Invoice - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <style>
        @media print {
            .sidebar, .main-content .d-flex:first-child, .no-print { display: none !important; }
            .main-content { margin-left: 0 !important; }
            .invoice-card { box-shadow: none !important; background: white !important; color: #333 !important; }
            .invoice-card * { color: #333 !important; }
        }
    </style>
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <% if (sale != null) { %>
        <div class="d-flex justify-content-between align-items-center mb-4 no-print">
            <div><h1 class="page-title">Invoice #<%= sale.getInvoiceNumber() %></h1></div>
            <div class="d-flex gap-2">
                <button class="btn btn-glass" onclick="window.print()"><i class="fas fa-print me-2"></i>Print</button>
                <a href="sales" class="btn btn-glass"><i class="fas fa-arrow-left me-2"></i>Back</a>
            </div>
        </div>

        <div class="glass-card p-5 invoice-card">
            <div class="row mb-4">
                <div class="col-6"><h2 class="text-white fw-bold">INVOICE</h2></div>
                <div class="col-6 text-end"><h5 class="text-white-50">#<%= sale.getInvoiceNumber() %></h5></div>
            </div>

            <div class="row mb-4">
                <div class="col-6">
                    <small class="text-white-50">Customer Details</small>
                    <p class="text-white fw-semibold mb-1"><%= sale.getCustomerName() != null ? sale.getCustomerName() : "Walk-in Customer" %></p>
                    <p class="text-white-50 mb-0"><%= sale.getCustomerEmail() != null ? sale.getCustomerEmail() : "" %></p>
                </div>
                <div class="col-6 text-end">
                    <small class="text-white-50">Invoice Date</small>
                    <p class="text-white fw-semibold"><%= sale.getSaleDate() %></p>
                    <small class="text-white-50">Payment Method</small>
                    <p class="text-white"><%= sale.getPaymentMethod().toUpperCase() %></p>
                </div>
            </div>

            <table class="table table-dark table-hover">
                <thead><tr><th>Item</th><th>Price</th><th>Qty</th><th>Total</th></tr></thead>
                <tbody>
                    <% if (sale.getItems() != null) for (SalesItem item : sale.getItems()) { %>
                    <tr><td><%= item.getProductName() %></td><td>$<%= String.format("%.2f", item.getUnitPrice()) %></td><td><%= item.getQuantity() %></td><td>$<%= String.format("%.2f", item.getTotalPrice()) %></td></tr>
                    <% } %>
                </tbody>
            </table>

            <div class="row justify-content-end mt-3">
                <div class="col-4">
                    <div class="d-flex justify-content-between mb-1"><span class="text-white-50">Subtotal:</span><span class="text-white">$<%= String.format("%.2f", sale.getTotalAmount()) %></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-white-50">Discount:</span><span class="text-white">-$<%= String.format("%.2f", sale.getDiscount()) %></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-white-50">Tax:</span><span class="text-white">$<%= String.format("%.2f", sale.getTax()) %></span></div>
                    <hr style="border-color:rgba(255,255,255,0.2);">
                    <div class="d-flex justify-content-between"><span class="text-white fw-bold fs-5">Total:</span><span class="text-success fw-bold fs-5">$<%= String.format("%.2f", sale.getGrandTotal()) %></span></div>
                </div>
            </div>

            <div class="text-center mt-5 pt-3 border-top border-secondary">
                <small class="text-white-50">Thank you for your business! | Smart Inventory Management System</small>
            </div>
        </div>
        <% } else { %>
        <div class="text-center py-5"><i class="fas fa-exclamation-circle text-white-50" style="font-size:48px;"></i><p class="text-white-50 mt-3">Sale not found.</p></div>
        <% } %>
    </div>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
