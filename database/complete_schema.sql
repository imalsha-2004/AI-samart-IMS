-- ==============================================================
-- SMART INVENTORY MANAGEMENT SYSTEM
-- Complete MySQL Database Schema for MySQL 8
-- ==============================================================
-- This script creates the entire database with:
--   - 12 tables with full relationships
--   - Foreign keys with CASCADE rules
--   - Composite and single-column indexes
--   - CHECK constraints and DEFAULT values
--   - 63 realistic supermarket products
--   - 1200+ auto-generated sales records
--   - Stored procedures for data generation
--   - Triggers for automatic stock updates
--   - Audit logging trigger
--   - Backup templates
-- ==============================================================

-- ==============================================================
-- SECTION 1: DATABASE CREATION
-- ==============================================================

CREATE DATABASE IF NOT EXISTS smart_ims
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE smart_ims;

-- ==============================================================
-- SECTION 2: TABLE CREATIONS WITH CONSTRAINTS
-- ==============================================================

-- -------------------------------------------------------------
-- TABLE: users
-- Stores system user accounts with role-based access.
-- Password field stores SHA-256 hashed values (64 chars hex).
-- -------------------------------------------------------------
CREATE TABLE users (
    user_id         INT             AUTO_INCREMENT PRIMARY KEY,
    username        VARCHAR(50)     NOT NULL,
    password        VARCHAR(64)     NOT NULL,
    full_name       VARCHAR(100)    NOT NULL,
    email           VARCHAR(100)    NOT NULL,
    phone           VARCHAR(20)     DEFAULT NULL,
    role            ENUM('admin', 'staff') NOT NULL DEFAULT 'staff',
    status          ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    last_login      TIMESTAMP       NULL DEFAULT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT chk_users_phone CHECK (phone IS NULL OR phone REGEXP '^[0-9]{10,15}$'),
    CONSTRAINT chk_users_name CHECK (full_name <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: categories
 -- Product categories / departments in the supermarket.
-- -------------------------------------------------------------
CREATE TABLE categories (
    category_id     INT             AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    description     TEXT            DEFAULT NULL,
    status          ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_categories_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: products
-- Main product catalogue. Each product belongs to one category.
-- Barcode is unique to allow scanner lookup.
-- SKU is an internal stock-keeping unit identifier.
-- -------------------------------------------------------------
CREATE TABLE products (
    product_id      INT             AUTO_INCREMENT PRIMARY KEY,
    category_id     INT             NOT NULL,
    name            VARCHAR(200)    NOT NULL,
    description     TEXT            DEFAULT NULL,
    barcode         VARCHAR(100)    DEFAULT NULL,
    sku             VARCHAR(100)    DEFAULT NULL,
    unit_price      DECIMAL(10,2)   NOT NULL,
    cost_price      DECIMAL(10,2)   NOT NULL,
    reorder_level   INT             NOT NULL DEFAULT 10,
    image_url       VARCHAR(255)    DEFAULT NULL,
    status          ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Unique constraints
    CONSTRAINT uq_products_barcode UNIQUE (barcode),
    CONSTRAINT uq_products_sku UNIQUE (sku),

    -- Check constraints
    CONSTRAINT chk_products_price CHECK (unit_price > 0),
    CONSTRAINT chk_products_cost CHECK (cost_price > 0),
    CONSTRAINT chk_products_reorder CHECK (reorder_level >= 0),
    CONSTRAINT chk_products_name CHECK (name <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: inventory
-- One-to-one with products. Tracks current stock levels,
-- expiry dates, batch numbers and warehouse location.
-- Uses ON DUPLICATE KEY UPDATE pattern for stock adjustments.
-- -------------------------------------------------------------
CREATE TABLE inventory (
    inventory_id    INT             AUTO_INCREMENT PRIMARY KEY,
    product_id      INT             NOT NULL,
    quantity        INT             NOT NULL DEFAULT 0,
    min_quantity    INT             NOT NULL DEFAULT 10,
    max_quantity    INT             NOT NULL DEFAULT 500,
    reorder_qty     INT             NOT NULL DEFAULT 0,
    expiry_date     DATE            DEFAULT NULL,
    batch_number    VARCHAR(100)    DEFAULT NULL,
    location        VARCHAR(100)    DEFAULT NULL,
    last_updated    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign key: one product → one inventory record
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Unique: enforce one-to-one
    CONSTRAINT uq_inventory_product UNIQUE (product_id),

    -- Check constraints
    CONSTRAINT chk_inventory_qty CHECK (quantity >= 0),
    CONSTRAINT chk_inventory_min CHECK (min_quantity >= 0),
    CONSTRAINT chk_inventory_max CHECK (max_quantity >= min_quantity),
    CONSTRAINT chk_inventory_reorder CHECK (reorder_qty >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: sales
-- Sales transaction header. Records the customer, totals,
-- tax, discount, and payment method.
-- Invoice number is generated from timestamp.
-- -------------------------------------------------------------
CREATE TABLE sales (
    sale_id         INT             AUTO_INCREMENT PRIMARY KEY,
    user_id         INT             NOT NULL,
    invoice_number  VARCHAR(50)     NOT NULL,
    customer_name   VARCHAR(200)    DEFAULT 'Walk-in Customer',
    customer_email  VARCHAR(100)    DEFAULT NULL,
    customer_phone  VARCHAR(20)     DEFAULT NULL,
    total_amount    DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    discount        DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    tax             DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    grand_total     DECIMAL(12,2)   NOT NULL DEFAULT 0.00,
    payment_method  ENUM('cash', 'card', 'online') NOT NULL DEFAULT 'cash',
    sale_date       TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign keys
    CONSTRAINT fk_sales_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Unique invoice number
    CONSTRAINT uq_sales_invoice UNIQUE (invoice_number),

    -- Check constraints
    CONSTRAINT chk_sales_total CHECK (total_amount >= 0),
    CONSTRAINT chk_sales_discount CHECK (discount >= 0),
    CONSTRAINT chk_sales_tax CHECK (tax >= 0),
    CONSTRAINT chk_sales_grand CHECK (grand_total >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: sales_items
-- Line items for each sale. Records what products were sold,
-- at what price, and in what quantity.
-- -------------------------------------------------------------
CREATE TABLE sales_items (
    item_id         INT             AUTO_INCREMENT PRIMARY KEY,
    sale_id         INT             NOT NULL,
    product_id      INT             NOT NULL,
    quantity        INT             NOT NULL,
    unit_price      DECIMAL(10,2)   NOT NULL,
    total_price     DECIMAL(12,2)   NOT NULL,

    -- Foreign keys
    CONSTRAINT fk_items_sale
        FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Check constraints
    CONSTRAINT chk_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_items_price CHECK (unit_price >= 0),
    CONSTRAINT chk_items_total CHECK (total_price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: invoices
-- One-to-one with sales. Stores invoice-specific metadata
-- such as due date, status, and generated PDF file path.
-- -------------------------------------------------------------
CREATE TABLE invoices (
    invoice_id      INT             AUTO_INCREMENT PRIMARY KEY,
    sale_id         INT             NOT NULL,
    invoice_number  VARCHAR(50)     NOT NULL,
    invoice_date    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date        DATE            DEFAULT NULL,
    status          ENUM('paid', 'unpaid', 'cancelled') NOT NULL DEFAULT 'paid',
    pdf_path        VARCHAR(255)    DEFAULT NULL,
    notes           TEXT            DEFAULT NULL,

    -- Foreign key: one sale → one invoice
    CONSTRAINT fk_invoices_sale
        FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Unique constraints
    CONSTRAINT uq_invoices_sale UNIQUE (sale_id),
    CONSTRAINT uq_invoices_number UNIQUE (invoice_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: alerts
-- System-generated alerts for low stock, overstock, expiry,
-- sales drops, and AI predictions.
-- Severity levels: info, warning, critical.
-- -------------------------------------------------------------
CREATE TABLE alerts (
    alert_id        INT             AUTO_INCREMENT PRIMARY KEY,
    product_id      INT             DEFAULT NULL,
    type            ENUM('low_stock', 'overstock', 'expiring', 'sales_drop', 'prediction') NOT NULL,
    message         TEXT            NOT NULL,
    severity        ENUM('info', 'warning', 'critical') NOT NULL DEFAULT 'warning',
    is_read         BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_alerts_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Constraint
    CONSTRAINT chk_alerts_msg CHECK (message <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: ai_predictions
-- Stores all AI/ML prediction results.
-- Supports three types: restock, trend, stock_analysis.
-- Tracks confidence score, predicted values, and recommendations.
-- -------------------------------------------------------------
CREATE TABLE ai_predictions (
    prediction_id   INT             AUTO_INCREMENT PRIMARY KEY,
    product_id      INT             NOT NULL,
    prediction_type ENUM('restock', 'trend', 'stock_analysis') NOT NULL,
    predicted_value DECIMAL(15,2)   DEFAULT NULL,
    confidence_score DECIMAL(5,4)   DEFAULT NULL,
    days_remaining  INT             DEFAULT NULL,
    recommended_qty INT             DEFAULT NULL,
    analysis_result TEXT            DEFAULT NULL,
    model_version   VARCHAR(20)     DEFAULT '1.0',
    prediction_date TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_predictions_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Check constraints
    CONSTRAINT chk_pred_confidence CHECK (confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 1)),
    CONSTRAINT chk_pred_days CHECK (days_remaining IS NULL OR days_remaining >= 0),
    CONSTRAINT chk_pred_qty CHECK (recommended_qty IS NULL OR recommended_qty >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: chatbot_logs
-- Records all interactions between users and the AI chatbot.
-- Tracks intent classification and confidence for improvement.
-- -------------------------------------------------------------
CREATE TABLE chatbot_logs (
    log_id          INT             AUTO_INCREMENT PRIMARY KEY,
    user_id         INT             DEFAULT NULL,
    user_message    TEXT            NOT NULL,
    bot_response    TEXT            NOT NULL,
    intent          VARCHAR(100)    DEFAULT NULL,
    confidence      DECIMAL(5,4)    DEFAULT NULL,
    session_id      VARCHAR(100)    DEFAULT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_chatbot_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: notifications
-- User-specific notifications for system events.
-- Supports types: info, success, warning, error.
-- -------------------------------------------------------------
CREATE TABLE notifications (
    notification_id INT             AUTO_INCREMENT PRIMARY KEY,
    user_id         INT             NOT NULL,
    title           VARCHAR(200)    NOT NULL,
    message         TEXT            NOT NULL,
    type            ENUM('info', 'success', 'warning', 'error') NOT NULL DEFAULT 'info',
    is_read         BOOLEAN         NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Constraint
    CONSTRAINT chk_notif_title CHECK (title <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -------------------------------------------------------------
-- TABLE: audit_log
-- Tracks all CRUD operations for compliance and debugging.
-- -------------------------------------------------------------
CREATE TABLE audit_log (
    log_id          INT             AUTO_INCREMENT PRIMARY KEY,
    user_id         INT             DEFAULT NULL,
    action          VARCHAR(100)    NOT NULL,
    entity_type     VARCHAR(50)     NOT NULL,
    entity_id       INT             DEFAULT NULL,
    old_values      JSON            DEFAULT NULL,
    new_values      JSON            DEFAULT NULL,
    ip_address      VARCHAR(45)     DEFAULT NULL,
    user_agent      VARCHAR(500)    DEFAULT NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key
    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================
-- SECTION 3: INDEXES
-- ==============================================================

-- Users
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_status ON users(status);

-- Categories
CREATE INDEX idx_categories_status ON categories(status);

-- Products
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_products_status ON products(status);
CREATE INDEX idx_products_price ON products(unit_price);
CREATE INDEX idx_products_barcode ON products(barcode);

-- Inventory
CREATE INDEX idx_inventory_product ON inventory(product_id);
CREATE INDEX idx_inventory_qty ON inventory(quantity);
CREATE INDEX idx_inventory_expiry ON inventory(expiry_date);
CREATE INDEX idx_inventory_location ON inventory(location);

-- Sales
CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_user ON sales(user_id);
CREATE INDEX idx_sales_customer ON sales(customer_name);
CREATE INDEX idx_sales_payment ON sales(payment_method);
CREATE INDEX idx_sales_date_user ON sales(sale_date, user_id);

-- Sales Items
CREATE INDEX idx_items_sale ON sales_items(sale_id);
CREATE INDEX idx_items_product ON sales_items(product_id);
CREATE INDEX idx_items_product_sale ON sales_items(product_id, sale_id);

-- Invoices
CREATE INDEX idx_invoices_sale ON invoices(sale_id);
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_date ON invoices(invoice_date);

-- Alerts
CREATE INDEX idx_alerts_type ON alerts(type);
CREATE INDEX idx_alerts_severity ON alerts(severity);
CREATE INDEX idx_alerts_read ON alerts(is_read);
CREATE INDEX idx_alerts_created ON alerts(created_at);
CREATE INDEX idx_alerts_type_severity ON alerts(type, severity);

-- AI Predictions
CREATE INDEX idx_pred_product ON ai_predictions(product_id);
CREATE INDEX idx_pred_type ON ai_predictions(prediction_type);
CREATE INDEX idx_pred_date ON ai_predictions(prediction_date);
CREATE INDEX idx_pred_product_type ON ai_predictions(product_id, prediction_type);

-- Chatbot Logs
CREATE INDEX idx_chat_user ON chatbot_logs(user_id);
CREATE INDEX idx_chat_intent ON chatbot_logs(intent);
CREATE INDEX idx_chat_date ON chatbot_logs(created_at);

-- Notifications
CREATE INDEX idx_notif_user ON notifications(user_id);
CREATE INDEX idx_notif_read ON notifications(is_read);
CREATE INDEX idx_notif_type ON notifications(type);
CREATE INDEX idx_notif_user_read ON notifications(user_id, is_read);

-- Audit Log
CREATE INDEX idx_audit_user ON audit_log(user_id);
CREATE INDEX idx_audit_action ON audit_log(action);
CREATE INDEX idx_audit_entity ON audit_log(entity_type, entity_id);
CREATE INDEX idx_audit_date ON audit_log(created_at);

-- ==============================================================
-- SECTION 4: USER DATA
-- ==============================================================
-- Password: admin123 → SHA-256 hash
-- SHA-256('admin123') = 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
-- Password: staff123 → SHA-256 hash
-- SHA-256('staff123') = e75de7a643e12075ff198610e73d67c29c40e22fd9ebd49c5a793868a4e01937
-- ==============================================================
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('admin',    '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'System Administrator', 'admin@smartims.com', '0112345678', 'admin'),
('staff1',   '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Sarah Johnson',        'sarah@smartims.com', '0112345679', 'staff'),
('staff2',   '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Mike Thompson',       'mike@smartims.com',  '0112345680', 'staff'),
('manager1', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Emma Williams',       'emma@smartims.com',  '0112345681', 'admin'),
('staff3',   '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'James Brown',         'james@smartims.com', '0112345682', 'staff');

-- ==============================================================
-- SECTION 5: CATEGORIES
-- ==============================================================
INSERT INTO categories (name, description) VALUES
('Dairy Products',       'Fresh milk, cheese, yogurt, butter and other dairy items'),
('Beverages',            'Soft drinks, juices, bottled water, energy drinks and teas'),
('Snacks & Confectionery','Chips, chocolate, candy, cookies, crackers and nuts'),
('Bakery',               'Fresh bread, cakes, pastries, muffins and bagels'),
('Fruits & Vegetables',  'Fresh fruits and vegetables from local farms'),
('Meat & Poultry',       'Fresh and frozen meat, chicken, lamb and turkey'),
('Seafood',              'Fresh and frozen fish, shrimp and seafood products'),
('Frozen Foods',         'Ice cream, frozen pizza, frozen vegetables and ready meals'),
('Canned & Packaged',    'Canned vegetables, soups, beans and packaged meals'),
('Grains & Pasta',       'Rice, pasta, flour, cereal, oats and baking supplies'),
('Condiments & Sauces',  'Ketchup, mustard, olive oil, vinegar, spices and seasonings'),
('Personal Care',        'Shampoo, soap, toothpaste, deodorant and cosmetics'),
('Cleaning Supplies',    'Laundry detergent, dish soap, cleaners and bleach'),
('Baby Products',        'Diapers, baby wipes, baby food and lotions'),
('Pet Supplies',         'Pet food, treats and pet care products'),
('Household Essentials', 'Paper towels, tissues, trash bags and kitchen items');

-- ==============================================================
-- SECTION 6: PRODUCTS (63 products across 16 categories)
-- ==============================================================
INSERT INTO products (category_id, name, description, barcode, sku, unit_price, cost_price, reorder_level) VALUES

-- Dairy Products (1-7)
(1, 'Fresh Whole Milk 1L',      'Pasteurized whole milk, 1 liter bottle',          '10000001', 'DAIRY001', 1.80,  1.20,  25),
(1, 'Fresh Whole Milk 2L',      'Pasteurized whole milk, 2 liter bottle',          '10000002', 'DAIRY002', 3.20,  2.20,  20),
(1, 'Plain Yogurt 500g',        'Creamy plain yogurt, 500g tub',                    '10000003', 'DAIRY003', 2.20,  1.45,  18),
(1, 'Greek Yogurt 500g',        'Strained Greek yogurt, high protein',              '10000004', 'DAIRY004', 3.50,  2.40,  15),
(1, 'Cheddar Cheese Block 200g','Aged cheddar cheese block',                        '10000005', 'DAIRY005', 3.80,  2.60,  12),
(1, 'Salted Butter 250g',       'Creamy salted butter block',                       '10000006', 'DAIRY006', 2.90,  2.00,  12),
(1, 'Whipping Cream 200ml',     'Double whipping cream for desserts',               '10000007', 'DAIRY007', 2.40,  1.60,  10),

-- Beverages (8-15)
(2, 'Cola Classic 355ml',       'Classic cola carbonated drink, can',               '10000008', 'BEV001',   1.00,  0.55,  60),
(2, 'Cola Classic 2L',          'Classic cola carbonated drink, 2 liter bottle',    '10000009', 'BEV002',   2.50,  1.40,  40),
(2, 'Orange Juice 1L',          'Freshly squeezed orange juice, not from concentrate','10000010','BEV003',   2.80,  1.90,  22),
(2, 'Apple Juice 1L',           'Pure apple juice, no added sugar',                 '10000011', 'BEV004',   2.60,  1.75,  18),
(2, 'Still Spring Water 500ml', 'Natural spring water, 500ml bottle',               '10000012', 'BEV005',   0.80,  0.35, 100),
(2, 'Sparkling Water 500ml',    'Carbonated spring water, 500ml can',               '10000013', 'BEV006',   1.10,  0.60,  80),
(2, 'Green Tea 20 bags',        'Premium green tea bags, box of 20',                '10000014', 'BEV007',   3.00,  2.00,  15),
(2, 'Energy Drink 250ml',       'Guarana-based energy drink, 250ml can',            '10000015', 'BEV008',   2.20,  1.30,  35),

-- Snacks & Confectionery (16-22)
(3, 'Potato Chips Salted 150g', 'Classic salted potato chips, sharing bag',         '10000016', 'SNACK001', 2.00,  1.15,  45),
(3, 'Potato Chips BBQ 150g',    'BBQ flavored potato chips, sharing bag',            '10000017', 'SNACK002', 2.00,  1.15,  40),
(3, 'Chocolate Bar 100g',       'Milk chocolate with hazelnuts, 100g bar',          '10000018', 'SNACK003', 2.50,  1.60,  30),
(3, 'Chocolate Cookies 200g',   'Double chocolate chip cookies, 200g pack',         '10000019', 'SNACK004', 2.80,  1.80,  25),
(3, 'Roasted Peanuts 150g',     'Dry roasted salted peanuts, 150g bag',             '10000020', 'SNACK005', 1.50,  0.85,  35),
(3, 'Mixed Nuts 200g',          'Premium mixed nuts (cashew, almond, walnut)',       '10000021', 'SNACK006', 4.50,  3.10,  20),
(3, 'Granola Bar 6pk',          'Honey oat granola bars, pack of 6',                '10000022', 'SNACK007', 3.20,  2.10,  25),

-- Bakery (23-27)
(4, 'White Bread Loaf 400g',    'Freshly baked white bread loaf, sliced',           '10000023', 'BAKE001',  1.90,  1.15,  25),
(4, 'Whole Wheat Bread 400g',   'Freshly baked whole wheat bread, sliced',          '10000024', 'BAKE002',  2.20,  1.40,  20),
(4, 'Butter Croissant 4pk',     'Flaky butter croissants, pack of 4',               '10000025', 'BAKE003',  3.50,  2.30,  12),
(4, 'Chocolate Muffin',         'Individual double chocolate muffin',               '10000026', 'BAKE004',  1.80,  1.10,  18),
(4, 'Plain Bagels 4pk',         'New York style plain bagels, pack of 4',           '10000027', 'BAKE005',  2.80,  1.85,  12),

-- Fruits & Vegetables (28-32)
(5, 'Bananas 1kg',              'Fresh Cavendish bananas, sold by kg',              '10000028', 'FV001',    1.40,  0.80,  35),
(5, 'Red Apples 1kg',           'Fresh Red Delicious apples, sold by kg',           '10000029', 'FV002',    2.20,  1.45,  30),
(5, 'Navel Oranges 1kg',        'Fresh navel oranges, seedless, sold by kg',        '10000030', 'FV003',    2.00,  1.30,  28),
(5, 'Roma Tomatoes 1kg',        'Vine-ripened Roma tomatoes, sold by kg',           '10000031', 'FV004',    1.80,  1.10,  25),
(5, 'Iceberg Lettuce',          'Fresh iceberg lettuce, whole head',                 '10000032', 'FV005',    1.20,  0.70,  18),

-- Meat & Poultry (33-37)
(6, 'Chicken Breast 500g',      'Boneless skinless chicken breast, 500g pack',      '10000033', 'MEAT001',  4.50,  3.10,  18),
(6, 'Chicken Thighs 500g',      'Boneless chicken thighs, 500g pack',               '10000034', 'MEAT002',  3.80,  2.60,  15),
(6, 'Lean Beef Mince 500g',     'Lean ground beef (90/10), 500g pack',              '10000035', 'MEAT003',  5.50,  3.80,  12),
(6, 'Pork Chops 500g',          'Center-cut pork loin chops, 500g pack',            '10000036', 'MEAT004',  4.80,  3.40,  12),
(6, 'Lamb Chops 500g',          'New Zealand spring lamb chops, 500g pack',         '10000037', 'MEAT005',  7.50,  5.40,   8),

-- Seafood (38-39)
(7, 'Fresh Salmon Fillet 250g', 'Atlantic salmon fillet, skin on, 250g',            '10000038', 'SEA001',   6.00,  4.20,  10),
(7, 'Frozen Shrimp 400g',       'Cooked peeled shrimp, frozen, 400g bag',           '10000039', 'SEA002',   5.50,  3.80,  10),

-- Frozen Foods (40-43)
(8, 'Vanilla Ice Cream 1L',     'Premium vanilla bean ice cream, 1 liter tub',      '10000040', 'FROZ001',  4.20,  2.90,  15),
(8, 'Frozen Margherita Pizza',  'Margherita pizza on thin crust, 350g',             '10000041', 'FROZ002',  3.80,  2.60,  20),
(8, 'Frozen Garden Peas 500g',  'Sweet garden peas, frozen, 500g bag',              '10000042', 'FROZ003',  1.90,  1.20,  18),
(8, 'Fish Fingers 10pk',        'Breaded cod fish fingers, pack of 10, 250g',       '10000043', 'FROZ004',  3.20,  2.15,  15),

-- Canned & Packaged (44-48)
(9, 'Baked Beans in Sauce 400g','Heinz baked beans in rich tomato sauce',           '10000044', 'CANN001',  1.60,  1.00,  25),
(9, 'Chunk Light Tuna 185g',    'Chunk light tuna in spring water, 185g can',        '10000045', 'CANN002',  2.20,  1.45,  18),
(9, 'Sweet Corn 340g',          'Whole kernel sweet corn, 340g can',                 '10000046', 'CANN003',  1.30,  0.80,  22),
(9, 'Tomato Soup 400g',         'Condensed tomato soup, 400g can',                   '10000047', 'CANN004',  1.40,  0.85,  18),
(9, 'Spaghetti Rings 400g',     'Spaghetti hoops in tomato sauce, 400g can',         '10000048', 'CANN005',  1.30,  0.80,  20),

-- Grains & Pasta (49-53)
(10, 'Basmati Rice 1kg',        'Premium aged basmati rice, 1kg bag',                '10000049', 'GRAIN001', 3.20,  2.20,  28),
(10, 'Penne Pasta 500g',        'Italian penne rigate pasta, 500g pack',             '10000050', 'GRAIN002', 1.60,  1.00,  22),
(10, 'All-Purpose Flour 1kg',   'Unbleached all-purpose wheat flour, 1kg bag',       '10000051', 'GRAIN003', 1.30,  0.75,  30),
(10, 'Rolled Oats 500g',        'Premium rolled oats, 500g pack',                    '10000052', 'GRAIN004', 2.20,  1.45,  18),
(10, 'Breakfast Cereal 375g',   'Whole grain breakfast cereal, 375g box',            '10000053', 'GRAIN005', 3.80,  2.60,  20),

-- Condiments & Sauces (54-58)
(11, 'Tomato Ketchup 500ml',    'Classic tomato ketchup, 500ml squeeze bottle',      '10000054', 'COND001',  2.20,  1.45,  18),
(11, 'Yellow Mustard 200ml',    'Classic yellow mustard, 200ml squeeze bottle',      '10000055', 'COND002',  1.60,  1.00,  12),
(11, 'Extra Virgin Olive Oil 500ml','Cold-pressed extra virgin olive oil, 500ml',    '10000056', 'COND003',  5.50,  3.80,  12),
(11, 'Light Soy Sauce 250ml',   'Premium light soy sauce, 250ml bottle',             '10000057', 'COND004',  2.00,  1.30,  12),
(11, 'Fine Table Salt 1kg',     'Iodized fine table salt, 1kg box',                  '10000058', 'COND005',  0.90,  0.45,  25),

-- Personal Care (59-61)
(12, 'Anti-Dandruff Shampoo 400ml','Anti-dandruff shampoo with zinc, 400ml',         '10000059', 'CARE001',  4.50,  3.10,  18),
(12, 'Whitening Toothpaste 100ml','Advanced whitening toothpaste, 100ml tube',        '10000060', 'CARE002',  3.20,  2.15,  22),
(12, 'Moisturizing Body Wash 500ml','Coconut oil moisturizing body wash, 500ml',      '10000061', 'CARE003',  3.80,  2.60,  15),

-- Cleaning Supplies (62-63)
(13, 'Laundry Detergent 1L',    'Concentrated liquid laundry detergent, 1L',         '10000062', 'CLEAN001', 5.50,  3.80,  18),
(13, 'Liquid Dish Soap 500ml',  'Lemon scented liquid dish soap, 500ml',             '10000063', 'CLEAN002', 2.80,  1.85,  20);

-- ==============================================================
-- SECTION 7: INVENTORY
-- ==============================================================
INSERT INTO inventory (product_id, quantity, min_quantity, max_quantity, reorder_qty, expiry_date, batch_number, location) VALUES
(1,  45, 25, 200, 50,  '2026-06-15', 'B001', 'Aisle 1 - Shelf A1'),
(2,  30, 20, 150, 35,  '2026-06-20', 'B002', 'Aisle 1 - Shelf A2'),
(3,  35, 18, 120, 30,  '2026-06-18', 'B003', 'Aisle 1 - Shelf B1'),
(4,  20, 15, 100, 25,  '2026-06-25', 'B004', 'Aisle 1 - Shelf B2'),
(5,  18, 12,  80, 20,  '2026-07-10', 'B005', 'Aisle 1 - Shelf C1'),
(6,  25, 12, 100, 20,  '2026-07-15', 'B006', 'Aisle 1 - Shelf C2'),
(7,  15, 10,  70, 15,  '2026-06-28', 'B007', 'Aisle 1 - Shelf D1'),
(8, 150, 60, 500,100,  NULL,         'B008', 'Aisle 2 - Shelf A1'),
(9,  80, 40, 300, 60,  NULL,         'B009', 'Aisle 2 - Shelf A2'),
(10, 40, 22, 180, 35,  '2026-06-12', 'B010', 'Aisle 2 - Shelf B1'),
(11, 32, 18, 150, 28,  '2026-06-22', 'B011', 'Aisle 2 - Shelf B2'),
(12,250,100, 800,150,  NULL,         'B012', 'Aisle 2 - Shelf C1'),
(13,180, 80, 600,120,  NULL,         'B013', 'Aisle 2 - Shelf C2'),
(14, 28, 15, 120, 25,  '2026-08-01', 'B014', 'Aisle 2 - Shelf D1'),
(15, 60, 35, 300, 50,  NULL,         'B015', 'Aisle 2 - Shelf D2'),
(16, 90, 45, 400, 70,  NULL,         'B016', 'Aisle 3 - Shelf A1'),
(17, 75, 40, 350, 60,  NULL,         'B017', 'Aisle 3 - Shelf A2'),
(18, 50, 30, 250, 40,  NULL,         'B018', 'Aisle 3 - Shelf B1'),
(19, 35, 25, 200, 30,  NULL,         'B019', 'Aisle 3 - Shelf B2'),
(20, 65, 35, 300, 50,  NULL,         'B020', 'Aisle 3 - Shelf C1'),
(21, 30, 20, 150, 25,  NULL,         'B021', 'Aisle 3 - Shelf C2'),
(22, 55, 25, 250, 40,  NULL,         'B022', 'Aisle 3 - Shelf D1'),
(23, 42, 20, 200, 35,  '2026-06-08', 'B023', 'Aisle 4 - Shelf A1'),
(24, 28, 15, 150, 25,  '2026-06-10', 'B024', 'Aisle 4 - Shelf A2'),
(25, 18, 12,  90, 16,  '2026-06-14', 'B025', 'Aisle 4 - Shelf B1'),
(26, 35, 18, 150, 25,  '2026-06-12', 'B026', 'Aisle 4 - Shelf B2'),
(27, 22, 12, 100, 18,  '2026-06-16', 'B027', 'Aisle 4 - Shelf C1'),
(28, 55, 35, 250, 45,  NULL,         'B028', 'Aisle 5 - Shelf A1'),
(29, 42, 30, 200, 35,  NULL,         'B029', 'Aisle 5 - Shelf A2'),
(30, 38, 28, 200, 32,  NULL,         'B030', 'Aisle 5 - Shelf B1'),
(31, 33, 25, 180, 28,  NULL,         'B031', 'Aisle 5 - Shelf B2'),
(32, 22, 18, 120, 20,  NULL,         'B032', 'Aisle 5 - Shelf C1'),
(33, 28, 18, 130, 24,  '2026-06-11', 'B033', 'Aisle 6 - Shelf A1'),
(34, 22, 15, 100, 20,  '2026-06-18', 'B034', 'Aisle 6 - Shelf A2'),
(35, 18, 12,  90, 16,  '2026-06-20', 'B035', 'Aisle 6 - Shelf B1'),
(36, 15, 12,  80, 15,  '2026-06-25', 'B036', 'Aisle 6 - Shelf B2'),
(37, 12,  8,  60, 12,  '2026-06-30', 'B037', 'Aisle 6 - Shelf C1'),
(38, 14, 10,  70, 14,  '2026-06-22', 'B038', 'Aisle 7 - Shelf A1'),
(39, 18, 10,  80, 16,  '2026-09-01', 'B039', 'Aisle 7 - Shelf A2'),
(40, 28, 15, 120, 22,  '2026-10-01', 'B040', 'Aisle 7 - Shelf B1'),
(41, 38, 20, 200, 30,  '2026-08-15', 'B041', 'Aisle 7 - Shelf B2'),
(42, 32, 15, 150, 25,  '2026-09-15', 'B042', 'Aisle 7 - Shelf C1'),
(43, 22, 15, 100, 20,  '2026-09-20', 'B043', 'Aisle 7 - Shelf C2'),
(44, 42, 20, 200, 35,  '2027-01-15', 'B044', 'Aisle 8 - Shelf A1'),
(45, 32, 15, 150, 28,  '2027-03-01', 'B045', 'Aisle 8 - Shelf A2'),
(46, 38, 20, 200, 30,  '2027-02-01', 'B046', 'Aisle 8 - Shelf B1'),
(47, 28, 15, 120, 22,  '2027-04-01', 'B047', 'Aisle 8 - Shelf B2'),
(48, 35, 20, 160, 28,  '2027-01-20', 'B048', 'Aisle 8 - Shelf C1'),
(49, 48, 28, 250, 38,  NULL,         'B049', 'Aisle 9 - Shelf A1'),
(50, 38, 22, 180, 30,  NULL,         'B050', 'Aisle 9 - Shelf A2'),
(51, 55, 30, 300, 45,  NULL,         'B051', 'Aisle 9 - Shelf B1'),
(52, 28, 18, 120, 24,  NULL,         'B052', 'Aisle 9 - Shelf B2'),
(53, 35, 20, 180, 28,  NULL,         'B053', 'Aisle 9 - Shelf C1'),
(54, 28, 18, 130, 24,  '2027-06-01', 'B054', 'Aisle 10 - Shelf A1'),
(55, 18, 12,  80, 16,  '2027-07-01', 'B055', 'Aisle 10 - Shelf A2'),
(56, 15, 12,  80, 14,  '2027-08-01', 'B056', 'Aisle 10 - Shelf B1'),
(57, 20, 12, 100, 18,  '2027-06-15', 'B057', 'Aisle 10 - Shelf B2'),
(58, 22, 12, 100, 18,  '2027-09-01', 'B058', 'Aisle 10 - Shelf C1'),
(59, 45, 25, 200, 35,  NULL,         'B059', 'Aisle 10 - Shelf C2'),
(60, 35, 18, 150, 28,  '2027-07-15', 'B060', 'Aisle 11 - Shelf A1'),
(61, 40, 18, 160, 30,  '2027-08-01', 'B061', 'Aisle 11 - Shelf A2'),
(62, 22, 18, 120, 22,  NULL,         'B062', 'Aisle 12 - Shelf A1'),
(63, 28, 20, 140, 25,  NULL,         'B063', 'Aisle 12 - Shelf A2');

-- ==============================================================
-- SECTION 8: TRIGGERS
-- ==============================================================

-- -------------------------------------------------------------
-- TRIGGER: after_sale_insert
-- Automatically reduces inventory when a sale is recorded.
-- Prevents overselling by checking available quantity.
-- -------------------------------------------------------------
DELIMITER $$

CREATE TRIGGER after_sale_item_insert
AFTER INSERT ON sales_items
FOR EACH ROW
BEGIN
    -- Decrease inventory quantity
    UPDATE inventory
    SET quantity = quantity - NEW.quantity,
        last_updated = CURRENT_TIMESTAMP
    WHERE product_id = NEW.product_id
      AND quantity >= NEW.quantity;

    -- Log audit entry
    INSERT INTO audit_log (user_id, action, entity_type, entity_id, new_values, created_at)
    VALUES (NULL, 'STOCK_REDUCE', 'inventory', NEW.product_id,
            JSON_OBJECT('sale_id', NEW.sale_id, 'quantity_reduced', NEW.quantity, 'product_id', NEW.product_id),
            CURRENT_TIMESTAMP);

    -- Generate low stock alert if below min_quantity
    INSERT INTO alerts (product_id, type, message, severity, created_at)
    SELECT
        i.product_id,
        'low_stock',
        CONCAT(p.name, ' is running low. Only ', (i.quantity - NEW.quantity), ' units remaining. Minimum level: ', i.min_quantity, '.'),
        CASE WHEN (i.quantity - NEW.quantity) <= (i.min_quantity * 0.5) THEN 'critical' ELSE 'warning' END,
        CURRENT_TIMESTAMP
    FROM inventory i
    JOIN products p ON i.product_id = p.product_id
    WHERE i.product_id = NEW.product_id
      AND (i.quantity - NEW.quantity) <= i.min_quantity
      AND NOT EXISTS (
          SELECT 1 FROM alerts a
          WHERE a.product_id = NEW.product_id
            AND a.type = 'low_stock'
            AND a.is_read = FALSE
      )
    LIMIT 1;
END$$

-- -------------------------------------------------------------
-- TRIGGER: before_sale_item_insert
-- Validates stock availability before allowing the sale.
-- -------------------------------------------------------------
CREATE TRIGGER before_sale_item_insert
BEFORE INSERT ON sales_items
FOR EACH ROW
BEGIN
    DECLARE available_qty INT DEFAULT 0;

    SELECT quantity INTO available_qty
    FROM inventory
    WHERE product_id = NEW.product_id;

    IF available_qty < NEW.quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock: Requested quantity exceeds available inventory.';
    END IF;
END$$

-- -------------------------------------------------------------
-- TRIGGER: after_inventory_update
-- Monitors inventory changes and generates overstock/expiry alerts.
-- -------------------------------------------------------------
CREATE TRIGGER after_inventory_update
AFTER UPDATE ON inventory
FOR EACH ROW
BEGIN
    -- Overstock alert
    IF NEW.quantity >= NEW.max_quantity AND OLD.quantity < NEW.max_quantity THEN
        INSERT INTO alerts (product_id, type, message, severity, created_at)
        SELECT
            NEW.product_id,
            'overstock',
            CONCAT(p.name, ' is overstocked. Current: ', NEW.quantity, ', Max: ', NEW.max_quantity, '. Consider promotions.'),
            'info',
            CURRENT_TIMESTAMP
        FROM products p
        WHERE p.product_id = NEW.product_id;
    END IF;

    -- Expiry alert (product expires within 7 days)
    IF NEW.expiry_date IS NOT NULL
       AND NEW.expiry_date <= DATE_ADD(CURDATE(), INTERVAL 7 DAY)
       AND NEW.expiry_date >= CURDATE() THEN
        INSERT INTO alerts (product_id, type, message, severity, created_at)
        SELECT
            NEW.product_id,
            'expiring',
            CONCAT(p.name, ' expires on ', NEW.expiry_date, ' (', DATEDIFF(NEW.expiry_date, CURDATE()), ' days). Current stock: ', NEW.quantity, ' units.'),
            CASE WHEN DATEDIFF(NEW.expiry_date, CURDATE()) <= 3 THEN 'critical' ELSE 'warning' END,
            CURRENT_TIMESTAMP
        FROM products p
        WHERE p.product_id = NEW.product_id;
    END IF;

    -- Audit log for significant stock changes (>20% change)
    IF ABS(NEW.quantity - OLD.quantity) > (OLD.quantity * 0.2) OR OLD.quantity = 0 THEN
        INSERT INTO audit_log (user_id, action, entity_type, entity_id,
                               old_values, new_values, created_at)
        VALUES (NULL, 'INVENTORY_UPDATE', 'inventory', NEW.product_id,
                JSON_OBJECT('old_qty', OLD.quantity, 'old_min', OLD.min_quantity, 'old_max', OLD.max_quantity),
                JSON_OBJECT('new_qty', NEW.quantity, 'new_min', NEW.min_quantity, 'new_max', NEW.max_quantity),
                CURRENT_TIMESTAMP);
    END IF;
END$$

-- -------------------------------------------------------------
-- TRIGGER: after_product_insert
-- Automatically creates an inventory record when a new product
-- is added, ensuring the 1:1 relationship is always maintained.
-- -------------------------------------------------------------
CREATE TRIGGER after_product_insert
AFTER INSERT ON products
FOR EACH ROW
BEGIN
    INSERT INTO inventory (product_id, quantity, min_quantity, max_quantity, reorder_qty)
    VALUES (NEW.product_id, 0, NEW.reorder_level, 500, NEW.reorder_level * 2);

    INSERT INTO audit_log (user_id, action, entity_type, entity_id, new_values, created_at)
    VALUES (NULL, 'PRODUCT_CREATE', 'product', NEW.product_id,
            JSON_OBJECT('name', NEW.name, 'barcode', NEW.barcode, 'price', NEW.unit_price),
            CURRENT_TIMESTAMP);
END$$

-- -------------------------------------------------------------
-- TRIGGER: after_sale_insert
-- Creates an invoice automatically when a sale is completed.
-- -------------------------------------------------------------
CREATE TRIGGER after_sale_insert
AFTER INSERT ON sales
FOR EACH ROW
BEGIN
    INSERT INTO invoices (sale_id, invoice_number, invoice_date, due_date, status)
    VALUES (NEW.sale_id, NEW.invoice_number, NEW.sale_date,
            DATE_ADD(NEW.sale_date, INTERVAL 14 DAY), 'paid');

    -- Notify admin of new sale
    INSERT INTO notifications (user_id, title, message, type, created_at)
    SELECT
        u.user_id,
        'New Sale Completed',
        CONCAT('Sale #', NEW.invoice_number, ' completed for $', NEW.grand_total, ' via ', NEW.payment_method, '.'),
        'success',
        CURRENT_TIMESTAMP
    FROM users u
    WHERE u.role = 'admin';
END$$

DELIMITER ;

-- ==============================================================
-- SECTION 9: STORED PROCEDURES
-- ==============================================================

-- -------------------------------------------------------------
-- PROCEDURE: GenerateSalesData
-- Generates N realistic sales records with random products,
-- customers, dates, and payment methods.
-- Parameters:
--   num_sales     - Number of sales to generate (default: 1200)
--   start_date    - Earliest sale date (default: 180 days ago)
-- -------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE GenerateSalesData(
    IN num_sales INT,
    IN start_date DATE
)
BEGIN
    DECLARE i INT DEFAULT 0;
    DECLARE v_sale_date DATE;
    DECLARE v_customer_name VARCHAR(100);
    DECLARE v_customer_email VARCHAR(100);
    DECLARE v_customer_phone VARCHAR(20);
    DECLARE v_invoice_number VARCHAR(50);
    DECLARE v_payment_method ENUM('cash', 'card', 'online');
    DECLARE v_user_id INT;
    DECLARE v_product_count INT;
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_line_total DECIMAL(12,2);
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_discount DECIMAL(10,2);
    DECLARE v_tax DECIMAL(10,2);
    DECLARE v_grand DECIMAL(12,2);
    DECLARE v_j INT;
    DECLARE v_actual_start DATE;

    -- Set default parameter values
    IF num_sales IS NULL OR num_sales <= 0 THEN
        SET num_sales = 1200;
    END IF;

    IF start_date IS NULL THEN
        SET v_actual_start = DATE_SUB(CURDATE(), INTERVAL 180 DAY);
    ELSE
        SET v_actual_start = start_date;
    END IF;

    -- Customer names array
    SET @customers = '["John Smith","Sarah Johnson","Michael Brown","Emma Wilson","James Taylor","Olivia Davis","Robert Miller","Sophia Garcia","David Martinez","Isabella Anderson","William Thomas","Mia Jackson","Joseph White","Charlotte Harris","Daniel Martin","Amelia Thompson","Christopher Moore","Harper Clark","Andrew Lewis","Evelyn Walker","Nathan Hall","Abigail Allen","Ryan Young","Emily King","Tyler Wright","Elizabeth Scott","Brandon Green","Avery Baker","Jacob Adams","Sofia Nelson"]';

    -- Disable triggers temporarily for bulk insert performance
    SET @trigger_state = @@SESSION.unique_checks;
    SET unique_checks = 0;

    -- Main insert loop
    SET i = 1;
    WHILE i <= num_sales DO
        -- Generate random sale date (weighted towards recent dates)
        SET v_sale_date = DATE_SUB(CURDATE(),
            INTERVAL FLOOR(
                CASE FLOOR(RAND() * 10)
                    WHEN 0 THEN RAND() * 180  -- 10% chance: any day in 180 days
                    WHEN 1 THEN RAND() * 90   -- 10% chance: last 90 days
                    WHEN 2 THEN RAND() * 30   -- 10% chance: last 30 days
                    WHEN 3 THEN RAND() * 14   -- 10% chance: last 14 days
                    WHEN 4 THEN RAND() * 7    -- 10% chance: last 7 days
                    ELSE RAND() * 60          -- 50% chance: last 60 days
                END
            ) DAY);

        -- Assign customer (70% named, 30% walk-in)
        IF RAND() < 0.7 THEN
            SET v_customer_name = JSON_UNQUOTE(
                JSON_EXTRACT(@customers, CONCAT('$[', FLOOR(RAND() * 30), ']'))
            );
            SET v_customer_email = CONCAT(
                LOWER(REPLACE(v_customer_name, ' ', '.')),
                i, '@email.com'
            );
            SET v_customer_phone = CONCAT('011', LPAD(FLOOR(RAND() * 10000000), 7, '0'));
        ELSE
            SET v_customer_name = 'Walk-in Customer';
            SET v_customer_email = NULL;
            SET v_customer_phone = NULL;
        END IF;

        -- Generate invoice number
        SET v_invoice_number = CONCAT(
            'INV-', DATE_FORMAT(v_sale_date, '%Y%m%d'), '-',
            LPAD(i, 4, '0')
        );

        -- Random payment method
        SET v_payment_method = ELT(
            1 + FLOOR(RAND() * 10),
            'cash', 'cash', 'cash', 'cash', 'cash',  -- 50% cash
            'card', 'card', 'card',                   -- 30% card
            'online', 'online'                        -- 20% online
        );

        -- Random user (most sales by staff1 and staff2)
        SET v_user_id = CASE FLOOR(RAND() * 10)
            WHEN 0 THEN 1     -- admin: 10%
            WHEN 1 THEN 4     -- manager: 10%
            WHEN 2 THEN 5     -- staff3: 10%
            WHEN 3 THEN 2     -- staff1: 10%
            ELSE 3            -- staff2: 60%
        END;

        -- Insert sale header
        INSERT INTO sales (user_id, invoice_number, customer_name, customer_email,
                           customer_phone, total_amount, discount, tax, grand_total,
                           payment_method, sale_date)
        VALUES (v_user_id, v_invoice_number, v_customer_name, v_customer_email,
                v_customer_phone, 0, 0, 0, 0, v_payment_method, v_sale_date);

        SET v_total = 0;
        SET v_product_count = 1 + FLOOR(RAND() * 8);  -- 1 to 8 items per sale

        -- Insert line items
        SET v_j = 1;
        WHILE v_j <= v_product_count DO
            -- Random product (bias towards first 30 products)
            SET v_product_id = CASE
                WHEN RAND() < 0.4 THEN 1 + FLOOR(RAND() * 15)   -- 40%: staples (dairy, beverages)
                WHEN RAND() < 0.7 THEN 16 + FLOOR(RAND() * 15)  -- 30%: snacks, bakery
                ELSE 31 + FLOOR(RAND() * 33)                    -- 30%: rest
            END;

            SET v_quantity = 1 + FLOOR(RAND() * 6);  -- 1 to 6 units

            SELECT unit_price INTO v_price
            FROM products
            WHERE product_id = v_product_id;

            SET v_line_total = v_price * v_quantity;
            SET v_total = v_total + v_line_total;

            INSERT INTO sales_items (sale_id, product_id, quantity, unit_price, total_price)
            VALUES (i, v_product_id, v_quantity, v_price, v_line_total);

            -- Reduce inventory (will trigger the after_sale_item_insert trigger)
            UPDATE inventory
            SET quantity = GREATEST(quantity - v_quantity, 0)
            WHERE product_id = v_product_id;

            SET v_j = v_j + 1;
        END WHILE;

        -- Calculate discount (0-10% of total), tax (8% after discount), grand total
        SET v_discount = ROUND(v_total * RAND() * 0.10, 2);
        SET v_tax = ROUND((v_total - v_discount) * 0.08, 2);
        SET v_grand = v_total - v_discount + v_tax;

        -- Update sale with calculated totals
        UPDATE sales
        SET total_amount = v_total,
            discount = v_discount,
            tax = v_tax,
            grand_total = v_grand
        WHERE sale_id = i;

        SET i = i + 1;
    END WHILE;

    -- Re-enable triggers
    SET unique_checks = @trigger_state;
END$$

-- -------------------------------------------------------------
-- PROCEDURE: GenerateLowStockAlerts
-- Scans inventory and generates alerts for products below
-- their minimum stock level.
-- -------------------------------------------------------------
CREATE PROCEDURE GenerateLowStockAlerts()
BEGIN
    INSERT INTO alerts (product_id, type, message, severity, created_at)
    SELECT
        i.product_id,
        'low_stock',
        CONCAT(p.name, ' is running low. Current stock: ', i.quantity,
               '. Minimum required: ', i.min_quantity,
               '. Please restock ', i.reorder_qty, ' units.'),
        CASE
            WHEN i.quantity <= (i.min_quantity * 0.5) THEN 'critical'
            ELSE 'warning'
        END,
        CURRENT_TIMESTAMP
    FROM inventory i
    JOIN products p ON i.product_id = p.product_id
    WHERE i.quantity <= i.min_quantity
      AND p.status = 'active'
      AND NOT EXISTS (
          SELECT 1 FROM alerts a
          WHERE a.product_id = i.product_id
            AND a.type = 'low_stock'
            AND a.is_read = FALSE
      );
END$$

-- -------------------------------------------------------------
-- PROCEDURE: GenerateExpiryAlerts
-- Identifies products expiring within the next N days.
-- -------------------------------------------------------------
CREATE PROCEDURE GenerateExpiryAlerts(IN days_ahead INT)
BEGIN
    IF days_ahead IS NULL OR days_ahead <= 0 THEN
        SET days_ahead = 14;
    END IF;

    INSERT INTO alerts (product_id, type, message, severity, created_at)
    SELECT
        i.product_id,
        'expiring',
        CONCAT(p.name, ' expires on ', i.expiry_date, ' (',
               DATEDIFF(i.expiry_date, CURDATE()), ' days from now). ',
               'Current stock: ', i.quantity, ' units. Consider discounts.'),
        CASE
            WHEN DATEDIFF(i.expiry_date, CURDATE()) <= 3 THEN 'critical'
            WHEN DATEDIFF(i.expiry_date, CURDATE()) <= 7 THEN 'warning'
            ELSE 'info'
        END,
        CURRENT_TIMESTAMP
    FROM inventory i
    JOIN products p ON i.product_id = p.product_id
    WHERE i.expiry_date IS NOT NULL
      AND i.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL days_ahead DAY)
      AND p.status = 'active'
      AND NOT EXISTS (
          SELECT 1 FROM alerts a
          WHERE a.product_id = i.product_id
            AND a.type = 'expiring'
            AND a.created_at >= CURDATE()
      );
END$$

-- -------------------------------------------------------------
-- PROCEDURE: GenerateMonthlyReport
-- Summarizes sales and revenue for a given month/year.
-- -------------------------------------------------------------
CREATE PROCEDURE GenerateMonthlyReport(
    IN report_year INT,
    IN report_month INT
)
BEGIN
    SELECT
        DATE_FORMAT(s.sale_date, '%Y-%m-%d') AS sale_day,
        COUNT(DISTINCT s.sale_id) AS transaction_count,
        COUNT(si.item_id) AS items_sold,
        ROUND(SUM(s.total_amount), 2) AS gross_revenue,
        ROUND(SUM(s.discount), 2) AS total_discounts,
        ROUND(SUM(s.tax), 2) AS total_tax,
        ROUND(SUM(s.grand_total), 2) AS net_revenue,
        ROUND(AVG(s.grand_total), 2) AS avg_transaction_value,
        COUNT(DISTINCT s.customer_name) AS unique_customers
    FROM sales s
    LEFT JOIN sales_items si ON s.sale_id = si.sale_id
    WHERE YEAR(s.sale_date) = report_year
      AND MONTH(s.sale_date) = report_month
    GROUP BY DATE(s.sale_date)
    ORDER BY sale_day;

    -- Overall summary
    SELECT
        report_year AS year,
        report_month AS month,
        COUNT(DISTINCT s.sale_id) AS total_transactions,
        COUNT(si.item_id) AS total_items_sold,
        ROUND(SUM(s.grand_total), 2) AS total_revenue,
        ROUND(SUM(s.grand_total) / COUNT(DISTINCT s.sale_id), 2) AS avg_revenue_per_sale,
        ROUND(SUM(s.discount), 2) AS total_discounts_given,
        ROUND((SUM(s.discount) / NULLIF(SUM(s.total_amount), 0)) * 100, 2) AS discount_percentage
    FROM sales s
    LEFT JOIN sales_items si ON s.sale_id = si.sale_id
    WHERE YEAR(s.sale_date) = report_year
      AND MONTH(s.sale_date) = report_month;
END$$

-- -------------------------------------------------------------
-- PROCEDURE: GetTopSellingProducts
-- Returns the top N best-selling products within a date range.
-- -------------------------------------------------------------
CREATE PROCEDURE GetTopSellingProducts(
    IN top_n INT,
    IN from_date DATE,
    IN to_date DATE
)
BEGIN
    IF top_n IS NULL OR top_n <= 0 THEN SET top_n = 10; END IF;
    IF from_date IS NULL THEN SET from_date = DATE_SUB(CURDATE(), INTERVAL 30 DAY); END IF;
    IF to_date IS NULL THEN SET to_date = CURDATE(); END IF;

    SELECT
        p.product_id,
        p.name AS product_name,
        c.name AS category_name,
        COUNT(DISTINCT s.sale_id) AS times_purchased,
        SUM(si.quantity) AS total_units_sold,
        ROUND(SUM(si.total_price), 2) AS total_revenue,
        ROUND(AVG(si.unit_price), 2) AS avg_selling_price,
        i.quantity AS current_stock
    FROM sales_items si
    JOIN products p ON si.product_id = p.product_id
    JOIN categories c ON p.category_id = c.category_id
    JOIN sales s ON si.sale_id = s.sale_id
    LEFT JOIN inventory i ON p.product_id = i.product_id
    WHERE s.sale_date BETWEEN from_date AND to_date
      AND p.status = 'active'
    GROUP BY p.product_id, p.name, c.name, i.quantity
    ORDER BY total_units_sold DESC
    LIMIT top_n;
END$$

DELIMITER ;

-- ==============================================================
-- SECTION 10: EXECUTE DATA GENERATION
-- ==============================================================

-- Generate 1200 sales records over the last 180 days
CALL GenerateSalesData(1200, DATE_SUB(CURDATE(), INTERVAL 180 DAY));

-- Generate initial low stock alerts
CALL GenerateLowStockAlerts();

-- Generate expiry alerts for next 30 days
CALL GenerateExpiryAlerts(30);

-- ==============================================================
-- SECTION 11: AI PREDICTIONS SEED DATA
-- ==============================================================
INSERT INTO ai_predictions (product_id, prediction_type, predicted_value, confidence_score, days_remaining, recommended_qty, analysis_result, model_version) VALUES
-- Restock predictions
(1,  'restock', 45.00, 0.92, 5,  50, 'Milk stock may finish in 5 days. Recommended restock: 50 units. Average daily sales: 8.2 units.', '1.0'),
(2,  'restock', 30.00, 0.88, 7,  35, 'Whole Milk 2L stock may finish in 7 days. Recommended restock: 35 units.', '1.0'),
(8,  'restock', 150.00,0.95, 10, 100,'Cola Classic 355ml is selling fast. Stock may last 10 days. Restock 100 units.', '1.0'),
(16, 'restock', 90.00, 0.91, 8,  70, 'Potato Chips are high-demand. Predicted stockout in 8 days.', '1.0'),
(23, 'restock', 42.00, 0.86, 4,  35, 'White Bread has limited shelf life. Restock needed in 4 days.', '1.0'),
(28, 'restock', 55.00, 0.89, 6,  45, 'Bananas are high-turnover. Restock 45 units within 6 days.', '1.0'),
(33, 'restock', 28.00, 0.85, 5,  24, 'Chicken Breast is a staple item. Stock will last 5 days.', '1.0'),
(44, 'restock', 42.00, 0.82, 12, 35, 'Baked Beans have moderate demand. Restock in 12 days.', '1.0'),
(49, 'restock', 48.00, 0.90, 9,  38, 'Basmati Rice is steady seller. Predict stockout in 9 days.', '1.0'),
(59, 'restock', 45.00, 0.84, 11, 35, 'Table salt has consistent demand. Restock planning recommended.', '1.0'),

-- Trend predictions
(1,  'trend', 1450.00, 0.87, NULL, NULL, 'Upward sales trend detected for dairy products. Month-over-month growth: 12.3%.', '1.0'),
(8,  'trend', 3200.00, 0.91, NULL, NULL, 'Stable high demand for beverages. Seasonal peak expected in summer months.', '1.0'),
(16, 'trend', 2100.00, 0.83, NULL, NULL, 'Snacks category showing 8.5% growth. Weekend sales spike detected.', '1.0'),
(33, 'trend', 1800.00, 0.85, NULL, NULL, 'Chicken sales correlate with pay-weekends. Predict 15% increase next month.', '1.0'),
(23, 'trend', 950.00, 0.79, NULL, NULL, 'Bakery sales are stable with slight downward trend. Consider fresh inventory management.', '1.0'),

-- Stock analysis (fast/slow/dead)
(1,  'stock_analysis', 95.00, 0.90, NULL, NULL, 'Fast moving product - high turnover rate of 4.2x per month. Essential stock item.', '1.0'),
(8,  'stock_analysis', 98.00, 0.93, NULL, NULL, 'Fast moving product - turnover rate 6.1x. Top seller in beverages category.', '1.0'),
(16, 'stock_analysis', 90.00, 0.88, NULL, NULL, 'Fast moving product - turnover rate 3.8x. High impulse purchase item.', '1.0'),
(23, 'stock_analysis', 85.00, 0.86, NULL, NULL, 'Fast moving product - daily purchase staple. Turnover rate 3.5x.', '1.0'),
(28, 'stock_analysis', 88.00, 0.87, NULL, NULL, 'Fast moving product - fresh produce with 4.0x turnover. Seasonal demand.', '1.0'),
(37, 'stock_analysis', 30.00, 0.72, NULL, NULL, 'Slow moving product - turnover rate 0.8x. Consider promotional pricing.', '1.0'),
(39, 'stock_analysis', 25.00, 0.68, NULL, NULL, 'Slow moving product - frozen shrimp has 0.6x turnover. Review pricing strategy.', '1.0'),
(56, 'stock_analysis', 15.00, 0.62, NULL, NULL, 'Dead stock risk - olive oil premium segment has very low turnover (0.3x).', '1.0'),
(61, 'stock_analysis', 18.00, 0.65, NULL, NULL, 'Dead stock risk - body wash SKU overlapping with similar products. Consider bundling.', '1.0');

-- ==============================================================
-- SECTION 12: NOTIFICATIONS AND CHATBOT LOGS
-- ==============================================================
INSERT INTO notifications (user_id, title, message, type) VALUES
(1, 'Welcome to Smart IMS', 'The AI-Powered Inventory Management System is now active. Start by adding products and recording sales.', 'success'),
(1, 'AI Predictions Ready', 'Machine learning models have been initialized. Restock predictions and trend analysis are available on the AI Insights dashboard.', 'info'),
(1, 'Low Stock Alert System Active', 'Automatic low stock alert monitoring has been enabled. Alerts will be generated when products fall below minimum levels.', 'info'),
(1, 'Database Initialized', 'System database contains 63 products, 16 categories, and historical sales records for AI training.', 'success'),
(2, 'Shift Started', 'Your shift has been logged. Welcome, Sarah!', 'info'),
(3, 'Shift Started', 'Your shift has been logged. Welcome, Mike!', 'info'),
(1, 'Daily Sales Report', 'Yesterday\'s total revenue: Check the Reports page for detailed analytics.', 'info'),
(4, 'Inventory Audit Due', 'Monthly inventory audit is scheduled for next week. Please prepare stock counts.', 'warning');

INSERT INTO chatbot_logs (user_id, user_message, bot_response, intent, confidence) VALUES
(1, 'How do I add a new product?', 'You can add products in the Products section. Click "Add Product" and fill in the details including name, category, barcode, SKU, pricing, and reorder level.', 'products', 0.85),
(1, 'Check stock levels for milk', 'Fresh Whole Milk 1L has 45 units in stock (Aisle 1, Shelf A1). Minimum level is 25. It is a fast-moving product with average daily sales of 8 units.', 'inventory_check', 0.92),
(2, 'Create a new sale', 'Go to Sales > New Sale. Select products from the dropdown, set quantities, and enter customer details. You can also scan barcodes or use voice search.', 'sales', 0.88),
(3, 'Show me low stock alerts', 'There are currently active low stock alerts for several products. Check the Alerts page for detailed information including severity levels and recommended actions.', 'alerts', 0.90),
(1, 'What are the AI predictions?', 'The AI engine provides three types of predictions: 1) Restock - when to reorder and how much, 2) Trend - sales direction and seasonal patterns, 3) Stock Analysis - identifies fast, slow, and dead stock items.', 'predictions', 0.94);

-- ==============================================================
-- SECTION 13: BACKUP QUERIES (TEMPLATES)
-- ==============================================================
-- ==============================================================
-- These are templates you can run manually or schedule via cron.
-- ==============================================================

-- -----------------------------------------------------------------
-- Full database backup (run from command line):
-- mysqldump -u root -p --routines --triggers --events smart_ims > backup_$(date +\%Y\%m\%d_\%H\%M\%S).sql
-- -----------------------------------------------------------------

-- -----------------------------------------------------------------
-- Backup without data (schema only):
-- mysqldump -u root -p --no-data smart_ims > schema_backup.sql
-- -----------------------------------------------------------------

-- -----------------------------------------------------------------
-- Backup specific tables:
-- mysqldump -u root -p smart_ims users products categories inventory > core_tables_backup.sql
-- -----------------------------------------------------------------

-- -----------------------------------------------------------------
-- SQL-level backup: export to external file
-- SELECT * INTO OUTFILE '/tmp/users_backup.csv'
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- FROM users;
-- -----------------------------------------------------------------

-- -----------------------------------------------------------------
-- Restore from backup:
-- mysql -u root -p smart_ims < backup_file.sql
-- -----------------------------------------------------------------

-- -----------------------------------------------------------------
-- Cleanup old data (archive sales older than 1 year):
-- CREATE TABLE sales_archive LIKE sales;
-- INSERT INTO sales_archive SELECT * FROM sales WHERE sale_date < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
-- DELETE FROM sales WHERE sale_date < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
-- -----------------------------------------------------------------

-- ==============================================================
-- SECTION 14: VERIFICATION QUERIES
-- ==============================================================

-- Run these to verify the database was set up correctly:

-- Uncomment to verify:
-- SELECT 'USERS' AS table_name, COUNT(*) AS record_count FROM users
-- UNION ALL SELECT 'CATEGORIES', COUNT(*) FROM categories
-- UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM products
-- UNION ALL SELECT 'INVENTORY', COUNT(*) FROM inventory
-- UNION ALL SELECT 'SALES', COUNT(*) FROM sales
-- UNION ALL SELECT 'SALES_ITEMS', COUNT(*) FROM sales_items
-- UNION ALL SELECT 'INVOICES', COUNT(*) FROM invoices
-- UNION ALL SELECT 'ALERTS', COUNT(*) FROM alerts
-- UNION ALL SELECT 'AI_PREDICTIONS', COUNT(*) FROM ai_predictions
-- UNION ALL SELECT 'NOTIFICATIONS', COUNT(*) FROM notifications
-- UNION ALL SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log
-- ORDER BY table_name;

-- SELECT 'Total Revenue: $' || FORMAT(SUM(grand_total), 2) AS total_revenue FROM sales;
-- SELECT 'Avg Sale: $' || FORMAT(AVG(grand_total), 2) AS avg_sale FROM sales;
-- SELECT 'Top Product:' AS info, p.name, SUM(si.quantity) AS units_sold
-- FROM sales_items si JOIN products p ON si.product_id = p.product_id
-- GROUP BY p.name ORDER BY units_sold DESC LIMIT 1;

-- ==============================================================
-- END OF SCRIPT
-- ==============================================================
