-- Inserción de Clientes
INSERT INTO customers (full_name, email) VALUES 
('Alice Wonder', 'alice@example.com'), 
('Bob Builder', 'bob@example.com'), 
('Charlie Day', 'charlie@example.com'), 
('Diana Prince', 'diana@example.com'), 
('Erik Lensherr', 'erik@example.com');

-- Inserción de Vendedores
INSERT INTO sellers (store_name, contact_email) VALUES 
('DevTemplates', 'sales@dev.com'), 
('MentorPro', 'help@mentor.com'), 
('AuditMaster', 'info@audit.com');

-- Inserción de Categorías
INSERT INTO categories (name) VALUES ('Templates'), ('Mentorship'), ('Audits'), ('Support'), ('Software');

-- Inserción de Productos
INSERT INTO products (seller_id, category_id, name, price) VALUES 
(1, 1, 'React Dashboard', 49.99), 
(1, 1, 'Vue Landing Page', 29.99),
(2, 2, '1h Mentorship Session', 100.00), 
(3, 3, 'Security Audit', 500.00),
(1, 5, 'SaaS Boilerplate', 150.00);

-- Inserción de Pedidos
INSERT INTO orders (customer_id, total_amount, current_status) VALUES 
(1, 79.98, 'PAID'), 
(2, 100.00, 'PAID'), 
(3, 500.00, 'CREATED');

-- Inserción de Items del Pedido
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 49.99), (1, 2, 1, 29.99), 
(2, 3, 1, 100.00), 
(3, 4, 1, 500.00);

-- Inserción de Pagos (Simulando reintentos)
INSERT INTO payments (order_id, status, amount, payment_method) VALUES 
(1, 'FAILED', 79.98, 'Credit Card'), 
(1, 'APPROVED', 79.98, 'Credit Card'),
(2, 'APPROVED', 100.00, 'PayPal');

-- Historial de Estados
INSERT INTO order_status_history (order_id, from_status, to_status, changed_by) VALUES 
(1, 'CREATED', 'PAID', 'System_Webhook'),
(2, 'CREATED', 'PAID', 'System_Webhook');

-- Ejemplo de UPDATE/DELETE para pruebas de integridad
UPDATE products SET stock = stock - 1 WHERE id = 1;
-- DELETE FROM orders WHERE id = 1; -- Esto probará el ON DELETE CASCADE en order_items