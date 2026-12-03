\echo '===================================================================='
\echo 'CONSULTA 02 (Seleccion y proyeccion): Compras pagadas mayores a 200.'
\echo 'Algebra: pi id_compra, fecha_hora, monto_total (sigma estado_pago = "Pagado" and monto_total > 200 (compra))'
\echo '===================================================================='

SELECT id_compra,
       fecha_hora,
       monto_total
FROM compra
WHERE estado_pago = 'Pagado'
  AND monto_total > 200
ORDER BY id_compra;
