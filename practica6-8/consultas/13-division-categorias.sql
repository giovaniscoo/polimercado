\echo '===================================================================='
\echo 'CONSULTA 13 (Division): Vendedores que tienen productos publicados en TODAS las categorias registradas.'
\echo 'Algebra: pi id_cliente, nombre (cliente join_{id_cliente = id_vendedor} (pi id_vendedor, id_categoria (producto) / pi id_categoria (categoria)))'
\echo '===================================================================='

SELECT c.id_cliente AS id_vendedor,
       c.nombre AS vendedor
FROM cliente AS c
WHERE EXISTS (SELECT 1 FROM categoria)
  AND NOT EXISTS (
    SELECT cat.id_categoria
    FROM categoria AS cat
    WHERE NOT EXISTS (
      SELECT 1
      FROM producto AS p
      WHERE p.id_vendedor = c.id_cliente
        AND p.id_categoria = cat.id_categoria
    )
  )
ORDER BY c.id_cliente;