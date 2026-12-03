\echo '===================================================================='
\echo 'CONSULTA 08 (Reunion natural): Catalogo de productos disponibles con su categoria y escuela.'
\echo 'Algebra: pi producto.nombre, precio_venta, stock_disponible, nombre_categoria, nombre_escuela (sigma stock_disponible > 0 (producto) join rho cat(id_categoria, nombre_categoria)(categoria) join rho esc(id_escuela, nombre_escuela)(escuela))'
\echo '===================================================================='

SELECT p.nombre AS producto,
       p.precio_venta,
       p.stock_disponible,
       cat.nombre AS categoria,
       esc.nombre AS escuela
FROM producto AS p
INNER JOIN categoria AS cat USING (id_categoria)
INNER JOIN escuela AS esc USING (id_escuela)
WHERE p.stock_disponible > 0
ORDER BY p.id_producto;