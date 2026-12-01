\echo '===================================================================='
\echo 'CONSULTA 09 (Reunion theta): Pares de productos de la misma categoria donde uno tiene menor precio de venta que el otro.'
\echo 'Algebra: pi p1.nombre, p1.precio_venta, p2.nombre, p2.precio_venta (rho p1(producto) join_{p1.id_categoria = p2.id_categoria ^ p1.precio_venta < p2.precio_venta} rho p2(producto))'
\echo '===================================================================='

SELECT p1.nombre AS producto_economico,
       p1.precio_venta AS precio_menor,
       p2.nombre AS producto_caro,
       p2.precio_venta AS precio_mayor
FROM producto AS p1
INNER JOIN producto AS p2
  ON p1.id_categoria = p2.id_categoria
 AND p1.precio_venta < p2.precio_venta
ORDER BY p1.id_categoria, p1.precio_venta;