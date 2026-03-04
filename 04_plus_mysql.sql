USE crudzaso_cdo;

-- 1. Vista: vw_order_summary
-- Muestra el resumen operativo para el dashboard de Delivery Ops
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT 
    o.id AS order_id, 
    c.full_name AS customer_name, 
    o.current_status AS status, 
    o.total_amount, 
    p.created_at AS approved_payment_date
FROM orders o
JOIN customers c ON o.customer_id = c.id
LEFT JOIN payments p ON o.id = p.order_id AND p.status = 'APPROVED';

-- 2. Stored Procedure: sp_register_payment
-- Automatiza la validación de un solo pago aprobado y actualiza el pedido
DELIMITER //

CREATE PROCEDURE sp_register_payment(
    IN p_order_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_method VARCHAR(50),
    IN p_status VARCHAR(20)
)
BEGIN
    DECLARE v_approved_count INT;
    DECLARE v_old_status VARCHAR(20);

    -- Verificar si ya hay un pago aprobado
    SELECT COUNT(*) INTO v_approved_count 
    FROM payments 
    WHERE order_id = p_order_id AND status = 'APPROVED';

    -- Si se intenta aprobar un segundo pago, lanzar error
    IF v_approved_count > 0 AND p_status = 'APPROVED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Error: Ya existe un pago aprobado para este pedido.';
    ELSE
        -- Registrar el pago
        INSERT INTO payments (order_id, amount, payment_method, status)
        VALUES (p_order_id, p_amount, p_method, p_status);

        -- Si el pago es aprobado, actualizar la orden y el historial
        IF p_status = 'APPROVED' THEN
            SELECT current_status INTO v_old_status FROM orders WHERE id = p_order_id;
            
            UPDATE orders SET current_status = 'PAID' WHERE id = p_order_id;

            INSERT INTO order_status_history (order_id, from_status, to_status, changed_by)
            VALUES (p_order_id, v_old_status, 'PAID', 'SYSTEM_PROCEDURE');
        END IF;
    END IF;
END //

DELIMITER ;

-- Ejemplo de uso del procedimiento:
-- CALL sp_register_payment(3, 500.00, 'Transferencia', 'APPROVED');