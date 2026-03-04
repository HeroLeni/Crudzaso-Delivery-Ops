USE crudzaso_cdo;

-- Inserción de datos (Seeds)
INSERT INTO customers (full_name, email) VALUES 
('Alice Wonder', 'alice@example.com'), ('Bob Builder', 'bob@example.com'), 
('Charlie Day', 'charlie@example.com'), ('Diana Prince', 'diana@example.com'), ('Erik Lensherr', 'erik@example.com');

INSERT INTO sellers (store_name, contact_email) VALUES ('DevTemplates', 'sales@dev.com'), ('MentorPro', 'help@mentor.com'), ('AuditMaster', 'info@audit.com');
INSERT INTO categories (name) VALUES ('Templates'), ('Mentorship'), ('Audits'), ('Support'), ('Software');

INSERT INTO products (seller_id, category_id, name, price) VALUES 
(1, 1, 'React Dashboard', 49.99), (1, 1, 'Vue Landing Page', 29.99),
(2, 2, '1h Mentory Session', 100.00), (3, 3, 'Security Audit', 500.00),
(1, 5, 'SaaS Boilerplate', 150.00);

INSERT INTO orders (customer_id, total_amount, current_status) VALUES (1, 79.98, 'PAID'), (2, 100.00, 'PAID'), (3, 500.00, 'CREATED');
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (1, 1, 1, 49.99), (1, 2, 1, 29.99), (2, 3, 1, 100.00), (3, 4, 1, 500.00);

INSERT INTO payments (order_id, status, amount, payment_method) VALUES (1, 'FAILED', 79.98, 'Credit Card'), (1, 'APPROVED', 79.98, 'Credit Card'), (2, 'APPROVED', 100.00, 'PayPal');

-- CONSULTAS AVANZADAS MYSQL --

-- 1. Resumen por pedido (3+ tablas)
SELECT o.id as order_id, c.full_name as customer, COUNT(oi.id) as total_items, o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id, c.full_name, o.total_amount;

-- 2. Top 3 productos más vendidos (Cantidad e Ingresos)
SELECT p.name, SUM(oi.quantity) as qty, SUM(oi.quantity * oi.unit_price) as revenue
FROM products p
JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.name
ORDER BY revenue DESC LIMIT 3;

-- 3. Último estado real de cada pedido (Uso de CTE en MySQL 8)
WITH LatestStatus AS (
    SELECT order_id, to_status, changed_at,
           ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY changed_at DESC) as rn
    FROM order_status_history
)
SELECT order_id, to_status, changed_at
FROM LatestStatus
WHERE rn = 1;

-- 4. Ranking mensual de clientes por gasto
SELECT 
    DATE_FORMAT(o.created_at, '%Y-%m') as mes,
    c.full_name,
    SUM(o.total_amount) as total,
    RANK() OVER(PARTITION BY DATE_FORMAT(o.created_at, '%Y-%m') ORDER BY SUM(o.total_amount) DESC) as ranking
FROM orders o
JOIN customers c ON o.customer_id = c.id
GROUP BY mes, c.full_name;