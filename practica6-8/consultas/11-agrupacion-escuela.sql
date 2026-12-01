\echo '===================================================================='
\echo 'CONSULTA 11 (Agrupacion 1): Total de productos publicados, precio promedio y precio maximo por escuela.'
\echo 'Algebra: _{nombre_escuela} gamma _{COUNT(id_producto)->total_productos, AVG(precio_venta)->precio_promedio, MAX(precio_venta)->precio_maximo} (producto join rho esc(id_escuela, nombre_escuela)(escuela))'
\echo '===================================================================='

SELECT esc.nombre AS escuela,
       COUNT(p.id_producto) AS total_productos,
       ROUND(AVG(p.precio_venta), 2) AS precio_promedio,
       MAX(p.precio_venta) AS precio_maximo
FROM producto AS p
INNER JOIN escuela AS esc USING (id_escuela)
GROUP BY esc.nombre
ORDER BY total_productos DESC;