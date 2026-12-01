\echo '===================================================================='
\echo 'CONSULTA 12 (Agrupacion 2): Cantidad de productos distintos y unidades totales en inventario por categoria.'
\echo 'Algebra: _{nombre_categoria} gamma _{COUNT(id_producto)->productos_distintos, SUM(stock_disponible)->unidades_totales} (producto join rho cat(id_categoria, nombre_categoria)(categoria))'
\echo '===================================================================='

SELECT cat.nombre AS categoria,
       COUNT(p.id_producto) AS productos_distintos,
       SUM(p.stock_disponible) AS unidades_totales
FROM producto AS p
INNER JOIN categoria AS cat USING (id_categoria)
GROUP BY cat.nombre
ORDER BY unidades_totales DESC;