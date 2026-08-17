-- 1. DATABASE SETUP
CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- 2. TABLE CREATION
-- Customers table
CREATE TABLE customers (
    customer_id     INT PRIMARY KEY AUTO_INCREMENT,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100) UNIQUE NOT NULL,
    phone           VARCHAR(15),
    city            VARCHAR(50),
    created_at      DATE DEFAULT (CURRENT_DATE)
);

-- Categories table
CREATE TABLE categories (
    category_id     INT PRIMARY KEY AUTO_INCREMENT,
    category_name   VARCHAR(50) NOT NULL UNIQUE
);

-- Products table
CREATE TABLE products (
    product_id      INT PRIMARY KEY AUTO_INCREMENT,
    product_name    VARCHAR(100) NOT NULL,
    category_id     INT,
    price           DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity  INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Orders table
CREATE TABLE orders (
    order_id        INT PRIMARY KEY AUTO_INCREMENT,
    customer_id     INT,
    order_date      DATE DEFAULT (CURRENT_DATE),
    status          VARCHAR(20) DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Order Items table (junction table for many-to-many: orders <-> products)
CREATE TABLE order_items (
    order_item_id   INT PRIMARY KEY AUTO_INCREMENT,
    order_id        INT,
    product_id      INT,
    quantity        INT NOT NULL CHECK (quantity > 0),
    unit_price      DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Payments table
CREATE TABLE payments (
    payment_id      INT PRIMARY KEY AUTO_INCREMENT,
    order_id        INT,
    payment_method  VARCHAR(20), -- Card, Cash on Delivery, Wallet
    amount_paid     DECIMAL(10,2) NOT NULL,
    payment_date    DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 3. SAMPLE DATA
-- Customers
INSERT INTO customers (first_name, last_name, email, phone, city) VALUES
('Ali', 'Khan', 'ali.khan@email.com', '03001234567', 'Karachi'),
('Sara', 'Ahmed', 'sara.ahmed@email.com', '03007654321', 'Lahore'),
('Bilal', 'Hussain', 'bilal.h@email.com', '03009988776', 'Islamabad'),
('Ayesha', 'Malik', 'ayesha.m@email.com', '03011223344', 'Karachi');

-- Categories
INSERT INTO categories (category_name) VALUES
('Electronics'),
('Clothing'),
('Groceries'),
('Books');

-- Products
INSERT INTO products (product_name, category_id, price, stock_quantity) VALUES
('Wireless Mouse', 1, 1200.00, 50),
('Bluetooth Headphones', 1, 3500.00, 30),
('Men T-Shirt', 2, 900.00, 100),
('Women Kurti', 2, 1500.00, 60),
('Rice 5kg', 3, 950.00, 40),
('Cooking Oil 1L', 3, 550.00, 70),
('Novel - Fiction', 4, 700.00, 25),
('Notebook Pack', 4, 300.00, 80);

-- Orders
INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2025-01-10', 'Delivered'),
(2, '2025-01-12', 'Shipped'),
(1, '2025-02-05', 'Pending'),
(3, '2025-02-10', 'Delivered'),
(4, '2025-02-15', 'Cancelled');

-- Order Items
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 2, 1200.00),
(1, 3, 1, 900.00),
(2, 2, 1, 3500.00),
(3, 5, 3, 950.00),
(4, 7, 2, 700.00),
(4, 8, 1, 300.00),
(5, 4, 1, 1500.00);

-- Payments
INSERT INTO payments (order_id, payment_method, amount_paid, payment_date) VALUES
(1, 'Card', 3300.00, '2025-01-10'),
(2, 'Cash on Delivery', 3500.00, '2025-01-12'),
(4, 'Wallet', 1700.00, '2025-02-10');

-- 4. BASIC QUERIES
-- List all customers from Karachi
SELECT * FROM customers
WHERE city = 'Karachi';

-- List all products under 1000 price, sorted cheapest first
SELECT product_name, price
FROM products
WHERE price < 1000
ORDER BY price ASC;

-- Count how many products exist in each category
SELECT c.category_name, COUNT(p.product_id) AS total_products
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_name;

-- Find total number of orders placed by each customer
SELECT cu.first_name, cu.last_name, COUNT(o.order_id) AS total_orders
FROM customers cu
LEFT JOIN orders o ON cu.customer_id = o.customer_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name;


-- Full order details: customer + product + quantity + total price
SELECT
    o.order_id,
    cu.first_name,
    cu.last_name,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM orders o
JOIN customers cu ON o.customer_id = cu.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
ORDER BY o.order_id;

-- Total revenue per order
SELECT
    o.order_id,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id;

-- Total revenue generated overall (excluding cancelled orders)
SELECT SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status != 'Cancelled';

-- Best-selling product (by quantity sold)
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC
LIMIT 1;

-- Customers who spent more than the average order value (subquery)
SELECT cu.first_name, cu.last_name, order_totals.order_total
FROM customers cu
JOIN (
    SELECT o.customer_id, o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id
) AS order_totals ON cu.customer_id = order_totals.customer_id
WHERE order_totals.order_total > (
    SELECT AVG(oi.quantity * oi.unit_price)
    FROM order_items oi
);

-- Products that have never been ordered
SELECT p.product_name
FROM products p
WHERE p.product_id NOT IN (
    SELECT DISTINCT product_id FROM order_items
);

-- Orders with no payment recorded yet (pending payment)
SELECT o.order_id, o.status
FROM orders o
LEFT JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.payment_id IS NULL;


-- VIEW EXAMPLE (reusable saved query)

CREATE VIEW order_summary AS
SELECT
    o.order_id,
    cu.first_name,
    cu.last_name,
    o.order_date,
    o.status,
    SUM(oi.quantity * oi.unit_price) AS total_amount
FROM orders o
JOIN customers cu ON o.customer_id = cu.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, cu.first_name, cu.last_name, o.order_date, o.status;

-- Use the view
SELECT * FROM order_summary
ORDER BY order_date;


-- Update stock after a sale (example for product_id = 1)
UPDATE products
SET stock_quantity = stock_quantity - 2
WHERE product_id = 1;

-- Cancel an order
UPDATE orders
SET status = 'Cancelled'
WHERE order_id = 3;
