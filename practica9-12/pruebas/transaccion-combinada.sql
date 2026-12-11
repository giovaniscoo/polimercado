\set ON_ERROR_STOP on
\pset pager off

BEGIN;

\echo === ESTADO INICIAL ===

CREATE TEMP TABLE productos_originales
ON COMMIT DROP AS
SELECT * FROM producto;

SELECT COUNT(*) AS productos_antes
FROM producto;

\echo === INSERT SELECT ===

INSERT INTO producto (
    id_vendedor,
    id_escuela,
    nombre,
    precio_costo,
    precio_venta,
    stock_disponible,
    es_global,
    imagen_url,
    id_categoria
)
SELECT
    id_vendedor,
    id_escuela,
    'PRODUCTO_TEMPORAL_TRANSACCION',
    precio_costo,
    precio_venta,
    stock_disponible,
    es_global,
    imagen_url,
    id_categoria
FROM producto
WHERE id_producto = 1;

SELECT COUNT(*) AS productos_despues_insert
FROM producto;

\echo === UPDATE ===

UPDATE producto
SET stock_disponible = stock_disponible + 10
WHERE nombre = 'PRODUCTO_TEMPORAL_TRANSACCION';

SELECT id_producto, nombre, stock_disponible
FROM producto
WHERE nombre = 'PRODUCTO_TEMPORAL_TRANSACCION';

\echo === DELETE CON SUBCONSULTA ===

DELETE FROM producto
WHERE id_producto IN (
    SELECT id_producto
    FROM producto
    WHERE nombre = 'PRODUCTO_TEMPORAL_TRANSACCION'
);

SELECT COUNT(*) AS productos_despues_delete
FROM producto;

\echo === VERIFICACION DE INTEGRIDAD ===

DO $$
BEGIN
    IF EXISTS (
        SELECT * FROM producto
        EXCEPT ALL
        SELECT * FROM productos_originales
    ) OR EXISTS (
        SELECT * FROM productos_originales
        EXCEPT ALL
        SELECT * FROM producto
    ) THEN
        RAISE EXCEPTION 'FAIL: Los productos originales cambiaron';
    END IF;

    RAISE NOTICE 'PASS: Sin perdida ni duplicacion de productos';
END;
$$;

ROLLBACK;

\echo === ESTADO FINAL ===

SELECT COUNT(*) AS productos_finales
FROM producto;

SELECT COUNT(*) AS auditorias_finales
FROM auditoria_producto;
