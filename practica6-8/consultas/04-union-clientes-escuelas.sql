\echo '===================================================================='
\echo 'CONSULTA 04 (Union): Clientes que pertenecen a la escuela 1 o a la escuela 8.'
\echo 'Algebra: pi id_cliente (sigma id_escuela = 1 (cliente)) union pi id_cliente (sigma id_escuela = 8 (cliente))'
\echo '===================================================================='

SELECT id_cliente FROM cliente WHERE id_escuela = 1
UNION
SELECT id_cliente FROM cliente WHERE id_escuela = 8
ORDER BY id_cliente;
