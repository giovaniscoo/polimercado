-- ============================================================================
-- Migración 000: Datos poblados consolidados (Prácticas 4 y 5)
-- Proyecto: PoliMercado (Esquema base de 8 tablas)
-- Autor: Antonio Giovanni García Carrasco (Integrante 1)
-- ============================================================================

BEGIN;

-- 1. Catálogo de Escuelas (26 planteles del IPN, idempotente)
INSERT INTO escuela (nombre) VALUES
    ('ESIME Zacatenco'), ('ESIME Ticomán'), ('ESIME Azcapotzalco'), ('ESIME Culhuacán'),
    ('ESIA Zacatenco'), ('ESIA Ticomán'), ('ESIA Tecamachalco'),
    ('ESCOM'), ('ESFM'), ('ESIQUIE'), ('ESIT'), ('UPIITA'),
    ('ENCB Santo Tomás'), ('ENCB Zacatenco'), ('ESM'), ('ENMH'), ('ENBA'), ('ESEO'),
    ('CICS Santo Tomás'), ('CICS Milpa Alta'), ('UPIBI'),
    ('ESCA Santo Tomás'), ('ESCA Tepepan'), ('ESE'), ('EST'), ('UPIICSA')
ON CONFLICT (nombre) DO NOTHING;

-- 2. Clientes (20 registros: 10 estudiantes + 10 docentes/administrativos)
INSERT INTO cliente (id_cliente, nombre, telefono_whatsapp, id_escuela) VALUES
    (1,  'Antonio Giovanni García Carrasco', '5510010001', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM')),
    (2,  'Mariana López Hernández',          '5510010002', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM')),
    (3,  'Carlos Eduardo Ramírez Soto',      '5510010003', (SELECT id_escuela FROM escuela WHERE nombre = 'UPIITA')),
    (4,  'Fernanda Sofía Torres Cruz',       '5510010004', (SELECT id_escuela FROM escuela WHERE nombre = 'ESIME Zacatenco')),
    (5,  'Diego Alejandro Mendoza Ruiz',     '5510010005', (SELECT id_escuela FROM escuela WHERE nombre = 'ESIA Zacatenco')),
    (6,  'Valeria Guadalupe Ortiz Vega',     '5510010006', (SELECT id_escuela FROM escuela WHERE nombre = 'ESFM')),
    (7,  'Jorge Luis Hernández Díaz',        '5510010007', (SELECT id_escuela FROM escuela WHERE nombre = 'UPIICSA')),
    (8,  'Ana Paola Castillo Morales',       '5510010008', (SELECT id_escuela FROM escuela WHERE nombre = 'ENCB Zacatenco')),
    (9,  'Ricardo Iván Navarro Pérez',       '5510010009', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCA Santo Tomás')),
    (10, 'Daniela Monserrat Flores Reyes',   '5510010010', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM')),
    (11, 'Dr. Héctor Manuel Salinas Gómez',  '5520020011', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM')),
    (12, 'M. en C. Laura Patricia Ríos Gil', '5520020012', (SELECT id_escuela FROM escuela WHERE nombre = 'UPIITA')),
    (13, 'Ing. Roberto Carlos Delgado Luna', '5520020013', (SELECT id_escuela FROM escuela WHERE nombre = 'ESIME Zacatenco')),
    (14, 'Dra. Gabriela Jiménez Pacheco',    '5520020014', (SELECT id_escuela FROM escuela WHERE nombre = 'ENCB Zacatenco')),
    (15, 'Lic. Fernando Aguilar Vázquez',    '5520020015', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCA Santo Tomás')),
    (16, 'Mtro. Oscar Eduardo Campos Trejo', '5520020016', (SELECT id_escuela FROM escuela WHERE nombre = 'ESIQUIE')),
    (17, 'Ing. Sofía Alejandra Bravo Núñez', '5520020017', (SELECT id_escuela FROM escuela WHERE nombre = 'ESIME Azcapotzalco')),
    (18, 'Lic. Claudia Verónica Mora Silva', '5520020018', (SELECT id_escuela FROM escuela WHERE nombre = 'UPIBI')),
    (19, 'M. en C. Arturo Domínguez León',   '5520020019', (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM')),
    (20, 'Dra. Beatriz Elena Acosta Ponce',  '5520020020', (SELECT id_escuela FROM escuela WHERE nombre = 'ESM'))
ON CONFLICT (telefono_whatsapp) DO NOTHING;

SELECT setval(pg_get_serial_sequence('cliente', 'id_cliente'), (SELECT MAX(id_cliente) FROM cliente));

-- 3. Subtipo Estudiante (10 registros)
INSERT INTO estudiante (id_cliente, boleta, carrera) VALUES
    (1,  '2025630142', 'Ingeniería en Sistemas Computacionales'),
    (2,  '2025630219', 'Ingeniería en Inteligencia Artificial'),
    (3,  '2024640108', 'Ingeniería Mecatrónica'),
    (4,  '2024301195', 'Ingeniería en Comunicaciones y Electrónica'),
    (5,  '2023310482', 'Ingeniería Civil'),
    (6,  '2025320074', 'Licenciatura en Física y Matemáticas'),
    (7,  '2024601533', 'Ingeniería en Informática'),
    (8,  '2023510890', 'Ingeniería Bioquímica'),
    (9,  '2024400612', 'Contador Público'),
    (10, '2025630388', 'Licenciatura en Ciencia de Datos')
ON CONFLICT (id_cliente) DO NOTHING;

-- 4. Subtipo Docente / Administrativo (10 registros)
INSERT INTO docente_administrativo (id_cliente, num_empleado, departamento) VALUES
    (11, 'EMP-10421', 'Departamento de Ingeniería en Sistemas Computacionales'),
    (12, 'EMP-10894', 'Departamento de Tecnologías Avanzadas'),
    (13, 'EMP-11205', 'Academia de Electrónica'),
    (14, 'EMP-11567', 'Departamento de Biofísica'),
    (15, 'EMP-11902', 'Subdirección Administrativa'),
    (16, 'EMP-12310', 'Departamento de Ingeniería Química Industrial'),
    (17, 'EMP-12744', 'Academia de Manufactura y Materiales'),
    (18, 'EMP-13108', 'Coordinación de Gestión Escolar'),
    (19, 'EMP-13590', 'Departamento de Formación Básica'),
    (20, 'EMP-14012', 'Departamento de Ciencias Morfológicas')
ON CONFLICT (id_cliente) DO NOTHING;

-- 5. Productos (18 registros en 6 categorías distintas)
INSERT INTO producto (
    id_producto, id_vendedor, id_escuela, nombre, categoria,
    precio_costo, precio_venta, stock_disponible, es_global, imagen_url
) VALUES
    (1,  1,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Chilaquiles verdes con pollo',               'Comida y Bebidas',          22.00,  45.00, 15, FALSE, 'img/chilaquiles.jpg'),
    (2,  1,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Café americano de olla 16 oz',             'Comida y Bebidas',          10.00,  25.00, 20, FALSE, 'img/cafe.jpg'),
    (3,  3,  (SELECT id_escuela FROM escuela WHERE nombre = 'UPIITA'),           'Protoboard 830 puntos + cables jumper',    'Electrónica y Componentes', 65.00, 110.00,  8, TRUE,  'img/protoboard.jpg'),
    (4,  4,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESIME Zacatenco'),  'Kit Arduino Uno R3 compatible',            'Electrónica y Componentes',180.00, 280.00,  5, TRUE,  'img/arduino.jpg'),
    (5,  6,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESFM'),             'Cálculo de una Variable - Stewart 7a ed.', 'Libros y Apuntes',          200.00, 320.00,  3, TRUE,  'img/stewart.jpg'),
    (6,  1,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Formulario impreso Ecuaciones Diferenciales','Libros y Apuntes',          12.00,  35.00, 25, FALSE, 'img/formulario.jpg'),
    (7,  5,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESIA Zacatenco'),   'Juego de escuadras profesionales sin bisel','Papelería y Dibujo',        55.00,  95.00, 10, TRUE,  'img/escuadras.jpg'),
    (8,  5,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESIA Zacatenco'),   'Block marquilla A4 30 hojas',              'Papelería y Dibujo',        35.00,  65.00, 12, FALSE, 'img/marquilla.jpg'),
    (9,  6,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESFM'),             'Asesoría 1h Cálculo y Álgebra Lineal',     'Asesorías Académicas',       0.00, 100.00, 10, TRUE,  'img/asesoria_mate.jpg'),
    (10, 1,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Asesoría 1h Programación en C y Estructuras','Asesorías Académicas',      0.00, 120.00,  8, TRUE,  'img/asesoria_c.jpg'),
    (11, 7,  (SELECT id_escuela FROM escuela WHERE nombre = 'UPIICSA'),          'Pin metálico Burrito Blanco IPN',          'Accesorios y Merch IPN',    18.00,  40.00, 30, TRUE,  'img/pin_burrito.jpg'),
    (12, 10, (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Lanyard porta credencial guinda ESCOM',    'Accesorios y Merch IPN',    25.00,  55.00, 18, FALSE, 'img/lanyard.jpg'),
    (13, 8,  (SELECT id_escuela FROM escuela WHERE nombre = 'ENCB Zacatenco'),   'Sándwich integral de atún y panela',       'Comida y Bebidas',          19.00,  38.00, 12, FALSE, 'img/sandwich.jpg'),
    (14, 9,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESCA Santo Tomás'), 'Brownie casero de chocolate',              'Comida y Bebidas',          10.00,  22.00, 20, FALSE, 'img/brownie.jpg'),
    (15, 4,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESIME Zacatenco'),  'Multímetro digital básico DT-830B',        'Electrónica y Componentes', 90.00, 145.00,  6, TRUE,  'img/multimetro.jpg'),
    (16, 10, (SELECT id_escuela FROM escuela WHERE nombre = 'ESCOM'),            'Guía resuelta ETS Diseño Digital',        'Libros y Apuntes',          20.00,  50.00, 14, FALSE, 'img/guia_fdd.jpg'),
    (17, 5,  (SELECT id_escuela FROM escuela WHERE nombre = 'ESIA Zacatenco'),   'Portaminas metálico 0.5 mm',               'Papelería y Dibujo',        42.00,  75.00,  9, TRUE,  'img/portaminas.jpg'),
    (18, 7,  (SELECT id_escuela FROM escuela WHERE nombre = 'UPIICSA'),          'Sudadera universitaria guinda talla M',    'Accesorios y Merch IPN',   240.00, 390.00,  4, TRUE,  'img/sudadera.jpg')
ON CONFLICT (id_producto) DO NOTHING;

SELECT setval(pg_get_serial_sequence('producto', 'id_producto'), (SELECT MAX(id_producto) FROM producto));

-- 6. Compras (14 registros con montos exactamente cuadrados)
INSERT INTO compra (id_compra, fecha_hora, monto_total, estado_pago, metodo_pago, id_cliente) VALUES
    (1,  '2026-10-05 09:15:00', 115.00, 'Pagado',    'Efectivo contra entrega', 2),
    (2,  '2026-10-06 11:30:00', 390.00, 'Pagado',    'Transferencia SPEI',      3),
    (3,  '2026-10-08 13:45:00', 320.00, 'Pagado',    'Transferencia SPEI',      4),
    (4,  '2026-10-10 10:20:00', 225.00, 'Pagado',    'Efectivo contra entrega', 5),
    (5,  '2026-10-12 15:00:00', 200.00, 'Pagado',    'Transferencia SPEI',      6),
    (6,  '2026-10-14 12:10:00', 135.00, 'Pagado',    'Efectivo contra entrega', 7),
    (7,  '2026-10-15 14:05:00', 120.00, 'Pagado',    'Efectivo contra entrega', 11),
    (8,  '2026-10-18 16:40:00', 390.00, 'Pagado',    'Transferencia SPEI',      12),
    (9,  '2026-10-20 11:00:00', 170.00, 'Pagado',    'Efectivo contra entrega', 8),
    (10, '2026-10-22 09:50:00',  70.00, 'Pagado',    'Efectivo contra entrega', 9),
    (11, '2026-10-25 13:15:00',  45.00, 'Pendiente', 'Acuerdo con vendedor',    10),
    (12, '2026-10-27 08:45:00',  50.00, 'Pendiente', 'Acuerdo con vendedor',    13),
    (13, '2026-11-02 10:10:00', 430.00, 'Pagado',    'Transferencia SPEI',      2),
    (14, '2026-11-04 14:30:00', 235.00, 'Pagado',    'Transferencia SPEI',      2)
ON CONFLICT (id_compra) DO NOTHING;

SELECT setval(pg_get_serial_sequence('compra', 'id_compra'), (SELECT MAX(id_compra) FROM compra));

-- 7. Detalle de Compra (23 renglones con integridad referencial)
INSERT INTO detalle_compra (id_compra, num_renglon, id_producto, cantidad, precio_unitario) VALUES
    (1,  1, 1,  2,  45.00),
    (1,  2, 2,  1,  25.00),
    (2,  1, 3,  1, 110.00),
    (2,  2, 4,  1, 280.00),
    (3,  1, 5,  1, 320.00),
    (4,  1, 7,  1,  95.00),
    (4,  2, 8,  2,  65.00),
    (5,  1, 9,  2, 100.00),
    (6,  1, 11, 2,  40.00),
    (6,  2, 12, 1,  55.00),
    (7,  1, 13, 2,  38.00),
    (7,  2, 14, 2,  22.00),
    (8,  1, 18, 1, 390.00),
    (9,  1, 10, 1, 120.00),
    (9,  2, 16, 1,  50.00),
    (10, 1, 6,  2,  35.00),
    (11, 1, 1,  1,  45.00),
    (12, 1, 2,  2,  25.00),
    (13, 1, 3,  1, 110.00),
    (13, 2, 5,  1, 320.00),
    (14, 1, 7,  1,  95.00),
    (14, 2, 9,  1, 100.00),
    (14, 3, 11, 1,  40.00)
ON CONFLICT (id_compra, num_renglon) DO NOTHING;

-- 8. Facturas (12 registros correspondientes a las compras pagadas)
INSERT INTO factura (folio_fiscal, rfc, id_compra) VALUES
    ('A1B2C3D4-1111-4000-8000-000000000001', 'LOHM050412AB1', 1),
    ('A1B2C3D4-1111-4000-8000-000000000002', 'RASC040819CD2', 2),
    ('A1B2C3D4-1111-4000-8000-000000000003', 'TOCF041122EF3', 3),
    ('A1B2C3D4-1111-4000-8000-000000000004', 'MERD030715GH4', 4),
    ('A1B2C3D4-1111-4000-8000-000000000005', 'ORVV050228IJ5', 5),
    ('A1B2C3D4-1111-4000-8000-000000000006', 'HEDJ040910KL6', 6),
    ('A1B2C3D4-1111-4000-8000-000000000007', 'SAGH800314MN7', 7),
    ('A1B2C3D4-1111-4000-8000-000000000008', 'RIGL820625OP8', 8),
    ('A1B2C3D4-1111-4000-8000-000000000009', 'CAMA031204QR9', 9),
    ('A1B2C3D4-1111-4000-8000-000000000010', 'NAPR040517ST0', 10),
    ('A1B2C3D4-1111-4000-8000-000000000013', 'LOHM050412AB1', 13),
    ('A1B2C3D4-1111-4000-8000-000000000014', 'LOHM050412AB1', 14)
ON CONFLICT (folio_fiscal) DO NOTHING;

COMMIT;
