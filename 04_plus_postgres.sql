-- 1. Vista: vw_order_summary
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
-- Maneja la lógica de negocio de aprobación única y cambio de estado
CREATE OR REPLACE PROCEDURE sp_register_payment(
    p_order_id INT,
    p_amount DECIMAL,
    p_method VARCHAR,
    p_status payment_status -- Usamos el tipo ENUM definido en el DDL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_approved_exists BOOLEAN;
    v_old_status order_status;
BEGIN
    -- Verificar si ya hay un pago aprobado
    SELECT EXISTS(
        SELECT 1 FROM payments WHERE order_id = p_order_id AND status = 'APPROVED'
    ) INTO v_approved_exists;

    IF v_approved_exists AND p_status = 'APPROVED' THEN
        RAISE EXCEPTION 'El pedido % ya tiene un pago aprobado.', p_order_id;
    END IF;

    -- Registrar el pago
    INSERT INTO payments (order_id, amount, payment_method, status)
    VALUES (p_order_id, p_amount, p_method, p_status);

    -- Si el pago se aprueba, actualizar orden e historial
    IF p_status = 'APPROVED' THEN
        SELECT current_status INTO v_old_status FROM orders WHERE id = p_order_id;
        
        UPDATE orders SET current_status = 'PAID' WHERE id = p_order_id;

        INSERT INTO order_status_history (order_id, from_status, to_status, changed_by)
        VALUES (p_order_id, v_old_status, 'PAID', 'POSTGRES_PROCEDURE');
    END IF;
END;
$$;

-- Ejemplo de ejecución:
-- CALL sp_register_payment(3, 500.00, 'Stripe', 'APPROVED');