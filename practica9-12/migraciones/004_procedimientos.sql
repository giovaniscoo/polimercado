BEGIN;

CREATE OR REPLACE PROCEDURE registrar_compra(
    p_cliente INT,
    p_producto INT,
    p_cantidad INT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
    v_precio NUMERIC(10,2);
    v_stock INT;
    v_compra INT;
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION 'La cantidad debe ser positiva';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM cliente
        WHERE id_cliente = p_cliente
    ) THEN
        RAISE EXCEPTION 'El cliente no existe';
    END IF;

    SELECT precio_venta, stock_disponible
    INTO v_precio, v_stock
    FROM producto
    WHERE id_producto = p_producto
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;

    IF v_stock < p_cantidad THEN
        RAISE EXCEPTION
        'Inventario insuficiente. Disponible: %, solicitado: %',
        v_stock, p_cantidad;
    END IF;

    INSERT INTO compra (
        id_cliente,
        monto_total,
        estado_pago
    )
    VALUES (
        p_cliente,
        v_precio * p_cantidad,
        'Pendiente'
    )
    RETURNING id_compra INTO v_compra;

    INSERT INTO detalle_compra (
        id_compra,
        num_renglon,
        id_producto,
        cantidad,
        precio_unitario
    )
    VALUES (
        v_compra, 1, p_producto,
        p_cantidad, v_precio
    );

    UPDATE producto
    SET stock_disponible =
        stock_disponible - p_cantidad
    WHERE id_producto = p_producto;

    RAISE NOTICE
    'Compra % registrada correctamente. Total: %',
    v_compra, v_precio * p_cantidad;
END;
$$;

CREATE OR REPLACE PROCEDURE reabastecer_producto(
    p_producto INT,
    p_cantidad INT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE EXCEPTION
        'La cantidad debe ser positiva';
    END IF;

    UPDATE producto
    SET stock_disponible =
        stock_disponible + p_cantidad
    WHERE id_producto = p_producto;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'El producto no existe';
    END IF;

    RAISE NOTICE
    'Inventario actualizado correctamente';
END;
$$;

REVOKE EXECUTE ON PROCEDURE
registrar_compra(INT, INT, INT) FROM PUBLIC;

REVOKE EXECUTE ON PROCEDURE
reabastecer_producto(INT, INT) FROM PUBLIC;

COMMIT;
