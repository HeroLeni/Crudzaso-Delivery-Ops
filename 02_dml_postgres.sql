-- Customers
INSERT INTO customers (full_name, email) VALUES 
('Alice Wonder', 'alice@example.com'), ('Bob Builder', 'bob@example.com'), 
('Charlie Day', 'charlie@example.com'), ('Diana Prince', 'diana@example.com'), ('Erik Lensherr', 'erik@example.com');

-- Sellers & Categories
INSERT INTO sellers (store_name, contact_email) VALUES ('DevTemplates', 'sales@dev.com'), ('MentorPro', 'help@mentor.com'), ('AuditMaster', 'info@audit.com');
INSERT INTO categories (name) VALUES ('Templates'), ('Mentorship'), ('Audits'), ('Support'), ('Software');

-- Products
INSERT INTO products (seller_id, category_id, name, price) VALUES 
(1, 1, 'React Dashboard', 49.99), (1, 1, 'Vue Landing Page', 29.99),
(2, 2, '1h Mentory Session', 100.00), (3, 3, 'Security Audit', 500.00),
(1, 5, 'SaaS Boilerplate', 150.00);

-- Orders & Items
INSERT INTO orders (customer_id, total_amount, current_status) VALUES (1, 79.98, 'PAID'), (2, 100.00, 'PAID'), (3, 500.00, 'CREATED');
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 49.99), (1, 2, 1, 29.99), (2, 3, 1, 100.00), (3, 4, 1, 500.00);

-- Payments (Simulando reintentos)
INSERT INTO payments (order_id, status, amount, payment_method) VALUES 
(1, 'FAILED', 79.98, 'Credit Card'), 
(1, 'APPROVED', 79.98, 'Credit Card'),
(2, 'APPROVED', 100.00, 'PayPal');

-- History
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by) VALUES 
(1, 'CREATED', 'PAID', 'System_Payment_Webhook'),
(2, 'CREATED', 'PAID', 'System_Payment_Webhook');