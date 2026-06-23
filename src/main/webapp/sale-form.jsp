<%@ page import="java.util.*, com.smartims.model.*" %>
<% User user = (User) session.getAttribute("user"); if (user == null) { response.sendRedirect("login"); return; }
   List<Product> products = (List<Product>) request.getAttribute("products"); %>
<!DOCTYPE html>
<html lang="en" data-bs-theme="dark">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>New Sale - Smart IMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
    <style>
        .barcode-scanner-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.9); z-index: 9999; display: none; justify-content: center; align-items: center; }
        .barcode-scanner-overlay.active { display: flex; }
        #interactive { width: 100%; max-width: 500px; }
    </style>
</head>
<body>
    <%@ include file="sidebar.jsp" %>
    <div class="main-content">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div><h1 class="page-title">New Sale</h1><p class="text-white-50">Create a new sales transaction</p></div>
            <div class="d-flex gap-2">
                <button class="btn btn-glass" onclick="document.getElementById('barcodeScanner').classList.add('active')"><i class="fas fa-camera me-2"></i>Scan Barcode</button>
                <button class="btn btn-glass" onclick="startVoiceInput()"><i class="fas fa-microphone me-2"></i>Voice Search</button>
            </div>
        </div>

        <% String error = (String) request.getAttribute("error"); if (error != null) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-circle me-2"></i><%= error %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
        <% } %>

        <form action="sales" method="POST" id="saleForm">
            <input type="hidden" name="action" value="create">

            <div class="row g-3 mb-4">
                <div class="col-md-4">
                    <div class="glass-card p-3">
                        <label class="form-label text-white-50">Customer Name</label>
                        <input type="text" name="customerName" class="form-control" placeholder="Walk-in Customer">
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="glass-card p-3">
                        <label class="form-label text-white-50">Customer Email</label>
                        <input type="email" name="customerEmail" class="form-control" placeholder="customer@email.com">
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="glass-card p-3">
                        <label class="form-label text-white-50">Payment Method</label>
                        <select name="paymentMethod" class="form-control">
                            <option value="cash">Cash</option><option value="card">Card</option><option value="online">Online</option>
                        </select>
                    </div>
                </div>
            </div>

            <div class="glass-card p-4 mb-4">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h5 class="text-white fw-semibold mb-0"><i class="fas fa-shopping-basket me-2 text-primary"></i>Order Items</h5>
                    <div class="d-flex gap-2">
                        <select id="productSelect" class="form-control" style="width:250px;">
                            <option value="">Select product...</option>
                            <% if (products != null) for (Product p : products) { %>
                            <option value="<%= p.getProductId() %>" data-price="<%= p.getUnitPrice() %>" data-name="<%= p.getName() %>"><%= p.getName() %> - $<%= String.format("%.2f", p.getUnitPrice()) %></option>
                            <% } %>
                        </select>
                        <button type="button" class="btn btn-primary" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:10px;" onclick="addItem()">Add Item</button>
                    </div>
                </div>

                <div class="table-responsive">
                    <table class="table table-dark table-hover align-middle" id="itemsTable">
                        <thead><tr><th>Product</th><th>Price</th><th>Quantity</th><th>Total</th><th>Action</th></tr></thead>
                        <tbody id="itemsBody"></tbody>
                    </table>
                </div>

                <div class="row mt-3">
                    <div class="col-md-4 ms-auto">
                        <div class="d-flex justify-content-between mb-2"><span class="text-white-50">Subtotal:</span><span class="text-white fw-bold" id="subtotal">$0.00</span></div>
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-white-50">Discount:</span>
                            <input type="number" name="discount" id="discount" class="form-control form-control-sm" style="width:120px;" value="0" step="0.01" onchange="calcTotals()">
                        </div>
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-white-50">Tax (8%):</span>
                            <input type="number" name="tax" id="tax" class="form-control form-control-sm" style="width:120px;" value="0" step="0.01" readonly>
                        </div>
                        <hr style="border-color:rgba(255,255,255,0.1);">
                        <div class="d-flex justify-content-between"><span class="text-white fw-bold fs-5">Grand Total:</span><span class="text-success fw-bold fs-5" id="grandTotal">$0.00</span></div>
                        <input type="hidden" name="grandTotal" id="grandTotalInput">
                    </div>
                </div>
            </div>

            <div class="text-end">
                <a href="sales" class="btn btn-glass me-2">Cancel</a>
                <button type="submit" class="btn btn-primary btn-lg" style="background:linear-gradient(135deg,#667eea,#764ba2);border:none;border-radius:12px;padding:12px 40px;">
                    <i class="fas fa-check me-2"></i>Complete Sale
                </button>
            </div>
        </form>
    </div>

    <!-- Barcode Scanner Overlay -->
    <div class="barcode-scanner-overlay" id="barcodeScanner">
        <div class="text-center">
            <video id="scannerPreview" style="max-width:500px;border-radius:12px;"></video>
            <div class="mt-3"><button class="btn btn-danger" onclick="closeScanner()"><i class="fas fa-times me-2"></i>Close Scanner</button></div>
            <div class="mt-2"><input type="text" id="manualBarcode" class="form-control" style="max-width:300px;margin:auto;" placeholder="Or enter barcode manually" onchange="lookupBarcode(this.value)"></div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/main.js"></script>
    <script src="https://unpkg.com/@ericblade/quagga2/dist/quagga.min.js"></script>
    <script>
        let items = [];

        function addItem() {
            const select = document.getElementById('productSelect');
            if (!select.value) return;
            const id = parseInt(select.value);
            const name = select.options[select.selectedIndex].dataset.name;
            const price = parseFloat(select.options[select.selectedIndex].dataset.price);

            const existing = items.find(i => i.productId === id);
            if (existing) { existing.quantity++; }
            else { items.push({ productId: id, name, price, quantity: 1 }); }
            renderItems();
            select.value = '';
        }

        function removeItem(index) {
            items.splice(index, 1);
            renderItems();
        }

        function renderItems() {
            const tbody = document.getElementById('itemsBody');
            tbody.innerHTML = '';
            items.forEach((item, i) => {
                const tr = document.createElement('tr');
                tr.innerHTML =
                    '<td class="fw-semibold">' + item.name + '</td>' +
                    '<td>$' + item.price.toFixed(2) + '</td>' +
                    '<td><input type="number" name="quantity[]" value="' + item.quantity + '" min="1" class="form-control form-control-sm" style="width:80px;" onchange="updateQty(' + i + ',this.value)"></td>' +
                    '<td>$' + (item.price * item.quantity).toFixed(2) + '</td>' +
                    '<td><button type="button" class="btn btn-sm btn-glass" onclick="removeItem(' + i + ')"><i class="fas fa-times text-danger"></i></button></td>' +
                    '<input type="hidden" name="productId[]" value="' + item.productId + '">' +
                    '<input type="hidden" name="price[]" value="' + item.price + '">';
                tbody.appendChild(tr);
            });
            calcTotals();
        }

        function updateQty(index, val) {
            items[index].quantity = parseInt(val) || 1;
            renderItems();
        }

        function calcTotals() {
            const subtotal = items.reduce((sum, i) => sum + i.price * i.quantity, 0);
            const discount = parseFloat(document.getElementById('discount').value) || 0;
            const taxable = subtotal - discount;
            const tax = taxable * 0.08;
            const grand = taxable + tax;

            document.getElementById('subtotal').textContent = '$' + subtotal.toFixed(2);
            document.getElementById('tax').value = tax.toFixed(2);
            document.getElementById('grandTotal').textContent = '$' + grand.toFixed(2);
            document.getElementById('grandTotalInput').value = grand.toFixed(2);
        }

        function lookupBarcode(barcode) {
            if (!barcode) return;
            fetch('products?action=barcode&barcode=' + barcode)
                .then(r => r.json())
                .then(data => {
                    if (data.found) {
                        const opt = document.querySelector(`#productSelect option[value="${data.id}"]`);
                        if (opt) { document.getElementById('productSelect').value = data.id; addItem(); }
                        closeScanner();
                    } else { alert('Product not found for barcode: ' + barcode); }
                });
        }

        function closeScanner() {
            document.getElementById('barcodeScanner').classList.remove('active');
            document.getElementById('manualBarcode').value = '';
        }

        function startVoiceInput() {
            if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
                alert('Voice search not supported in this browser. Please use Chrome.');
                return;
            }
            const recognition = new (window.SpeechRecognition || window.webkitSpeechRecognition)();
            recognition.lang = 'en-US';
            recognition.start();
            recognition.onresult = function(e) {
                const transcript = e.results[0][0].transcript;
                document.getElementById('productSelect').value = '';
                // Search products by voice
                fetch('products?action=search&q=' + encodeURIComponent(transcript))
                    .then(r => r.text())
                    .then(html => { /* could update table */ });
                alert('Voice input: ' + transcript);
            };
        }

        document.getElementById('saleForm').addEventListener('submit', function() {
            if (items.length === 0) { alert('Please add at least one item.'); return false; }
        });
    </script>
</body>
</html>
