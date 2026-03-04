USE crudzaso_cdo;

-- A) REPORTES DE OPERACIÓN

-- 1. Resumen por pedido: order_id, customer, total_items, total_amount
SELECT 
    o.id AS order_id, 
    c.full_name AS customer, 
    COUNT(oi.id) AS total_items, 
    o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.id
JOIN order_items oi ON o.id = oi.order_id
GROUP BY o.id, c.full_name, o.total_amount;

-- 2. Top 3 productos más vendidos (por cantidad e ingresos)
SELECT 
    p.name AS product, 
    SUM(oi.quantity) AS total_qty, 
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
JOIN order_items oi ON p.id = oi.product_id
JOIN orders o ON oi.order_id = o.id
GROUP BY p.id, p.name
ORDER BY total_revenue DESC
LIMIT 3;

-- 3. Top 3 sellers por ingresos en pedidos pagados (pago aprobado)
SELECT 
    s.store_name, 
    SUM(oi.quantity * oi.unit_price) AS approved_revenue
FROM sellers s
JOIN products p ON s.id = p.seller_id
JOIN order_items oi ON p.id = oi.product_id
JOIN payments pay ON oi.order_id = pay.order_id
WHERE pay.status = 'APPROVED'
GROUP BY s.id, s.store_name
ORDER BY approved_revenue DESC
LIMIT 3;

-- 4. Clientes frecuentes (2+ pedidos pagados y total gastado)
SELECT 
    c.full_name, 
    COUNT(DISTINCT o.id) AS paid_orders, 
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN payments p ON o.id = p.order_id
WHERE p.status = 'APPROVED'
GROUP BY c.id, c.full_name
HAVING paid_orders >= 2;

-- 5. Inconsistencias: Pedidos con pago aprobado pero status de orden no corresponde
-- (Ejemplo: Pedido que sigue en CREATED pero ya tiene un APPROVED payment)
SELECT 
    o.id AS order_id, 
    o.current_status AS order_status, 
    p.status AS payment_status
FROM orders o
JOIN payments p ON o.id = p.order_id
WHERE p.status = 'APPROVED' AND o.current_status != 'PAID';

-- B) AVANZADAS

-- 6. Productos nunca vendidos
SELECT p.id, p.name
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
WHERE oi.id IS NULL;

-- 7. Promedio de ticket por categoría
SELECT 
    cat.name AS category, 
    AVG(o.total_amount) AS avg_ticket
FROM categories cat
JOIN products p ON cat.id = p.category_id
JOIN order_items oi ON p.id = oi.product_id
JOIN orders o ON oi.order_id = o.id
JOIN payments pay ON o.id = pay.order_id
WHERE pay.status = 'APPROVED'
GROUP BY cat.id, cat.name;