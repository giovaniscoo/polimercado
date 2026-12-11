\set ON_ERROR_STOP on
\pset pager off

BEGIN;

\echo 'ESTADO INICIAL'

SELECT COUNT(*) AS compras FROM compra;
SELECT COUNT(*) AS detalles FROM detalle_compra;

SELECT id_producto, stock_disponible
FROM producto WHERE id_producto = 1;

\echo 'PRUEBA 1: Compra valida'

CALL registrar_compra(2, 1, 2);

SELECT COUNT(*) AS compras FROM compra;
SELECT COUNT(*) AS detalles FROM detalle_compra;

SELECT id_producto, stock_disponible
FROM producto WHERE id_producto = 1;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM compra) <> 15
    OR (SELECT COUNT(*) FROM detalle_compra) <> 24
    OR (SELECT stock_disponible FROM producto
        WHERE id_producto = 1) IS DISTINCT FROM 13
    THEN
        RAISE EXCEPTION 'FAIL: Compra incorrecta';
    END IF;

    RAISE NOTICE 'PASS: Compra registrada correctamente';
END;
$$;

\echo 'PRUEBA 2: Inventario insuficiente'

DO $$
DECLARE
    compras_antes BIGINT;
    detalles_antes BIGINT;
    stock_antes INT;
    rechazado BOOLEAN := FALSE;
BEGIN
    SELECT COUNT(*) INTO compras_antes FROM compra;
    SELECT COUNT(*) INTO detalles_antes FROM detalle_compra;

    SELECT stock_disponible INTO stock_antes
    FROM producto WHERE id_producto = 1;

    BEGIN
        CALL registrar_compra(2, 1, 99999);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE 'Inventario insuficiente%' THEN
            RAISE;
        END IF;
        rechazado := TRUE;
        RAISE NOTICE 'Rechazo esperado: %', SQLERRM;
    END;

    IF NOT rechazado
    OR compras_antes <> (SELECT COUNT(*) FROM compra)
    OR detalles_antes <> (SELECT COUNT(*) FROM detalle_compra)
    OR stock_antes IS DISTINCT FROM (
        SELECT stock_disponible FROM producto
        WHERE id_producto = 1
    ) THEN
        RAISE EXCEPTION 'FAIL: Operacion no atomica';
    END IF;

    RAISE NOTICE 'PASS: Sin modificaciones parciales';
END;
$$;

\echo 'PRUEBA 3: Reabastecimiento'

CALL reabastecer_producto(1, 10);

SELECT id_producto, stock_disponible
FROM producto WHERE id_producto = 1;

DO $$
BEGIN
    IF (SELECT stock_disponible FROM producto
        WHERE id_producto = 1) IS DISTINCT FROM 23 THEN
        RAISE EXCEPTION 'FAIL: Inventario incorrecto';
    END IF;

    RAISE NOTICE 'PASS: Reabastecimiento correcto';
END;
$$;

\echo 'PRUEBA 4: Reabastecimiento negativo'

DO $$
BEGIN
    BEGIN
        CALL reabastecer_producto(1, -10);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'La cantidad debe ser positiva' THEN
            RAISE;
        END IF;
        RAISE NOTICE 'PASS: %', SQLERRM;
        RETURN;
    END;

    RAISE EXCEPTION 'FAIL: Cantidad negativa permitida';
END;
$$;

ROLLBACK;

\echo 'ESTADO FINAL'

SELECT COUNT(*) AS compras FROM compra;
SELECT COUNT(*) AS detalles FROM detalle_compra;

SELECT id_producto, stock_disponible
FROM producto WHERE id_producto = 1;
