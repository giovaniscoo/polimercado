\set ON_ERROR_STOP on
\pset pager off

\echo 'Q01. Que categorias tienen productos publicados?'
SELECT DISTINCT c.nombre
FROM categoria c
JOIN producto p ON p.id_categoria = c.id_categoria
ORDER BY c.nombre;

\echo 'Q02. Como se ordenan los productos por precio y nombre?'
SELECT id_producto, nombre, precio_venta
FROM producto
ORDER BY precio_venta DESC, nombre ASC, id_producto;

\echo 'Q03. Que productos contienen la palabra Arduino?'
SELECT id_producto, nombre
FROM producto
WHERE nombre LIKE '%Arduino%';

\echo 'Q04. Que productos cuestan entre 50 y 300 pesos?'
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta BETWEEN 50 AND 300
ORDER BY precio_venta;

\echo 'Q05. Que clientes pertenecen a ESCOM, ESFM o no tienen escuela?'
SELECT id_cliente, nombre, id_escuela
FROM cliente
WHERE id_escuela IN (8,9)
OR id_escuela IS NULL;

\echo 'Q06. Cual es el inventario y precio promedio?'
SELECT COUNT(*) AS productos,
       SUM(stock_disponible) AS unidades,
       ROUND(AVG(precio_venta),2) AS precio_promedio
FROM producto;

\echo 'Q07. Cuales son los precios extremos y cuantas imagenes existen?'
SELECT MIN(precio_venta) AS minimo,
       MAX(precio_venta) AS maximo,
       COUNT(imagen_url) AS con_imagen,
       COUNT(*) - COUNT(imagen_url) AS sin_imagen
FROM producto;

\echo 'Q08. Cuantos productos existen por categoria?'
SELECT c.nombre, COUNT(p.id_producto) AS total
FROM categoria c
LEFT JOIN producto p ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nombre
ORDER BY total DESC, c.nombre;

\echo 'Q09. Que vendedores publicaron dos o mas productos?'
SELECT c.id_cliente, c.nombre,
       COUNT(p.id_producto) AS productos
FROM cliente c
JOIN producto p ON c.id_cliente = p.id_vendedor
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(p.id_producto) >= 2
ORDER BY productos DESC;

\echo 'Q10. Que categorias tienen al menos dos productos de precio mayor o igual a 50?'
SELECT c.nombre, COUNT(*) AS productos
FROM producto p
JOIN categoria c ON p.id_categoria = c.id_categoria
WHERE p.precio_venta >= 50
GROUP BY c.id_categoria, c.nombre
HAVING COUNT(*) >= 2;

\echo 'Q11. Quien vende cada producto?'
SELECT p.nombre AS producto,
       c.nombre AS vendedor
FROM producto p
INNER JOIN cliente c ON p.id_vendedor = c.id_cliente
ORDER BY p.id_producto;

\echo 'Q12. Que clientes tienen o no compras?'
SELECT c.nombre,
       co.id_compra,
       co.monto_total
FROM cliente c
LEFT JOIN compra co ON c.id_cliente = co.id_cliente
ORDER BY c.id_cliente, co.id_compra;

\echo 'Q13. Que pares de clientes pertenecen a la misma escuela?'
SELECT a.nombre AS cliente_1,
       b.nombre AS cliente_2,
       a.id_escuela
FROM cliente a
JOIN cliente b ON a.id_escuela = b.id_escuela
AND a.id_cliente < b.id_cliente
ORDER BY a.id_escuela, a.id_cliente, b.id_cliente;

\echo 'Q14. Que productos adquirio cada comprador?'
SELECT co.id_compra,
       c.nombre AS comprador,
       p.nombre AS producto,
       d.cantidad,
       d.precio_unitario
FROM compra co
JOIN cliente c ON co.id_cliente = c.id_cliente
JOIN detalle_compra d ON co.id_compra = d.id_compra
JOIN producto p ON d.id_producto = p.id_producto
ORDER BY co.id_compra, d.num_renglon;

\echo 'Q15. Que clientes compran o venden productos?'
SELECT id_cliente
FROM compra
UNION
SELECT id_vendedor
FROM producto
ORDER BY 1;

\echo 'Q16. Que clientes venden pero nunca han comprado?'
SELECT id_vendedor
FROM producto
EXCEPT
SELECT id_cliente
FROM compra
ORDER BY 1;

\echo 'Q17. Que clientes han realizado compras?'
SELECT id_cliente, nombre
FROM cliente
WHERE id_cliente IN (
    SELECT id_cliente FROM compra
)
ORDER BY id_cliente;

\echo 'Q18. Que productos cuestan mas que el promedio?'
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta > (
    SELECT AVG(precio_venta) FROM producto
)
ORDER BY precio_venta DESC;

\echo 'Q19. Que productos cuestan al menos tanto como todos los productos de categoria 1?'
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta >= ALL (
    SELECT precio_venta
    FROM producto
    WHERE id_categoria = 1
)
ORDER BY precio_venta DESC;

\echo 'Q20. Cual es el promedio de ventas registradas por comprador?'
SELECT ROUND(AVG(total),2) AS promedio_por_comprador
FROM (
    SELECT id_cliente, SUM(monto_total) AS total
    FROM compra
    GROUP BY id_cliente
) AS resumen;

\echo 'Q21. Que vendedores tienen inventario superior a cinco unidades?'
SELECT c.nombre, resumen.unidades
FROM (
    SELECT id_vendedor,
           SUM(stock_disponible) AS unidades
    FROM producto
    GROUP BY id_vendedor
) AS resumen
JOIN cliente c ON c.id_cliente = resumen.id_vendedor
WHERE resumen.unidades > 5;

\echo 'Q22. Que clientes tienen productos publicados?'
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE EXISTS (
    SELECT 1
    FROM producto p
    WHERE p.id_vendedor = c.id_cliente
);

\echo 'Q23. Que clientes nunca han comprado?'
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM compra co
    WHERE co.id_cliente = c.id_cliente
);

\echo 'Q24. Que vendedores tienen productos en todas las categorias?'
SELECT c.id_cliente, c.nombre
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
);

\echo 'Q25. Cual es el valor de inventario por categoria?'
WITH inventario AS (
    SELECT id_categoria,
           SUM(precio_venta * stock_disponible) AS valor
    FROM producto
    GROUP BY id_categoria
)
SELECT c.nombre, i.valor
FROM inventario i
JOIN categoria c ON c.id_categoria = i.id_categoria
ORDER BY i.valor DESC;

\echo 'Q26. Cual es la clasificacion de productos por precio dentro de cada categoria?'
SELECT id_categoria, nombre, precio_venta,
       DENSE_RANK() OVER (
           PARTITION BY id_categoria
           ORDER BY precio_venta DESC
       ) AS posicion
FROM producto
ORDER BY id_categoria, posicion, nombre;

\echo 'Q27. Cual es el monto acumulado de compras registradas?'
SELECT id_compra, fecha_hora, monto_total,
       SUM(monto_total) OVER (
           ORDER BY fecha_hora, id_compra
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS acumulado
FROM compra
ORDER BY fecha_hora, id_compra;
