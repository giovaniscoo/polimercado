\echo '===================================================================='
\echo 'CONSULTA 07 (Producto cartesiano): Todas las combinaciones entre escuelas y categorias.'
\echo 'Algebra: pi id_escuela, nombre (escuela) x pi id_categoria, nombre (categoria)'
\echo '===================================================================='

SELECT e.id_escuela,
       e.nombre AS escuela,
       c.id_categoria,
       c.nombre AS categoria
FROM escuela AS e
CROSS JOIN categoria AS c
ORDER BY e.id_escuela, c.id_categoria;
