\set ON_ERROR_STOP on
\pset pager off

\echo 'Vista de reporte'
SELECT * FROM vista_reporte_compras;

\echo 'Vista de seguridad'
SELECT * FROM vista_clientes_publicos;

\echo 'Vista actualizable'
BEGIN;

SELECT * FROM vista_productos_editables
WHERE id_producto = 1;

UPDATE vista_productos_editables
SET precio_venta = 50
WHERE id_producto = 1;

SELECT id_producto, nombre, precio_venta
FROM producto
WHERE id_producto = 1;

ROLLBACK;

\echo 'Comprobacion de restauracion'
SELECT id_producto, nombre, precio_venta
FROM producto
WHERE id_producto = 1;

\echo 'Roles existentes'
SELECT rolname
FROM pg_roles
WHERE rolname NOT LIKE 'pg_%'
ORDER BY rolname;
