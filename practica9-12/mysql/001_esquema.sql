DROP DATABASE IF EXISTS polimercado_mysql;

CREATE DATABASE polimercado_mysql
CHARACTER SET utf8mb4
COLLATE utf8mb4_0900_as_cs;

USE polimercado_mysql;

CREATE TABLE escuela (
    id_escuela INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono_whatsapp VARCHAR(20) NOT NULL UNIQUE,
    id_escuela INT,
    FOREIGN KEY (id_escuela)
        REFERENCES escuela(id_escuela)
        ON DELETE SET NULL
);

CREATE TABLE estudiante (
    id_cliente INT PRIMARY KEY,
    boleta VARCHAR(20) NOT NULL UNIQUE,
    carrera VARCHAR(100) NOT NULL,
    FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON DELETE CASCADE
);

CREATE TABLE docente_administrativo (
    id_cliente INT PRIMARY KEY,
    num_empleado VARCHAR(20) NOT NULL UNIQUE,
    departamento VARCHAR(100) NOT NULL,
    FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
        ON DELETE CASCADE
);

CREATE TABLE producto (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    id_vendedor INT NOT NULL,
    id_escuela INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    precio_costo DECIMAL(10,2) NOT NULL DEFAULT 0,
    precio_venta DECIMAL(10,2) NOT NULL DEFAULT 0,
    stock_disponible INT NOT NULL DEFAULT 1,
    es_global BOOLEAN DEFAULT FALSE,
    imagen_url TEXT,
    creado_en TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP(6),
    id_categoria INT NOT NULL,
    FOREIGN KEY (id_vendedor)
        REFERENCES cliente(id_cliente)
        ON DELETE CASCADE,
    FOREIGN KEY (id_escuela)
        REFERENCES escuela(id_escuela)
        ON DELETE CASCADE,
    FOREIGN KEY (id_categoria)
        REFERENCES categoria(id_categoria)
        ON DELETE RESTRICT
);

CREATE TABLE compra (
    id_compra INT AUTO_INCREMENT PRIMARY KEY,
    fecha_hora DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    monto_total DECIMAL(10,2) NOT NULL,
    estado_pago VARCHAR(50) NOT NULL DEFAULT 'Pendiente',
    metodo_pago VARCHAR(50) NOT NULL DEFAULT 'Acuerdo con vendedor',
    id_cliente INT NOT NULL,
    FOREIGN KEY (id_cliente)
        REFERENCES cliente(id_cliente)
);

CREATE TABLE detalle_compra (
    id_compra INT NOT NULL,
    num_renglon INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_compra, num_renglon),
    FOREIGN KEY (id_compra)
        REFERENCES compra(id_compra)
        ON DELETE CASCADE,
    FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto)
);

CREATE TABLE factura (
    folio_fiscal VARCHAR(50) PRIMARY KEY,
    rfc VARCHAR(15) NOT NULL,
    id_compra INT NOT NULL UNIQUE,
    FOREIGN KEY (id_compra)
        REFERENCES compra(id_compra)
);

CREATE TABLE auditoria_producto (
    id_auditoria BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    operacion VARCHAR(10) NOT NULL,
    usuario TEXT NOT NULL,
    fecha TIMESTAMP(6) DEFAULT CURRENT_TIMESTAMP(6),
    datos_anteriores JSON,
    datos_nuevos JSON
);

SHOW TABLES;
