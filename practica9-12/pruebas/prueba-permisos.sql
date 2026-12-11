\set ON_ERROR_STOP on

BEGIN;

SET ROLE rol_consulta;

\echo 'Consulta autorizada'

SELECT * FROM vista_clientes_publicos LIMIT 5;

\echo 'Consulta prohibida'

DO $$
BEGIN
    BEGIN
        PERFORM telefono_whatsapp FROM cliente;
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS: Tabla original protegida';
        RETURN;
    END;

    RAISE EXCEPTION 'FAIL: Acceso indebido';
END;
$$;

RESET ROLE;

SET ROLE rol_aplicacion;

\echo 'Escritura directa prohibida'

DO $$
BEGIN
    BEGIN
        UPDATE producto
        SET stock_disponible = 100
        WHERE id_producto = 1;
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'PASS: UPDATE directo prohibido';
        RETURN;
    END;

    RAISE EXCEPTION 'FAIL: Escritura directa permitida';
END;
$$;

\echo 'Procedimiento autorizado'

CALL registrar_compra(2, 1, 1);

RESET ROLE;

SELECT COUNT(*) AS compras FROM compra;

DO $$
BEGIN
    IF (SELECT COUNT(*) FROM compra) <> 15
    OR (SELECT stock_disponible FROM producto
        WHERE id_producto = 1) IS DISTINCT FROM 14 THEN
        RAISE EXCEPTION 'FAIL: Procedimiento autorizado incorrecto';
    END IF;

    RAISE NOTICE 'PASS: Escritura mediante procedimiento';
END;
$$;

ROLLBACK;
