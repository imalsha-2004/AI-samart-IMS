# Smart IMS - User Manual

## 1. Introduction

Smart IMS (Inventory Management System) is an AI-powered web application for managing products, sales, inventory, and generating intelligent business insights. This manual covers all user-facing features.

**Application URL**: `http://localhost:8085/smart-ims/`
**AI API**: `http://localhost:5000/`

---

## 2. Getting Started

### 2.1 Login

1. Open your browser and navigate to `http://localhost:8085/smart-ims/`
2. You will see the **Login Page** with a modern dark glassmorphism design
3. Enter your credentials:

| User | Username | Password | Role |
|------|----------|----------|------|
| Admin | admin | admin123 | Administrator |
| Staff 1 | staff1 | staff1 | Staff |
| Staff 2 | staff2 | staff2 | Staff |

4. Click **Sign In** or press Enter
5. On successful login, you are redirected to the **Dashboard**

### 2.2 Navigation

The left sidebar provides navigation to all sections:

```
Dashboard      - Overview with stats, charts, alerts
Products       - Manage product catalog
Sales          - Process and view sales
Inventory      - Stock management
Categories     - Product categories
Reports        - Sales and inventory reports
Analytics      - Data analytics view
AI Dashboard   - AI-powered predictions & insights
Users          - User management (admin only)
Alerts         - System alerts
Notifications  - User notifications
Settings       - Profile & password settings
```

**Tip**: Click the hamburger menu icon (top-left) or use the toggle button to collapse/expand the sidebar.

### 2.3 Theme Toggle

Click the moon/sun icon in the top-right header to switch between **dark mode** and **light mode**.

---

## 3. Dashboard

The Dashboard is the home page showing a real-time business overview.

### 3.1 Statistics Cards

Four cards display key metrics:
- **Total Revenue** — Cumulative sales revenue
- **Total Sales** — Number of transactions
- **Products** — Active product count
- **Active Users** — Registered staff count

Numbers animate when the page loads (counting up effect). The percentage changes show comparison with the previous month.

### 3.2 Charts

- **Weekly Revenue Chart** — Bar/line chart showing daily revenue for the current week
- **Category Distribution** — Pie/doughnut chart showing product distribution across categories

Charts are interactive — hover over data points for details.

### 3.3 Recent Alerts

The bottom-left panel shows the 5 most recent alerts with severity indicators:
- **Critical** (red) — Immediate attention required
- **Warning** (yellow) — Monitor closely
- **Info** (blue) — Informational

Click **"View All"** to see the full alerts page.

### 3.4 Low Stock Items

The bottom-right panel shows products with critically low stock levels (below minimum threshold).

---

## 4. Product Management

### 4.1 Viewing Products

1. Click **Products** in the sidebar
2. All products are displayed in a table with: ID, Name, Category, Price, Cost, Stock, Status
3. Use the **Search** bar to filter products by name
4. Click column headers to sort

### 4.2 Adding a Product

1. Click **"Add Product"** button
2. Fill in the form:
   - **Name** (required) — Product name
   - **Category** (required) — Select from dropdown
   - **Description** — Optional details
   - **Barcode** — Unique barcode (optional)
   - **SKU** — Stock keeping unit (optional)
   - **Unit Price** (required) — Selling price
   - **Cost Price** (required) — Purchase cost
   - **Reorder Level** — Minimum stock threshold
   - **Image** — Upload product image (JPG, PNG, GIF)
3. Click **Save Product**

### 4.3 Editing a Product

1. Find the product in the list
2. Click the **Edit** (pencil) icon
3. Modify the fields
4. Click **Update Product**

### 4.4 Deleting a Product

1. Click the **Delete** (trash) icon
2. Confirm deletion
3. The product is soft-deleted (status set to inactive)

### 4.5 Barcode Lookup

Use the barcode search field to quickly find a product by scanning or typing its barcode.

---

## 5. Sales Processing

### 5.1 Viewing Sales

1. Click **Sales** in the sidebar
2. The sales list shows: Invoice #, Customer, Date, Total, Grand Total, Payment Method

### 5.2 Creating a Sale

1. Click **"New Sale"** or navigate to `sales?action=new`
2. **Customer Information** (optional):
   - Name, Email, Phone
3. **Add Items**:
   - Select a product from the dropdown (auto-fills price)
   - Enter quantity
   - Click **"Add Item"**
   - Repeat for multiple items
   - Items appear in the table with subtotal
4. **Discount & Tax**: Enter discount amount and tax amount
5. **Payment Method**: Select Cash, Card, or Online
6. Click **"Complete Sale"**
7. On success, you are redirected to the sale details page

### 5.3 Viewing Sale Details

Click any sale row to view:
- All sale line items
- Customer details
- Payment information
- Invoice number

### 5.4 Exporting Sales

Click the **Export** button to generate an HTML sales report.

---

## 6. Inventory Management

### 6.1 Viewing Inventory

1. Click **Inventory** in the sidebar
2. The table shows: Product, Quantity, Min Qty, Max Qty, Expiry Date, Batch, Location

### 6.2 Filter Tabs

- **All** — Every inventory item
- **Low Stock** — Items below minimum quantity (highlighted in red)
- **Overstock** — Items above maximum quantity
- **Expiring** — Items expiring within 30 days (highlighted in orange)

### 6.3 Adding Stock

1. Click **"Add Stock"** button
2. Select a product
3. Enter quantity to add
4. Enter batch number (optional)
5. Click **Save**

### 6.4 Updating Stock

Click the **Edit** icon on any inventory item to manually set the quantity.

---

## 7. Category Management

1. Click **Categories** in the sidebar
2. View existing categories in a table
3. **Add**: Enter name and description, click Add
4. **Delete**: Click the delete icon (products referencing the category prevent deletion)

---

## 8. Reports

1. Click **Reports** in the sidebar
2. View pre-generated reports:
   - **Daily Sales Summary** — Today's sales data
   - **Weekly Report** — Current week performance
   - **Monthly Report** — Current month analysis
3. Export reports as HTML for printing

---

## 9. AI Features

### 9.1 AI Dashboard

1. Click **AI Dashboard** in the sidebar
2. View:
   - **Restock Predictions** — Recommended restock quantities per product with confidence scores
   - **Trend Analysis** — Upward/downward sales trends
   - **Stock Classification** — Fast-moving, slow-moving, and dead stock
   - **Price Optimization** — Suggested pricing strategies

### 9.2 AI Chatbot

1. Navigate to the AI Dashboard
2. Find the chat interface
3. Type questions like:
   - "Show me low stock products"
   - "What are the sales trends?"
   - "Predict restock for product 1"
   - "Analyze my stock"
   - "Which products are fast moving?"
   - "Generate alerts"
   - "Show me the dashboard summary"

### 9.3 Predictions Page

View historical and current AI predictions for all products, including:
- Restock recommendations
- Confidence scores
- Days remaining estimates

---

## 10. Alerts

1. Click **Alerts** in the sidebar
2. View all system-generated alerts with severity badges
3. **Mark as Read**: Click the check icon on individual alerts
4. **Mark All Read**: Click the button to dismiss all alerts
5. Alerts are generated for: Low Stock, Overstock, Expiring Products, Sales Drops

---

## 11. Notifications

1. Click **Notifications** in the sidebar
2. View system notifications (e.g., sale confirmations, account updates)
3. **Mark as Read**: Click the check icon
4. **Mark All Read**: Click the button at the top

---

## 12. Settings

### 12.1 Profile Settings

1. Click **Settings** in the sidebar
2. Update your:
   - Full Name
   - Email
   - Phone Number
3. Click **Update Profile**

### 12.2 Password Change

1. Go to Settings
2. Enter:
   - Current Password
   - New Password (min 8 chars, must contain uppercase, lowercase, digit, special char)
3. Click **Change Password**

---

## 13. Logout

Click the **Logout** button (top-right header) to end your session. You will be redirected to the login page.

---

## 14. Troubleshooting

| Issue | Solution |
|-------|----------|
| Page not loading | Ensure Tomcat is running on port 8085 |
| Login failed | Check caps lock, verify credentials |
| AI features not working | Ensure Flask API is running on port 5000 |
| Slow performance | Check database connection, restart services |
| Image not uploading | Check file size (< 5MB) and format (JPG/PNG/GIF) |

---

## 15. Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| Enter (on login) | Submit login form |
| Escape | Close modals |
| Click outside modal | Close modal |

---

## 16. Browser Support

- Google Chrome 90+
- Mozilla Firefox 88+
- Microsoft Edge 90+
- Safari 14+
- Opera 76+
