\echo '===================================================================='
\echo 'CONSULTA 10 (Reunion externa): Todos los clientes registrados y sus compras, conservando clientes sin compras.'
\echo 'Algebra: pi cliente.id_cliente, nombre, id_compra, monto_total (cliente left_outer_join_{cliente.id_cliente = compra.id_cliente} compra)'
\echo '===================================================================='

SELECT c.id_cliente,
       c.nombre AS cliente,
       co.id_compra,
       co.monto_total
FROM cliente AS c
LEFT OUTER JOIN compra AS co
  ON c.id_cliente = co.id_cliente
ORDER BY c.id_cliente;