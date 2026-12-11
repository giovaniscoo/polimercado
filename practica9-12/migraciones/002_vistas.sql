BEGIN;

CREATE OR REPLACE VIEW vista_reporte_compras AS
SELECT
    co.id_compra,
    co.fecha_hora,
    c.nombre AS comprador,
    p.nombre AS producto,
    cat.nombre AS categoria,
    d.cantidad,
    d.precio_unitario,
    d.cantidad * d.precio_unitario AS subtotal
FROM compra co
JOIN cliente c ON co.id_cliente = c.id_cliente
JOIN detalle_compra d ON co.id_compra = d.id_compra
JOIN producto p ON d.id_producto = p.id_producto
JOIN categoria cat ON p.id_categoria = cat.id_categoria;

CREATE OR REPLACE VIEW vista_clientes_publicos AS
SELECT id_cliente, nombre, id_escuela
FROM cliente;

CREATE OR REPLACE VIEW vista_productos_editables AS
SELECT id_producto, nombre, precio_venta, stock_disponible
FROM producto
WHERE precio_venta >= 0
WITH LOCAL CHECK OPTION;

COMMIT;
