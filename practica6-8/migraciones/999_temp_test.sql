CREATE TABLE escuela (id_escuela SERIAL PRIMARY KEY, nombre VARCHAR(150) NOT NULL UNIQUE);
CREATE TABLE categoria (id_categoria SERIAL PRIMARY KEY, nombre VARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE cliente (id_cliente SERIAL PRIMARY KEY, nombre VARCHAR(100) NOT NULL, telefono_whatsapp VARCHAR(20) NOT NULL UNIQUE, id_escuela INT REFERENCES escuela(id_escuela));
CREATE TABLE estudiante (id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente), boleta VARCHAR(20) NOT NULL, carrera VARCHAR(100) NOT NULL);
CREATE TABLE docente_administrativo (id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente), num_empleado VARCHAR(20) NOT NULL, departamento VARCHAR(100) NOT NULL);
CREATE TABLE producto (id_producto SERIAL PRIMARY KEY, id_vendedor INT NOT NULL REFERENCES cliente(id_cliente), id_escuela INT NOT NULL REFERENCES escuela(id_escuela), id_categoria INT NOT NULL REFERENCES categoria(id_categoria), nombre VARCHAR(100) NOT NULL, precio_costo DECIMAL(10,2) NOT NULL, precio_venta DECIMAL(10,2) NOT NULL, stock_disponible INT NOT NULL, es_global BOOLEAN DEFAULT FALSE, imagen_url TEXT, creado_en TIMESTAMPTZ DEFAULT NOW());
CREATE TABLE compra (id_compra SERIAL PRIMARY KEY, fecha_hora TIMESTAMP NOT NULL DEFAULT NOW(), monto_total DECIMAL(10,2) NOT NULL, estado_pago VARCHAR(50) NOT NULL, metodo_pago VARCHAR(50) NOT NULL, id_cliente INT NOT NULL REFERENCES cliente(id_cliente));
CREATE TABLE detalle_compra (id_compra INT NOT NULL REFERENCES compra(id_compra), num_renglon INT NOT NULL, id_producto INT NOT NULL REFERENCES producto(id_producto), cantidad INT NOT NULL, precio_unitario DECIMAL(10,2) NOT NULL, PRIMARY KEY (id_compra, num_renglon));
CREATE TABLE factura (folio_fiscal VARCHAR(50) PRIMARY KEY, rfc VARCHAR(15) NOT NULL, id_compra INT NOT NULL REFERENCES compra(id_compra) UNIQUE);

INSERT INTO escuela (nombre) VALUES ('ESCOM'), ('UPIITA');
INSERT INTO categoria (nombre) VALUES ('Comida'), ('Electrónica');
INSERT INTO cliente (nombre, telefono_whatsapp, id_escuela) VALUES ('Carlo Pérez', '5511223344', 1), ('Prof. Hurtado', '5599887766', 1);
INSERT INTO estudiante VALUES (1, '2024630820', 'ISC');
INSERT INTO docente_administrativo VALUES (2, 'EMP-1042', 'Ciencias de la Computación');
INSERT INTO producto (id_vendedor, id_escuela, id_categoria, nombre, precio_costo, precio_venta, stock_disponible) VALUES (1, 1, 1, 'Chilaquiles verdes', 25.00, 45.00, 10), (1, 1, 2, 'Arduino Uno R3', 150.00, 220.00, 5);
INSERT INTO compra (monto_total, estado_pago, metodo_pago, id_cliente) VALUES (45.00, 'Pagado', 'Efectivo', 2);
INSERT INTO detalle_compra VALUES (1, 1, 1, 1, 45.00);
INSERT INTO factura VALUES ('FISC-2026-0001', 'HUGL800101ABC', 1);