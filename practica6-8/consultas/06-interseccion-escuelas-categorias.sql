\echo '===================================================================='
\echo 'CONSULTA 06 (Interseccion): Escuelas con productos tanto de categoria 1 como de categoria 2.'
\echo 'Algebra: pi id_escuela (sigma id_categoria = 1 (producto)) intersect pi id_escuela (sigma id_categoria = 2 (producto))'
\echo '===================================================================='

SELECT id_escuela FROM producto WHERE id_categoria = 1
INTERSECT
SELECT id_escuela FROM producto WHERE id_categoria = 2
ORDER BY id_escuela;
