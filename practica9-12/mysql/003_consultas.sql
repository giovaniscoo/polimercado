-- Consulta 1: Productos con precio menor a 100

SELECT id_producto, nombre, precio_venta
FROM producto
WHERE precio_venta < 100
ORDER BY id_producto;

-- Consulta 2: Clientes pertenecientes a ESCOM

SELECT c.id_cliente, c.nombre
FROM cliente c
JOIN escuela e
ON c.id_escuela = e.id_escuela
WHERE e.nombre = 'ESCOM'
ORDER BY c.id_cliente;

-- Consulta 3: Productos por categoria

SELECT cat.id_categoria,
       cat.nombre,
       COUNT(p.id_producto) AS productos
FROM categoria cat
LEFT JOIN producto p
ON cat.id_categoria = p.id_categoria
GROUP BY cat.id_categoria, cat.nombre
ORDER BY cat.id_categoria;

-- Consulta 4: Clientes sin compras

SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM compra co
    WHERE co.id_cliente = c.id_cliente
)
ORDER BY c.id_cliente;

-- Consulta 5: Vendedores que ofrecen productos
-- de todas las categorias

SELECT c.id_cliente AS id_vendedor,
       c.nombre AS vendedor
FROM cliente c
WHERE EXISTS (
    SELECT 1 FROM categoria
)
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
