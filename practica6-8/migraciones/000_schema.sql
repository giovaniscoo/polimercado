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

CREATE TABLE factura (
    folio_fiscal VARCHAR(50) PRIMARY KEY,
    rfc VARCHAR(15) NOT NULL,
    id_compra INT NOT NULL REFERENCES compra(id_compra) UNIQUE
);

-- 7. Inserción del Catálogo de Escuelas
INSERT INTO escuela (nombre) VALUES
('ESIME Zacatenco'), ('ESIME Ticomán'), ('ESIME Azcapotzalco'), ('ESIME Culhuacán'),
('ESIA Zacatenco'), ('ESIA Ticomán'), ('ESIA Tecamachalco'),
('ESCOM'), ('ESFM'), ('ESIQUIE'), ('ESIT'), ('UPIITA'),
('ENCB Santo Tomás'), ('ENCB Zacatenco'), ('ESM'), ('ENMH'), ('ENBA'), ('ESEO'),
('CICS Santo Tomás'), ('CICS Milpa Alta'), ('UPIBI'),
('ESCA Santo Tomás'), ('ESCA Tepepan'), ('ESE'), ('EST'), ('UPIICSA');

-- 8. Políticas de Seguridad (RLS)
ALTER TABLE escuela ENABLE ROW LEVEL SECURITY;
ALTER TABLE cliente ENABLE ROW LEVEL SECURITY;
ALTER TABLE producto ENABLE ROW LEVEL SECURITY;
ALTER TABLE compra ENABLE ROW LEVEL SECURITY;
ALTER TABLE detalle_compra ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Lectura publica general" ON escuela FOR SELECT USING (true);
CREATE POLICY "Lectura publica general" ON cliente FOR SELECT USING (true);
CREATE POLICY "Insercion publica general" ON cliente FOR INSERT WITH CHECK (true);
CREATE POLICY "Lectura publica general" ON producto FOR SELECT USING (true);
CREATE POLICY "Insercion publica general" ON producto FOR INSERT WITH CHECK (true);
CREATE POLICY "Insercion publica general" ON compra FOR INSERT WITH CHECK (true);
CREATE POLICY "Insercion publica general" ON detalle_compra FOR INSERT WITH CHECK (true);