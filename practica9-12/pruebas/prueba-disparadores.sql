\set ON_ERROR_STOP on
\pset pager off

BEGIN;

\echo 'PRUEBA 1: Rechazar inventario negativo'

DO $$
BEGIN
    BEGIN
        UPDATE producto
        SET stock_disponible = -10
        WHERE id_producto = 1;
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'PASS: %', SQLERRM;
        RETURN;
    END;

    RAISE EXCEPTION 'FAIL: Se permitio inventario negativo';
END;
$$;

\echo 'PRUEBA 2: Rechazar reduccion excesiva de precio'

DO $$
BEGIN
    BEGIN
        UPDATE producto
        SET precio_venta = 1
        WHERE id_producto = 1;
    EXCEPTION WHEN raise_exception THEN
        RAISE NOTICE 'PASS: %', SQLERRM;
        RETURN;
    END;

    RAISE EXCEPTION 'FAIL: Se permitio reduccion excesiva';
END;
$$;

\echo 'PRUEBA 3: Actualizacion permitida y auditoria'

UPDATE producto
SET precio_venta = 50
WHERE id_producto = 1;

SELECT id_producto, precio_venta
FROM producto
WHERE id_producto = 1;

SELECT id_producto,
       operacion,
       usuario,
       fecha,
       datos_anteriores->>'precio_venta' AS anterior,
       datos_nuevos->>'precio_venta' AS nuevo
FROM auditoria_producto;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM auditoria_producto
        WHERE id_producto = 1
        AND datos_nuevos->>'precio_venta' = '50.00'
    ) THEN
        RAISE EXCEPTION 'FAIL: Auditoria no registrada';
    END IF;

    RAISE NOTICE 'PASS: Auditoria registrada';
END;
$$;

\echo 'PRUEBA 4: Actualizacion sin cambios'

DO $$
DECLARE
    antes BIGINT;
    despues BIGINT;
BEGIN
    SELECT COUNT(*) INTO antes FROM auditoria_producto;

    UPDATE producto
    SET precio_venta = precio_venta
    WHERE id_producto = 1;

    SELECT COUNT(*) INTO despues FROM auditoria_producto;

    IF antes <> despues THEN
        RAISE EXCEPTION 'FAIL: Auditoria innecesaria';
    END IF;

    RAISE NOTICE 'PASS: No se auditan cambios inexistentes';
END;
$$;

\echo 'PRUEBA 5: Monto original de la compra'

SELECT id_compra, monto_total
FROM compra
WHERE id_compra = 1;

\echo 'PRUEBA 6: Modificar cantidad'

UPDATE detalle_compra
SET cantidad = 3
WHERE id_compra = 1
AND num_renglon = 1;

SELECT id_compra, monto_total
FROM compra
WHERE id_compra = 1;

DO $$
BEGIN
    IF (SELECT monto_total FROM compra
        WHERE id_compra = 1) IS DISTINCT FROM 160.00 THEN
        RAISE EXCEPTION 'FAIL: Total incorrecto';
    END IF;

    RAISE NOTICE 'PASS: Total actualizado a 160';
END;
$$;

\echo 'PRUEBA 7: Insertar detalle'

INSERT INTO detalle_compra (
    id_compra, num_renglon, id_producto,
    cantidad, precio_unitario
)
VALUES (1, 99, 1, 1, 45);

DO $$
BEGIN
    IF (SELECT monto_total FROM compra
        WHERE id_compra = 1) IS DISTINCT FROM 205.00 THEN
        RAISE EXCEPTION 'FAIL: Total incorrecto';
    END IF;

    RAISE NOTICE 'PASS: Total actualizado a 205';
END;
$$;

\echo 'PRUEBA 8: Eliminar detalle'

DELETE FROM detalle_compra
WHERE id_compra = 1
AND num_renglon = 99;

DO $$
BEGIN
    IF (SELECT monto_total FROM compra
        WHERE id_compra = 1) IS DISTINCT FROM 160.00 THEN
        RAISE EXCEPTION 'FAIL: Total incorrecto';
    END IF;

    RAISE NOTICE 'PASS: Total restaurado a 160';
END;
$$;

ROLLBACK;

\echo 'VERIFICACION FINAL'

SELECT id_compra, monto_total
FROM compra
WHERE id_compra = 1;

SELECT id_producto, precio_venta, stock_disponible
FROM producto
WHERE id_producto = 1;

SELECT COUNT(*) AS registros_auditoria
FROM auditoria_producto;
