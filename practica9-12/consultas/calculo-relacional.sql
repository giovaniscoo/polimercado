\echo 'C01 - Productos con precio menor a 100 pesos'
SELECT id_producto, nombre, precio_venta
FROM producto
WHERE precio_venta < 100
ORDER BY id_producto;

\echo 'C02 - Clientes pertenecientes a ESCOM'
SELECT c.id_cliente, c.nombre
FROM cliente c
JOIN escuela e ON c.id_escuela = e.id_escuela
WHERE e.nombre = 'ESCOM'
ORDER BY c.id_cliente;

\echo 'C03 - Clientes que tienen productos publicados'
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE EXISTS (
    SELECT 1
    FROM producto p
    WHERE p.id_vendedor = c.id_cliente
)
ORDER BY c.id_cliente;

\echo 'C04 - Clientes que no han realizado compras'
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM compra co
    WHERE co.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

\echo 'C05 - Vendedores presentes en todas las categorias'
SELECT c.id_cliente AS id_vendedor,
       c.nombre AS vendedor
FROM cliente c
WHERE EXISTS (SELECT 1 FROM categoria)
AND NOT EXISTS (
    SELECT 1
    FROM categoria cat
    WHERE NOT EXISTS (
        SELECT 1
        FROM producto p
        WHERE p.id_vendedor = c.id_cliente
        AND p.id_categoria = cat.id_categoria
    )
)
ORDER BY c.id_cliente;
