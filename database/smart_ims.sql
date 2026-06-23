-- ====================================================
-- SMART INVENTORY MANAGEMENT SYSTEM
-- Complete MySQL Database Schema
-- ====================================================

CREATE DATABASE IF NOT EXISTS smart_ims;
USE smart_ims;

-- ====================================================
-- USERS TABLE
-- ====================================================
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    role ENUM('admin', 'staff') NOT NULL DEFAULT 'staff',
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- CATEGORIES TABLE
-- ====================================================
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- PRODUCTS TABLE
-- ====================================================
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    barcode VARCHAR(100) UNIQUE,
    sku VARCHAR(100) UNIQUE,
    unit_price DECIMAL(10,2) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    reorder_level INT NOT NULL DEFAULT 10,
    image_url VARCHAR(255),
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- INVENTORY TABLE
-- ====================================================
CREATE TABLE inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    quantity INT NOT NULL DEFAULT 0,
    min_quantity INT NOT NULL DEFAULT 10,
    max_quantity INT NOT NULL DEFAULT 500,
    expiry_date DATE,
    batch_number VARCHAR(100),
    location VARCHAR(100),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- SALES TABLE
-- ====================================================
CREATE TABLE sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    invoice_number VARCHAR(50) NOT NULL UNIQUE,
    customer_name VARCHAR(200),
    customer_email VARCHAR(100),
    customer_phone VARCHAR(20),
    total_amount DECIMAL(12,2) NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0,
    tax DECIMAL(10,2) DEFAULT 0,
    grand_total DECIMAL(12,2) NOT NULL,
    payment_method ENUM('cash', 'card', 'online') NOT NULL DEFAULT 'cash',
    sale_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- SALES ITEMS TABLE
-- ====================================================
CREATE TABLE sales_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- INVOICES TABLE
-- ====================================================
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_id INT NOT NULL UNIQUE,
    invoice_number VARCHAR(50) NOT NULL UNIQUE,
    invoice_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    due_date DATE,
    status ENUM('paid', 'unpaid', 'cancelled') NOT NULL DEFAULT 'paid',
    pdf_path VARCHAR(255),
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- ALERTS TABLE
-- ====================================================
CREATE TABLE alerts (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    type ENUM('low_stock', 'overstock', 'expiring', 'sales_drop', 'prediction') NOT NULL,
    message TEXT NOT NULL,
    severity ENUM('info', 'warning', 'critical') NOT NULL DEFAULT 'warning',
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- AI PREDICTIONS TABLE
-- ====================================================
CREATE TABLE ai_predictions (
    prediction_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    prediction_type ENUM('restock', 'trend', 'stock_analysis') NOT NULL,
    predicted_value DECIMAL(15,2),
    confidence_score DECIMAL(5,2),
    days_remaining INT,
    recommended_qty INT,
    analysis_result TEXT,
    prediction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- CHATBOT LOGS TABLE
-- ====================================================
CREATE TABLE chatbot_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    user_message TEXT NOT NULL,
    bot_response TEXT NOT NULL,
    intent VARCHAR(100),
    confidence DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- NOTIFICATIONS TABLE
-- ====================================================
CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('info', 'success', 'warning', 'error') NOT NULL DEFAULT 'info',
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- AUDIT LOG TABLE
-- ====================================================
CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50),
    entity_id INT,
    details TEXT,
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================
-- INSERT USERS
-- ====================================================
INSERT INTO users (username, password, full_name, email, phone, role) VALUES
('admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'System Administrator', 'admin@smartims.com', '0112345678', 'admin'),
('staff1', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'John Staff', 'john@smartims.com', '0112345679', 'staff'),
('staff2', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Jane Staff', 'jane@smartims.com', '0112345680', 'staff'),
('manager1', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Mike Manager', 'mike@smartims.com', '0112345681', 'admin');

-- ====================================================
-- INSERT CATEGORIES
-- ====================================================
INSERT INTO categories (name, description) VALUES
('Dairy Products', 'Milk, cheese, yogurt and other dairy items'),
('Beverages', 'Soft drinks, juices, water and energy drinks'),
('Snacks', 'Chips, cookies, crackers and savory snacks'),
('Bakery', 'Bread, cakes, pastries and baked goods'),
('Fruits & Vegetables', 'Fresh fruits and vegetables'),
('Meat & Poultry', 'Fresh and frozen meat products'),
('Frozen Foods', 'Frozen meals, ice cream and frozen vegetables'),
('Canned Goods', 'Canned vegetables, fruits and ready meals'),
('Grains & Pasta', 'Rice, pasta, flour and cereal products'),
('Condiments', 'Sauces, spices and cooking ingredients'),
('Personal Care', 'Soap, shampoo, toothpaste and hygiene products'),
('Cleaning Supplies', 'Detergents, cleaners and household supplies'),
('Baby Products', 'Diapers, baby food and infant supplies'),
('Pet Supplies', 'Pet food and pet care products'),
('Household Items', 'Kitchenware, storage and home essentials');

-- ====================================================
-- INSERT 50+ PRODUCTS
-- ====================================================
INSERT INTO products (category_id, name, description, barcode, sku, unit_price, cost_price, reorder_level) VALUES
(1, 'Fresh Milk 1L', 'Fresh whole milk 1 liter', '10000001', 'SKU001', 1.50, 1.00, 20),
(1, 'Yogurt Plain 500g', 'Plain yogurt 500g', '10000002', 'SKU002', 2.00, 1.30, 15),
(1, 'Cheddar Cheese 200g', 'Matured cheddar cheese', '10000003', 'SKU003', 3.50, 2.40, 10),
(1, 'Butter 250g', 'Salted butter block', '10000004', 'SKU004', 2.80, 1.90, 10),
(1, 'Cream 200ml', 'Whipping cream', '10000005', 'SKU005', 2.20, 1.50, 8),
(2, 'Cola 355ml', 'Carbonated cola drink', '10000006', 'SKU006', 1.00, 0.60, 50),
(2, 'Orange Juice 1L', 'Fresh orange juice', '10000007', 'SKU007', 2.50, 1.70, 20),
(2, 'Water Bottle 500ml', 'Spring water', '10000008', 'SKU008', 0.80, 0.40, 100),
(2, 'Energy Drink 250ml', 'Energy drink', '10000009', 'SKU009', 2.00, 1.20, 30),
(2, 'Apple Juice 1L', 'Pure apple juice', '10000010', 'SKU010', 2.30, 1.60, 15),
(3, 'Potato Chips 150g', 'Classic salted chips', '10000011', 'SKU011', 1.80, 1.00, 40),
(3, 'Chocolate Cookies 200g', 'Chocolate chip cookies', '10000012', 'SKU012', 2.50, 1.60, 25),
(3, 'Peanuts Roasted 100g', 'Roasted salted peanuts', '10000013', 'SKU013', 1.20, 0.70, 30),
(3, 'Crackers 200g', 'Whole wheat crackers', '10000014', 'SKU014', 2.00, 1.30, 20),
(3, 'Granola Bar 50g', 'Honey oat granola bar', '10000015', 'SKU015', 1.50, 0.90, 35),
(4, 'White Bread 400g', 'Fresh white bread loaf', '10000016', 'SKU016', 1.80, 1.10, 20),
(4, 'Croissant 4pk', 'Butter croissants pack of 4', '10000017', 'SKU017', 3.00, 2.00, 10),
(4, 'Chocolate Cake 500g', 'Rich chocolate cake', '10000018', 'SKU018', 5.00, 3.50, 5),
(4, 'Bagels 4pk', 'Plain bagels pack of 4', '10000019', 'SKU019', 2.50, 1.70, 10),
(4, 'Muffin Blueberry', 'Blueberry muffin individual', '10000020', 'SKU020', 1.50, 0.90, 15),
(5, 'Bananas 1kg', 'Fresh bananas', '10000021', 'SKU021', 1.20, 0.70, 30),
(5, 'Apples 1kg', 'Red delicious apples', '10000022', 'SKU022', 2.00, 1.30, 25),
(5, 'Oranges 1kg', 'Fresh navel oranges', '10000023', 'SKU023', 1.80, 1.10, 25),
(5, 'Tomatoes 1kg', 'Ripe red tomatoes', '10000024', 'SKU024', 1.50, 0.90, 20),
(5, 'Lettuce Head', 'Iceberg lettuce', '10000025', 'SKU025', 1.00, 0.60, 15),
(6, 'Chicken Breast 500g', 'Boneless skinless chicken breast', '10000026', 'SKU026', 4.00, 2.80, 15),
(6, 'Beef Mince 500g', 'Lean beef mince', '10000027', 'SKU027', 5.00, 3.50, 10),
(6, 'Pork Chops 500g', 'Center cut pork chops', '10000028', 'SKU028', 4.50, 3.20, 10),
(6, 'Lamb Chops 500g', 'New Zealand lamb chops', '10000029', 'SKU029', 7.00, 5.00, 8),
(6, 'Turkey Breast 500g', 'Sliced turkey breast', '10000030', 'SKU030', 3.50, 2.50, 10),
(7, 'Vanilla Ice Cream 1L', 'Premium vanilla ice cream', '10000031', 'SKU031', 4.00, 2.80, 15),
(7, 'Frozen Pizza 300g', 'Margherita frozen pizza', '10000032', 'SKU032', 3.50, 2.40, 20),
(7, 'Frozen Peas 500g', 'Garden frozen peas', '10000033', 'SKU033', 1.80, 1.10, 15),
(7, 'Fish Fingers 250g', 'Breaded fish fingers', '10000034', 'SKU034', 3.00, 2.00, 12),
(7, 'Frozen Berries 400g', 'Mixed frozen berries', '10000035', 'SKU035', 3.50, 2.40, 10),
(8, 'Baked Beans 400g', 'Heinz baked beans in tomato sauce', '10000036', 'SKU036', 1.50, 0.90, 20),
(8, 'Tuna Chunks 185g', 'Tuna chunks in spring water', '10000037', 'SKU037', 2.00, 1.30, 15),
(8, 'Sweet Corn 340g', 'Canned sweet corn', '10000038', 'SKU038', 1.20, 0.70, 20),
(8, 'Soup Tomato 400g', 'Tomato soup canned', '10000039', 'SKU039', 1.30, 0.80, 15),
(8, 'Spaghetti Rings 400g', 'Spaghetti in tomato sauce', '10000040', 'SKU040', 1.20, 0.70, 20),
(9, 'Basmati Rice 1kg', 'Premium basmati rice', '10000041', 'SKU041', 3.00, 2.00, 25),
(9, 'Penne Pasta 500g', 'Dried penne pasta', '10000042', 'SKU042', 1.50, 0.90, 20),
(9, 'Wheat Flour 1kg', 'All purpose wheat flour', '10000043', 'SKU043', 1.20, 0.70, 30),
(9, 'Oats 500g', 'Rolled oats', '10000044', 'SKU044', 2.00, 1.30, 15),
(9, 'Cereal 375g', 'Breakfast cereal', '10000045', 'SKU045', 3.50, 2.40, 20),
(10, 'Ketchup 500ml', 'Tomato ketchup', '10000046', 'SKU046', 2.00, 1.30, 15),
(10, 'Mustard 200ml', 'Yellow mustard', '10000047', 'SKU047', 1.50, 0.90, 10),
(10, 'Olive Oil 500ml', 'Extra virgin olive oil', '10000048', 'SKU048', 5.00, 3.50, 10),
(10, 'Soy Sauce 250ml', 'Light soy sauce', '10000049', 'SKU049', 1.80, 1.10, 10),
(10, 'Salt 1kg', 'Table salt', '10000050', 'SKU050', 0.80, 0.40, 20),
(10, 'Black Pepper 50g', 'Ground black pepper', '10000051', 'SKU051', 1.50, 0.90, 10),
(11, 'Shampoo 400ml', 'Anti-dandruff shampoo', '10000052', 'SKU052', 4.00, 2.80, 15),
(11, 'Toothpaste 100ml', 'Whitening toothpaste', '10000053', 'SKU053', 3.00, 2.00, 20),
(11, 'Body Wash 500ml', 'Moisturizing body wash', '10000054', 'SKU054', 3.50, 2.40, 12),
(11, 'Hand Soap 250ml', 'Liquid hand soap', '10000055', 'SKU055', 1.80, 1.10, 20),
(12, 'Laundry Detergent 1L', 'Liquid laundry detergent', '10000056', 'SKU056', 5.00, 3.50, 15),
(12, 'Dish Soap 500ml', 'Liquid dish washing soap', '10000057', 'SKU057', 2.50, 1.60, 15),
(12, 'All Purpose Cleaner 750ml', 'Multi-surface cleaner', '10000058', 'SKU058', 3.00, 2.00, 10),
(12, 'Bleach 1L', 'Chlorine bleach', '10000059', 'SKU059', 1.80, 1.10, 10),
(13, 'Diapers Size 3 50pk', 'Disposable diapers size 3', '10000060', 'SKU060', 12.00, 8.50, 10),
(13, 'Baby Wipes 80pk', 'Sensitive baby wipes', '10000061', 'SKU061', 3.00, 2.00, 15),
(13, 'Baby Food 120g', 'Organic vegetable baby food', '10000062', 'SKU062', 1.50, 0.90, 20),
(13, 'Baby Lotion 200ml', 'Gentle baby lotion', '10000063', 'SKU063', 4.00, 2.80, 10);

-- ====================================================
-- INSERT INVENTORY
-- ====================================================
INSERT INTO inventory (product_id, quantity, min_quantity, max_quantity, expiry_date, batch_number, location) VALUES
(1, 45, 20, 200, '2026-06-15', 'B001', 'Aisle 1 Shelf A'),
(2, 30, 15, 150, '2026-06-10', 'B002', 'Aisle 1 Shelf B'),
(3, 18, 10, 100, '2026-07-20', 'B003', 'Aisle 1 Shelf C'),
(4, 22, 10, 100, '2026-08-01', 'B004', 'Aisle 1 Shelf D'),
(5, 15, 8, 80, '2026-06-25', 'B005', 'Aisle 1 Shelf E'),
(6, 120, 50, 500, NULL, 'B006', 'Aisle 2 Shelf A'),
(7, 35, 20, 200, '2026-06-05', 'B007', 'Aisle 2 Shelf B'),
(8, 200, 100, 800, NULL, 'B008', 'Aisle 2 Shelf C'),
(9, 55, 30, 300, NULL, 'B009', 'Aisle 2 Shelf D'),
(10, 28, 15, 150, '2026-06-20', 'B010', 'Aisle 2 Shelf E'),
(11, 80, 40, 400, NULL, 'B011', 'Aisle 3 Shelf A'),
(12, 45, 25, 250, NULL, 'B012', 'Aisle 3 Shelf B'),
(13, 60, 30, 300, NULL, 'B013', 'Aisle 3 Shelf C'),
(14, 35, 20, 200, NULL, 'B014', 'Aisle 3 Shelf D'),
(15, 70, 35, 300, NULL, 'B015', 'Aisle 3 Shelf E'),
(16, 40, 20, 200, '2026-06-08', 'B016', 'Aisle 4 Shelf A'),
(17, 15, 10, 80, NULL, 'B017', 'Aisle 4 Shelf B'),
(18, 8, 5, 50, '2026-06-30', 'B018', 'Aisle 4 Shelf C'),
(19, 20, 10, 100, NULL, 'B019', 'Aisle 4 Shelf D'),
(20, 30, 15, 120, NULL, 'B020', 'Aisle 4 Shelf E'),
(21, 50, 30, 250, NULL, 'B021', 'Aisle 5 Shelf A'),
(22, 40, 25, 200, NULL, 'B022', 'Aisle 5 Shelf B'),
(23, 35, 25, 200, NULL, 'B023', 'Aisle 5 Shelf C'),
(24, 30, 20, 150, NULL, 'B024', 'Aisle 5 Shelf D'),
(25, 20, 15, 100, NULL, 'B025', 'Aisle 5 Shelf E'),
(26, 25, 15, 120, '2026-06-12', 'B026', 'Aisle 6 Shelf A'),
(27, 18, 10, 100, '2026-06-18', 'B027', 'Aisle 6 Shelf B'),
(28, 12, 10, 80, '2026-06-22', 'B028', 'Aisle 6 Shelf C'),
(29, 10, 8, 60, '2026-06-28', 'B029', 'Aisle 6 Shelf D'),
(30, 20, 10, 100, '2026-07-05', 'B030', 'Aisle 6 Shelf E'),
(31, 25, 15, 120, '2026-09-01', 'B031', 'Aisle 7 Shelf A'),
(32, 35, 20, 200, '2026-08-15', 'B032', 'Aisle 7 Shelf B'),
(33, 30, 15, 150, '2026-10-01', 'B033', 'Aisle 7 Shelf C'),
(34, 20, 12, 100, '2026-08-20', 'B034', 'Aisle 7 Shelf D'),
(35, 15, 10, 80, '2026-11-01', 'B035', 'Aisle 7 Shelf E'),
(36, 40, 20, 200, '2027-01-01', 'B036', 'Aisle 8 Shelf A'),
(37, 30, 15, 150, '2027-06-01', 'B037', 'Aisle 8 Shelf B'),
(38, 35, 20, 200, '2027-03-01', 'B038', 'Aisle 8 Shelf C'),
(39, 25, 15, 120, '2027-04-01', 'B039', 'Aisle 8 Shelf D'),
(40, 30, 20, 200, '2027-02-01', 'B040', 'Aisle 8 Shelf E'),
(41, 45, 25, 250, NULL, 'B041', 'Aisle 9 Shelf A'),
(42, 35, 20, 200, NULL, 'B042', 'Aisle 9 Shelf B'),
(43, 50, 30, 300, NULL, 'B043', 'Aisle 9 Shelf C'),
(44, 25, 15, 120, NULL, 'B044', 'Aisle 9 Shelf D'),
(45, 30, 20, 200, '2026-07-15', 'B045', 'Aisle 9 Shelf E'),
(46, 25, 15, 150, '2027-05-01', 'B046', 'Aisle 10 Shelf A'),
(47, 15, 10, 80, '2027-08-01', 'B047', 'Aisle 10 Shelf B'),
(48, 12, 10, 80, '2027-06-01', 'B048', 'Aisle 10 Shelf C'),
(49, 18, 10, 100, '2027-09-01', 'B049', 'Aisle 10 Shelf D'),
(50, 40, 20, 200, NULL, 'B050', 'Aisle 10 Shelf E'),
(51, 20, 10, 80, '2027-04-01', 'B051', 'Aisle 10 Shelf F'),
(52, 30, 15, 150, '2027-07-01', 'B052', 'Aisle 11 Shelf A'),
(53, 40, 20, 200, '2027-08-01', 'B053', 'Aisle 11 Shelf B'),
(54, 25, 12, 120, '2027-06-01', 'B054', 'Aisle 11 Shelf C'),
(55, 30, 20, 150, NULL, 'B055', 'Aisle 11 Shelf D'),
(56, 20, 15, 120, NULL, 'B056', 'Aisle 12 Shelf A'),
(57, 25, 15, 120, NULL, 'B057', 'Aisle 12 Shelf B'),
(58, 18, 10, 80, NULL, 'B058', 'Aisle 12 Shelf C'),
(59, 15, 10, 80, NULL, 'B059', 'Aisle 12 Shelf D'),
(60, 10, 10, 60, NULL, 'B060', 'Aisle 13 Shelf A'),
(61, 22, 15, 100, '2027-05-01', 'B061', 'Aisle 13 Shelf B'),
(62, 30, 20, 150, '2026-12-01', 'B062', 'Aisle 13 Shelf C'),
(63, 18, 10, 80, '2027-06-01', 'B063', 'Aisle 13 Shelf D');

-- ====================================================
-- GENERATE 1000+ SALES RECORDS
-- ====================================================
DELIMITER $$
CREATE PROCEDURE generate_sales_data()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE sale_date DATE;
    DECLARE cust_name VARCHAR(100);
    DECLARE cust_email VARCHAR(100);
    DECLARE inv_num VARCHAR(50);
    DECLARE payment ENUM('cash', 'card', 'online');
    DECLARE total DECIMAL(12,2);
    DECLARE disc DECIMAL(10,2);
    DECLARE tax DECIMAL(10,2);
    DECLARE grand DECIMAL(12,2);
    DECLARE user_id INT;
    DECLARE product_count INT;
    DECLARE p_id INT;
    DECLARE qty INT;
    DECLARE price DECIMAL(10,2);
    DECLARE line_total DECIMAL(12,2);
    DECLARE j INT;
    DECLARE day_offset INT;

    WHILE i <= 1200 DO
        SET day_offset = FLOOR(RAND() * 180);
        SET sale_date = DATE_SUB(CURDATE(), INTERVAL day_offset DAY);
        SET cust_name = ELT(1 + FLOOR(RAND() * 20),
            'John Smith', 'Sarah Johnson', 'Michael Brown', 'Emma Wilson', 'James Taylor',
            'Olivia Davis', 'Robert Miller', 'Sophia Garcia', 'David Martinez', 'Isabella Anderson',
            'William Thomas', 'Mia Jackson', 'Joseph White', 'Charlotte Harris', 'Daniel Martin',
            'Amelia Thompson', 'Christopher Moore', 'Harper Clark', 'Andrew Lewis', 'Evelyn Walker');
        SET cust_email = CONCAT('customer', i, '@email.com');
        SET inv_num = CONCAT('INV-', DATE_FORMAT(sale_date, '%Y%m%d'), '-', LPAD(i, 4, '0'));
        SET payment = ELT(1 + FLOOR(RAND() * 3), 'cash', 'card', 'online');
        SET user_id = 1 + FLOOR(RAND() * 4);

        INSERT INTO sales (user_id, invoice_number, customer_name, customer_email, total_amount, discount, tax, grand_total, payment_method, sale_date)
        VALUES (user_id, inv_num, cust_name, cust_email, 0, 0, 0, 0, payment, sale_date);

        SET total = 0;
        SET product_count = 1 + FLOOR(RAND() * 8);

        SET j = 1;
        WHILE j <= product_count DO
            SET p_id = 1 + FLOOR(RAND() * 63);
            SET qty = 1 + FLOOR(RAND() * 10);
            SELECT unit_price INTO price FROM products WHERE product_id = p_id;
            SET line_total = price * qty;
            SET total = total + line_total;

            INSERT INTO sales_items (sale_id, product_id, quantity, unit_price, total_price)
            VALUES (i, p_id, qty, price, line_total);
            SET j = j + 1;
        END WHILE;

        SET disc = ROUND(RAND() * total * 0.1, 2);
        SET tax = ROUND((total - disc) * 0.08, 2);
        SET grand = total - disc + tax;

        UPDATE sales SET total_amount = total, discount = disc, tax = tax, grand_total = grand WHERE sale_id = i;
        INSERT INTO invoices (sale_id, invoice_number, invoice_date, status) VALUES (i, inv_num, sale_date, 'paid');

        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL generate_sales_data();
DROP PROCEDURE IF EXISTS generate_sales_data;

-- ====================================================
-- INSERT AI PREDICTIONS
-- ====================================================
INSERT INTO ai_predictions (product_id, prediction_type, predicted_value, confidence_score, days_remaining, recommended_qty, analysis_result) VALUES
(1, 'restock', 45.00, 0.92, 5, 50, 'Milk stock may finish in 5 days. Recommended restock: 50 units.'),
(2, 'restock', 30.00, 0.88, 7, 35, 'Yogurt stock may finish in 7 days. Recommended restock: 35 units.'),
(6, 'restock', 120.00, 0.95, 10, 100, 'Cola stock may finish in 10 days. Recommended restock: 100 units.'),
(8, 'restock', 200.00, 0.91, 15, 150, 'Water stock may finish in 15 days. Recommended restock: 150 units.'),
(11, 'restock', 80.00, 0.87, 8, 60, 'Chips stock may finish in 8 days. Recommended restock: 60 units.'),
(1, 'trend', 45000.00, 0.89, NULL, NULL, 'Upward trend detected for milk products.'),
(6, 'trend', 12000.00, 0.93, NULL, NULL, 'Stable trend for cola drinks.'),
(26, 'trend', 25000.00, 0.85, NULL, NULL, 'Seasonal upward trend for chicken.'),
(11, 'stock_analysis', 95.00, 0.90, NULL, NULL, 'Fast moving product - high turnover rate'),
(26, 'stock_analysis', 85.00, 0.88, NULL, NULL, 'Fast moving product - high turnover rate'),
(18, 'stock_analysis', 30.00, 0.75, NULL, NULL, 'Slow moving product - consider promotion'),
(48, 'stock_analysis', 20.00, 0.70, NULL, NULL, 'Dead stock risk - low turnover detected'),
(60, 'stock_analysis', 15.00, 0.65, NULL, NULL, 'Dead stock risk - consider discounting');

-- ====================================================
-- INSERT ALERTS
-- ====================================================
INSERT INTO alerts (product_id, type, message, severity) VALUES
(18, 'low_stock', 'Chocolate Cake is running low (8 units remaining)', 'warning'),
(29, 'low_stock', 'Lamb Chops stock is low (10 units remaining)', 'warning'),
(60, 'low_stock', 'Diapers stock is critically low (10 units remaining)', 'critical'),
(48, 'overstock', 'Olive Oil exceeds maximum stock level', 'info'),
(18, 'expiring', 'Chocolate Cake expires in 10 days', 'warning'),
(3, 'expiring', 'Cheddar Cheese expires in 2 months', 'info'),
(1, 'prediction', 'AI predicts Milk will need restock in 5 days', 'warning'),
(6, 'prediction', 'AI predicts Cola will need restock in 10 days', 'info');

-- ====================================================
-- INSERT NOTIFICATIONS
-- ====================================================
INSERT INTO notifications (user_id, title, message, type) VALUES
(1, 'Welcome to Smart IMS', 'Welcome to the Smart Inventory Management System', 'success'),
(1, 'AI Predictions Ready', 'AI predictions have been generated for all products', 'info'),
(1, 'Low Stock Alert', 'Multiple products are running low on stock', 'warning'),
(2, 'Welcome to Smart IMS', 'Welcome to the Smart Inventory Management System', 'success'),
(1, 'Daily Report Ready', 'Today sales report is ready for review', 'info');

-- ====================================================
-- INDEXES FOR PERFORMANCE
-- ====================================================
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_barcode ON products(barcode);
CREATE INDEX idx_inventory_product ON inventory(product_id);
CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_user ON sales(user_id);
CREATE INDEX idx_sales_items_sale ON sales_items(sale_id);
CREATE INDEX idx_sales_items_product ON sales_items(product_id);
CREATE INDEX idx_alerts_type ON alerts(type);
CREATE INDEX idx_alerts_read ON alerts(is_read);
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_ai_predictions_product ON ai_predictions(product_id);
CREATE INDEX idx_ai_predictions_type ON ai_predictions(prediction_type);
CREATE INDEX idx_audit_log_user ON audit_log(user_id);
CREATE INDEX idx_audit_log_action ON audit_log(action);
