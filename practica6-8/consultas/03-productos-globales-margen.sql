\echo '===================================================================='
\echo 'CONSULTA 03 (Seleccion y proyeccion): Productos globales con margen mayor a 20.'
\echo 'Algebra: pi nombre, precio_costo, precio_venta (sigma es_global = true and (precio_venta - precio_costo) > 20 (producto))'
\echo '===================================================================='

SELECT nombre,
       precio_costo,
       precio_venta
FROM producto
WHERE es_global = TRUE
  AND (precio_venta - precio_costo) > 20
ORDER BY id_producto;
