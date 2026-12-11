\set ON_ERROR_STOP on
\pset pager off
\timing on

BEGIN;

\echo '1. Cantidad original de productos'

SELECT COUNT(*) FROM producto;

\echo '2. Generacion de 100000 productos sinteticos'

INSERT INTO producto (
    id_vendedor,
    id_escuela,
    id_categoria,
    nombre,
    precio_costo,
    precio_venta,
    stock_disponible
)
SELECT
    1,
    8,
    1 + (n % 6),
    'Producto rendimiento ' || n,
    20,
    50 + (n % 1000),
    10
FROM generate_series(1,100000) AS n;

ANALYZE producto;

SELECT COUNT(*) AS total_productos
FROM producto;

\echo '3. Consulta SIN indice'

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM producto
WHERE nombre = 'Producto rendimiento 99999';

\echo '4. Creacion del indice'

CREATE INDEX idx_producto_nombre
ON producto(nombre);

ANALYZE producto;

\echo '5. Misma consulta CON indice'

EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM producto
WHERE nombre = 'Producto rendimiento 99999';

\echo '6. Tamano del indice'

SELECT
    pg_size_pretty(
        pg_relation_size('idx_producto_nombre')
    ) AS tamano_indice,
    pg_relation_size('idx_producto_nombre')
        AS bytes;

\echo '7. Consulta que no aprovecha el indice'

EXPLAIN (ANALYZE, BUFFERS)
SELECT AVG(precio_venta)
FROM producto;

\echo '8. Insercion masiva SIN indice'

DROP INDEX idx_producto_nombre;

SAVEPOINT carga_sin_indice;

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO producto (
    id_vendedor,
    id_escuela,
    id_categoria,
    nombre,
    precio_costo,
    precio_venta,
    stock_disponible
)
SELECT
    1, 8, 1,
    'Carga adicional ' || n,
    20, 50, 10
FROM generate_series(1,10000) AS n;

ROLLBACK TO carga_sin_indice;

\echo '9. Insercion masiva CON indice'

CREATE INDEX idx_producto_nombre
ON producto(nombre);

SAVEPOINT carga_con_indice;

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO producto (
    id_vendedor,
    id_escuela,
    id_categoria,
    nombre,
    precio_costo,
    precio_venta,
    stock_disponible
)
SELECT
    1, 8, 1,
    'Carga adicional ' || n,
    20, 50, 10
FROM generate_series(1,10000) AS n;

ROLLBACK TO carga_con_indice;

\echo '10. Costo de disparadores en 100000 filas'

SAVEPOINT prueba_triggers;

EXPLAIN (ANALYZE, BUFFERS)
UPDATE producto
SET stock_disponible = stock_disponible + 1
WHERE nombre LIKE 'Producto rendimiento %';

ROLLBACK TO prueba_triggers;

\echo '11. Misma actualizacion sin disparadores de usuario'

ALTER TABLE producto DISABLE TRIGGER USER;

EXPLAIN (ANALYZE, BUFFERS)
UPDATE producto
SET stock_disponible = stock_disponible + 1
WHERE nombre LIKE 'Producto rendimiento %';

ALTER TABLE producto ENABLE TRIGGER USER;

ROLLBACK;

ANALYZE producto;

\echo '12. Verificacion final'

SELECT COUNT(*) AS productos_originales
FROM producto;

SELECT COUNT(*) AS registros_auditoria
FROM auditoria_producto;

\timing off
