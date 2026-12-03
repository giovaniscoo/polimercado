\echo '===================================================================='
\echo 'CONSULTA 05 (Diferencia): Clientes registrados que aun no publican productos.'
\echo 'Algebra: pi id_cliente (cliente) - rho id_cliente<-id_vendedor (pi id_vendedor (producto))'
\echo '===================================================================='

SELECT id_cliente FROM cliente
EXCEPT
SELECT id_vendedor AS id_cliente FROM producto
ORDER BY id_cliente;
