# Smart IMS - Screenshot Guide

## Required Screenshots for Documentation

### 1. Login Page
**File**: `screenshots/login.png`
**Description**: The login page with dark glassmorphism theme, animated particles, and login form.
**Steps**:
1. Start all services (Tomcat, MySQL, Flask)
2. Navigate to `http://localhost:8085/smart-ims/`
3. Capture the full page showing:
   - Smart IMS branding/logo
   - Username and password fields
   - Sign In button
   - Background animation

### 2. Dashboard Page
**File**: `screenshots/dashboard.png`
**Description**: Main dashboard with statistics cards, charts, and alerts.
**Steps**:
1. Login as admin/admin123
2. Navigate to Dashboard
3. Capture showing:
   - 4 statistics cards (Revenue, Sales, Products, Users)
   - Weekly Revenue chart (bar)
   - Category Distribution chart (pie/doughnut)
   - Recent Alerts panel
   - Low Stock Items panel

### 3. Products Page
**File**: `screenshots/products.png`
**Description**: Product listing with search functionality.
**Steps**:
1. Login → Click Products in sidebar
2. Capture showing:
   - Product table with columns (ID, Name, Category, Price, Stock, Status)
   - Search bar
   - Add Product button

### 4. Add Product Form
**File**: `screenshots/product-form.png`
**Description**: Product creation/editing form.
**Steps**:
1. Login → Products → Click "Add Product"
2. Capture showing:
   - Form fields (Name, Category, Description, Barcode, SKU, Price, Cost, Image)
   - Save button

### 5. Sales Page
**File**: `screenshots/sales.png`
**Description**: Sales listing page.
**Steps**:
1. Login → Click Sales in sidebar
2. Capture showing:
   - Sales table with invoice numbers, customers, totals
   - New Sale button

### 6. New Sale Form
**File**: `screenshots/sale-form.png`
**Description**: Sale creation form with dynamic items.
**Steps**:
1. Login → Sales → Click "New Sale"
2. Capture showing:
   - Customer information fields
   - Product selector with dynamic item rows
   - Discount and tax fields
   - Grand total calculation

### 7. Inventory Page
**File**: `screenshots/inventory.png`
**Description**: Inventory management with filter tabs.
**Steps**:
1. Login → Click Inventory in sidebar
2. Capture showing:
   - Filter tabs (All, Low Stock, Overstock, Expiring)
   - Inventory table with quantities and expiry dates

### 8. Categories Page
**File**: `screenshots/categories.png`
**Description**: Category management page.
**Steps**:
1. Login → Click Categories in sidebar
2. Capture showing:
   - Category list
   - Add category form

### 9. Users Page (Admin)
**File**: `screenshots/users.png`
**Description**: User management page (admin only).
**Steps**:
1. Login as admin → Click Users in sidebar
2. Capture showing:
   - User list with roles and statuses
   - Add User button

### 10. Reports Page
**File**: `screenshots/reports.png`
**Description**: Reports and analytics page.
**Steps**:
1. Login → Click Reports in sidebar
2. Capture showing:
   - Report types (Daily, Weekly, Monthly)
   - Data tables

### 11. AI Dashboard
**File**: `screenshots/ai-dashboard.png`
**Description**: AI-powered predictions and insights.
**Steps**:
1. Login → Click AI Dashboard in sidebar
2. Capture showing:
   - Restock predictions with confidence scores
   - Trend analysis
   - Stock classification (fast/slow/dead)
   - AI Chatbot interface

### 12. Predictions Page
**File**: `screenshots/predictions.png`
**Description**: Historical AI predictions.
**Steps**:
1. Login → Click AI Dashboard → View Predictions
2. Capture showing prediction history table

### 13. Alerts Page
**File**: `screenshots/alerts.png`
**Description**: System alerts with severity badges.
**Steps**:
1. Login → Click Alerts in sidebar
2. Capture showing:
   - Alert list with severity indicators (critical/warning/info)
   - Mark All Read button

### 14. Notifications Page
**File**: `screenshots/notifications.png`
**Description**: User notifications.
**Steps**:
1. Login → Click Notifications in sidebar
2. Capture showing notification items

### 15. Settings Page
**File**: `screenshots/settings.png`
**Description**: Profile and password settings.
**Steps**:
1. Login → Click Settings in sidebar
2. Capture showing:
   - Profile update form
   - Password change form

### 16. Analytics Page
**File**: `screenshots/analytics.png`
**Description**: Data analytics view.
**Steps**:
1. Login → Click Analytics in sidebar
2. Capture showing analytics visualizations

### 17. Sidebar Navigation
**File**: `screenshots/sidebar.png`
**Description**: Expanded sidebar showing all navigation options.
**Steps**:
1. Login → Capture the sidebar while on any page
2. Show all navigation items with icons

### 18. Mobile Responsive View
**File**: `screenshots/mobile.png`
**Description**: Responsive layout on mobile/small screen.
**Steps**:
1. Login → Open browser DevTools (F12)
2. Toggle device toolbar (Ctrl+Shift+M)
3. Select a mobile device (e.g., iPhone 12)
4. Capture showing responsive layout and collapsed sidebar

### 19. Error Page
**File**: `screenshots/error.png`
**Description**: Custom error page.
**Steps**:
1. Navigate to a non-existent page: `http://localhost:8085/smart-ims/nonexistent`
2. Capture the 404 error page

### 20. Chatbot Interaction
**File**: `screenshots/chatbot.png`
**Description**: AI chatbot conversation.
**Steps**:
1. Login → AI Dashboard
2. Type a message like "Show me low stock products"
3. Capture showing the conversation

---

## Screenshot Specifications

| Property | Value |
|----------|-------|
| Resolution | 1920×1080 (full screen) |
| Format | PNG |
| Browser | Google Chrome (incognito) |
| Theme | Dark mode (default) |
| OS Theme | Windows 11 dark mode |

## Screenshot Numbering Convention

```
screenshots/
├── 01-login.png
├── 02-dashboard.png
├── 03-products.png
├── 04-product-form.png
├── 05-sales.png
├── 06-sale-form.png
├── 07-inventory.png
├── 08-categories.png
├── 09-users.png
├── 10-reports.png
├── 11-ai-dashboard.png
├── 12-predictions.png
├── 13-alerts.png
├── 14-notifications.png
├── 15-settings.png
├── 16-analytics.png
├── 17-sidebar.png
├── 18-mobile.png
├── 19-error.png
├── 20-chatbot.png
```

## Tools for Capturing Screenshots

1. **Snipping Tool** (Windows): `Win+Shift+S`
2. **Chrome DevTools**: Full-page screenshot via `Ctrl+Shift+P` → "Capture full size screenshot"
3. **ShareX**: Open-source screenshot tool with scrolling capture
4. **LightShot**: Quick screenshot editor
5. **Greenshot**: Enterprise screenshot tool

## Labeling Guidelines

Add numbered labels/annotations to screenshots:
- Use red circles/arrows to highlight key elements
- Add captions explaining what each section does
- Keep annotations consistent (same color, font, size)
- Use callout boxes for important features
