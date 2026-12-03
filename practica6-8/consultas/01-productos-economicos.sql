\echo '===================================================================='
\echo 'CONSULTA 01 (Seleccion y proyeccion): Productos de categoria 1 con precio <= 150 y stock disponible.'
\echo 'Algebra: pi nombre, precio_venta, stock_disponible (sigma id_categoria = 1 and precio_venta <= 150 and stock_disponible >= 1 (producto))'
\echo '===================================================================='

SELECT nombre,
       precio_venta,
       stock_disponible
FROM producto
WHERE id_categoria = 1
  AND precio_venta <= 150
  AND stock_disponible >= 1
ORDER BY id_producto;
