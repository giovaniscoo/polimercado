-- 1. Limpieza del esquema anterior
DROP TABLE IF EXISTS detalle_compra CASCADE;
DROP TABLE IF EXISTS factura CASCADE;
DROP TABLE IF EXISTS compra CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS estudiante CASCADE;
DROP TABLE IF EXISTS docente_administrativo CASCADE;
DROP TABLE IF EXISTS cliente CASCADE;
DROP TABLE IF EXISTS escuela CASCADE;

-- 2. Entidad Escuela (Fusionada del requerimiento web)
CREATE TABLE escuela (
    id_escuela SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE
);

-- 3. Entidad Cliente (Del Modelo Relacional)
CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    telefono_whatsapp VARCHAR(20) NOT NULL UNIQUE,
    id_escuela INT REFERENCES escuela(id_escuela) ON DELETE SET NULL
);

-- 4. Subtipos de Cliente
CREATE TABLE estudiante (
    id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    boleta VARCHAR(20) NOT NULL,
    carrera VARCHAR(100) NOT NULL
);

CREATE TABLE docente_administrativo (
    id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    num_empleado VARCHAR(20) NOT NULL,
    departamento VARCHAR(100) NOT NULL
);

-- 5. Entidad Producto (Adaptada)
CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    id_vendedor INT NOT NULL REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    id_escuela INT NOT NULL REFERENCES escuela(id_escuela) ON DELETE CASCADE,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    precio_costo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    precio_venta DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock_disponible INT NOT NULL DEFAULT 1,
    es_global BOOLEAN DEFAULT FALSE,
    imagen_url TEXT,
    creado_en TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 6. Entidades Transaccionales
CREATE TABLE compra (
    id_compra SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto_total DECIMAL(10,2) NOT NULL,
    estado_pago VARCHAR(50) NOT NULL DEFAULT 'Pendiente',
    metodo_pago VARCHAR(50) NOT NULL DEFAULT 'Acuerdo con vendedor',
    id_cliente INT NOT NULL REFERENCES cliente(id_cliente)
);

CREATE TABLE detalle_compra (
    id_compra INT NOT NULL REFERENCES compra(id_compra) ON DELETE CASCADE,
    num_renglon INT NOT NULL,
    id_producto INT NOT NULL REFERENCES producto(id_producto),
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_compra, num_renglon)
);
