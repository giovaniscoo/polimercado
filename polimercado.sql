-- ============================================================================
-- POLIMERCADO IPN - ESQUEMA RELACIONAL COMPLETO Y NORMALIZADO (3FN / FNBC)
-- Compatible con PostgreSQL 15+ / Supabase
-- Entidades del Modelo Relacional:
--   CLIENTE, ESTUDIANTE, DOCENTE_ADMINISTRATIVO, PRODUCTO,
--   COMPRA, DETALLE_COMPRA, FACTURA + catálogos normalizados (ESCUELA, CATEGORIA)
-- ============================================================================

BEGIN;

-- 1. Limpieza ordenada respetando integridad referencial
DROP VIEW IF EXISTS vw_compras_facturacion CASCADE;
DROP VIEW IF EXISTS vw_clientes_completos CASCADE;
DROP TABLE IF EXISTS factura CASCADE;
DROP TABLE IF EXISTS detalle_compra CASCADE;
DROP TABLE IF EXISTS compra CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS estudiante CASCADE;
DROP TABLE IF EXISTS docente_administrativo CASCADE;
DROP TABLE IF EXISTS cliente CASCADE;
DROP TABLE IF EXISTS categoria CASCADE;
DROP TABLE IF EXISTS escuela CASCADE;

-- ============================================================================
-- 2. CATÁLOGOS NORMALIZADOS (3FN): ESCUELA Y CATEGORIA
-- ============================================================================
CREATE TABLE escuela (
    id_escuela SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

-- ============================================================================
-- 3. SUPERTIPO: CLIENTE
-- ============================================================================
CREATE TABLE cliente (
    id_cliente SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL CHECK (char_length(trim(nombre)) >= 3),
    telefono_whatsapp VARCHAR(20) NOT NULL UNIQUE CHECK (
        telefono_whatsapp ~ '^[0-9+\-\s()]{10,20}$'
    ),
    id_escuela INT REFERENCES escuela(id_escuela) ON DELETE SET NULL
);

-- ============================================================================
-- 4. SUBTIPOS DE CLIENTE: ESPECIALIZACIÓN DISJUNTA (d) Y TOTAL (t)
-- ============================================================================
CREATE TABLE estudiante (
    id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    boleta VARCHAR(20) NOT NULL UNIQUE CHECK (char_length(trim(boleta)) >= 8),
    carrera VARCHAR(100) NOT NULL CHECK (char_length(trim(carrera)) >= 3)
);

CREATE TABLE docente_administrativo (
    id_cliente INT PRIMARY KEY REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    num_empleado VARCHAR(20) NOT NULL UNIQUE CHECK (char_length(trim(num_empleado)) >= 4),
    departamento VARCHAR(100) NULL
);

-- ============================================================================
-- 5. ENTIDAD PRODUCTO (CATÁLOGO DE ARTÍCULOS Y SERVICIOS)
-- ============================================================================
CREATE TABLE producto (
    id_producto SERIAL PRIMARY KEY,
    id_vendedor INT NOT NULL REFERENCES cliente(id_cliente) ON DELETE CASCADE,
    id_escuela INT NOT NULL REFERENCES escuela(id_escuela) ON DELETE CASCADE,
    id_categoria INT NOT NULL REFERENCES categoria(id_categoria) ON DELETE RESTRICT,
    nombre VARCHAR(100) NOT NULL CHECK (char_length(trim(nombre)) >= 2),
    precio_costo DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (precio_costo >= 0),
    precio_venta DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (precio_venta >= 0),
    stock_disponible INT NOT NULL DEFAULT 1 CHECK (stock_disponible >= 0),
    es_global BOOLEAN NOT NULL DEFAULT FALSE,
    imagen_url TEXT,
    creado_en TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_precio_venta_costo CHECK (precio_venta >= precio_costo)
);

-- ============================================================================
-- 6. ENTIDADES TRANSACCIONALES: COMPRA, DETALLE_COMPRA Y FACTURA
-- ============================================================================
CREATE TABLE compra (
    id_compra SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto_total DECIMAL(10,2) NOT NULL DEFAULT 0.00 CHECK (monto_total >= 0),
    estado_pago VARCHAR(50) NOT NULL DEFAULT 'Pendiente'
        CHECK (estado_pago IN ('Pendiente', 'Pagado', 'Cancelado')),
    metodo_pago VARCHAR(50) NOT NULL DEFAULT 'Efectivo'
        CHECK (metodo_pago IN ('Efectivo', 'Transferencia', 'Tarjeta', 'Acuerdo con vendedor')),
    id_cliente INT NOT NULL REFERENCES cliente(id_cliente) ON DELETE RESTRICT
);

CREATE TABLE detalle_compra (
    id_compra INT NOT NULL REFERENCES compra(id_compra) ON DELETE CASCADE,
    num_renglon INT NOT NULL CHECK (num_renglon > 0),
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario >= 0),
    id_producto INT NOT NULL REFERENCES producto(id_producto) ON DELETE RESTRICT,
    PRIMARY KEY (id_compra, num_renglon)
);

-- Relación (1,1) a (1,1) con COMPRA mediante UNIQUE en id_compra
CREATE TABLE factura (
    folio_fiscal VARCHAR(58) PRIMARY KEY CHECK (char_length(trim(folio_fiscal)) >= 8),
    rfc VARCHAR(15) NOT NULL CHECK (
        upper(trim(rfc)) ~ '^[A-ZÑ&]{3,4}[0-9]{6}[A-Z0-9]{3}$'
    ),
    id_compra INT NOT NULL UNIQUE REFERENCES compra(id_compra) ON DELETE RESTRICT
);

-- Índices para optimizar consultas y joins
CREATE INDEX idx_producto_escuela ON producto(id_escuela);
CREATE INDEX idx_producto_categoria ON producto(id_categoria);
CREATE INDEX idx_compra_cliente ON compra(id_cliente);
CREATE INDEX idx_compra_estado ON compra(estado_pago);
CREATE INDEX idx_detalle_producto ON detalle_compra(id_producto);

-- ============================================================================
-- 7. TRIGGERS DE ESPECIALIZACIÓN DISJUNTA (d) Y TOTAL (t)
-- ============================================================================

-- 7.1 Disjunta (d): impide que un mismo id_cliente pertenezca a ambos subtipos
CREATE OR REPLACE FUNCTION fn_validar_disjuncion_cliente()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'estudiante' THEN
        IF EXISTS (SELECT 1 FROM docente_administrativo WHERE id_cliente = NEW.id_cliente) THEN
            RAISE EXCEPTION 'Violación de especialización disjunta (d): el cliente % ya es DOCENTE_ADMINISTRATIVO.', NEW.id_cliente;
        END IF;
    ELSIF TG_TABLE_NAME = 'docente_administrativo' THEN
        IF EXISTS (SELECT 1 FROM estudiante WHERE id_cliente = NEW.id_cliente) THEN
            RAISE EXCEPTION 'Violación de especialización disjunta (d): el cliente % ya es ESTUDIANTE.', NEW.id_cliente;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_disjuncion_estudiante
    BEFORE INSERT OR UPDATE ON estudiante
    FOR EACH ROW EXECUTE FUNCTION fn_validar_disjuncion_cliente();

CREATE TRIGGER trg_disjuncion_docente
    BEFORE INSERT OR UPDATE ON docente_administrativo
    FOR EACH ROW EXECUTE FUNCTION fn_validar_disjuncion_cliente();

-- 7.2 Total (t): verifica al hacer COMMIT que todo cliente pertenezca a exactamente 1 subtipo
CREATE OR REPLACE FUNCTION fn_validar_totalidad_cliente()
RETURNS TRIGGER AS $$
DECLARE
    v_id INT;
    v_es_est INT;
    v_es_doc INT;
BEGIN
    v_id := COALESCE(NEW.id_cliente, OLD.id_cliente);

    IF NOT EXISTS (SELECT 1 FROM cliente WHERE id_cliente = v_id) THEN
        RETURN NULL;
    END IF;

    SELECT COUNT(*) INTO v_es_est FROM estudiante WHERE id_cliente = v_id;
    SELECT COUNT(*) INTO v_es_doc FROM docente_administrativo WHERE id_cliente = v_id;

    IF (v_es_est + v_es_doc) <> 1 THEN
        RAISE EXCEPTION 'Violación de especialización total (t): el cliente % debe pertenecer exactamente a ESTUDIANTE o DOCENTE_ADMINISTRATIVO.', v_id;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER trg_totalidad_cliente
    AFTER INSERT OR UPDATE ON cliente
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_validar_totalidad_cliente();

CREATE CONSTRAINT TRIGGER trg_totalidad_subtipo_est
    AFTER DELETE ON estudiante
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_validar_totalidad_cliente();

CREATE CONSTRAINT TRIGGER trg_totalidad_subtipo_doc
    AFTER DELETE ON docente_administrativo
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_validar_totalidad_cliente();

-- ============================================================================
-- 8. TRIGGERS DE INVENTARIO, TOTALES DE COMPRA Y FACTURACIÓN
-- ============================================================================

-- 8.1 Descuento/reposición automática de stock y recálculo de monto_total
CREATE OR REPLACE FUNCTION fn_gestionar_detalle_compra()
RETURNS TRIGGER AS $$
DECLARE
    v_stock_actual INT;
    v_id_compra INT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        SELECT stock_disponible INTO v_stock_actual
        FROM producto
        WHERE id_producto = NEW.id_producto
        FOR UPDATE;

        IF v_stock_actual IS NULL THEN
            RAISE EXCEPTION 'El producto % no existe.', NEW.id_producto;
        END IF;

        IF v_stock_actual < NEW.cantidad THEN
            RAISE EXCEPTION 'Stock insuficiente para el producto % (disponible: %, solicitado: %).',
                NEW.id_producto, v_stock_actual, NEW.cantidad;
        END IF;

        UPDATE producto
        SET stock_disponible = stock_disponible - NEW.cantidad
        WHERE id_producto = NEW.id_producto;

        v_id_compra := NEW.id_compra;

    ELSIF TG_OP = 'UPDATE' THEN
        UPDATE producto
        SET stock_disponible = stock_disponible + OLD.cantidad
        WHERE id_producto = OLD.id_producto;

        SELECT stock_disponible INTO v_stock_actual
        FROM producto
        WHERE id_producto = NEW.id_producto
        FOR UPDATE;

        IF v_stock_actual < NEW.cantidad THEN
            RAISE EXCEPTION 'Stock insuficiente al actualizar renglón para producto %.', NEW.id_producto;
        END IF;

        UPDATE producto
        SET stock_disponible = stock_disponible - NEW.cantidad
        WHERE id_producto = NEW.id_producto;

        v_id_compra := NEW.id_compra;

    ELSIF TG_OP = 'DELETE' THEN
        UPDATE producto
        SET stock_disponible = stock_disponible + OLD.cantidad
        WHERE id_producto = OLD.id_producto;

        v_id_compra := OLD.id_compra;
    END IF;

    UPDATE compra
    SET monto_total = COALESCE((
        SELECT SUM(cantidad * precio_unitario)
        FROM detalle_compra
        WHERE id_compra = v_id_compra
    ), 0.00)
    WHERE id_compra = v_id_compra;

    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_detalle_compra_stock_total
    AFTER INSERT OR UPDATE OR DELETE ON detalle_compra
    FOR EACH ROW EXECUTE FUNCTION fn_gestionar_detalle_compra();

-- 8.2 Reponer inventario si se cancela una compra no facturada
CREATE OR REPLACE FUNCTION fn_cancelar_compra_reponer_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.estado_pago <> 'Cancelado' AND NEW.estado_pago = 'Cancelado' THEN
        IF EXISTS (SELECT 1 FROM factura WHERE id_compra = NEW.id_compra) THEN
            RAISE EXCEPTION 'No se puede cancelar la compra % porque ya tiene una factura fiscal emitida.', NEW.id_compra;
        END IF;

        UPDATE producto p
        SET stock_disponible = p.stock_disponible + dc.cantidad
        FROM detalle_compra dc
        WHERE dc.id_compra = NEW.id_compra
          AND dc.id_producto = p.id_producto;
    ELSIF OLD.estado_pago = 'Cancelado' AND NEW.estado_pago <> 'Cancelado' THEN
        RAISE EXCEPTION 'Una compra cancelada no puede reactivarse.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_estado_compra_stock
    BEFORE UPDATE OF estado_pago ON compra
    FOR EACH ROW EXECUTE FUNCTION fn_cancelar_compra_reponer_stock();

-- 8.3 Validar emisión de FACTURA (solo compras en estado 'Pagado' y con renglones)
CREATE OR REPLACE FUNCTION fn_validar_emision_factura()
RETURNS TRIGGER AS $$
DECLARE
    v_estado VARCHAR(50);
    v_renglones INT;
BEGIN
    NEW.rfc := upper(trim(NEW.rfc));
    NEW.folio_fiscal := upper(trim(NEW.folio_fiscal));

    SELECT estado_pago INTO v_estado
    FROM compra
    WHERE id_compra = NEW.id_compra;

    IF v_estado IS NULL THEN
        RAISE EXCEPTION 'La compra % no existe.', NEW.id_compra;
    END IF;

    IF v_estado <> 'Pagado' THEN
        RAISE EXCEPTION 'Solo se pueden facturar compras con estado Pagado (estado actual: %).', v_estado;
    END IF;

    SELECT COUNT(*) INTO v_renglones
    FROM detalle_compra
    WHERE id_compra = NEW.id_compra;

    IF v_renglones = 0 THEN
        RAISE EXCEPTION 'La compra % no tiene productos en detalle_compra.', NEW.id_compra;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validar_factura
    BEFORE INSERT OR UPDATE ON factura
    FOR EACH ROW EXECUTE FUNCTION fn_validar_emision_factura();

-- ============================================================================
-- 9. VISTAS Y FUNCIONES RPC ATÓMICAS PARA SUPABASE / POSTGREST
-- ============================================================================

CREATE OR REPLACE VIEW vw_clientes_completos AS
SELECT
    c.id_cliente,
    c.nombre,
    c.telefono_whatsapp,
    c.id_escuela,
    esc.nombre AS nombre_escuela,
    CASE
        WHEN e.id_cliente IS NOT NULL THEN 'ESTUDIANTE'
        WHEN d.id_cliente IS NOT NULL THEN 'DOCENTE_ADMINISTRATIVO'
    END AS tipo_cliente,
    e.boleta,
    e.carrera,
    d.num_empleado,
    d.departamento
FROM cliente c
LEFT JOIN escuela esc ON c.id_escuela = esc.id_escuela
LEFT JOIN estudiante e ON c.id_cliente = e.id_cliente
LEFT JOIN docente_administrativo d ON c.id_cliente = d.id_cliente;

CREATE OR REPLACE VIEW vw_compras_facturacion AS
SELECT
    co.id_compra,
    co.fecha_hora,
    co.monto_total,
    co.estado_pago,
    co.metodo_pago,
    co.id_cliente,
    vc.nombre AS nombre_cliente,
    vc.telefono_whatsapp,
    vc.id_escuela,
    vc.nombre_escuela,
    vc.tipo_cliente,
    COALESCE(vc.boleta, vc.num_empleado) AS identificador_ipn,
    COALESCE(vc.carrera, vc.departamento, 'Sin departamento') AS adscripcion,
    f.folio_fiscal,
    f.rfc,
    (f.folio_fiscal IS NOT NULL) AS facturada
FROM compra co
JOIN vw_clientes_completos vc ON co.id_cliente = vc.id_cliente
LEFT JOIN factura f ON co.id_compra = f.id_compra;

-- RPC 1: Alta/actualización atómica de Cliente + Subtipo (Disjunta y Total)
CREATE OR REPLACE FUNCTION upsert_cliente_especializado(
    p_nombre VARCHAR,
    p_telefono VARCHAR,
    p_id_escuela INT,
    p_role VARCHAR,
    p_boleta VARCHAR DEFAULT NULL,
    p_carrera VARCHAR DEFAULT NULL,
    p_num_empleado VARCHAR DEFAULT NULL,
    p_departamento VARCHAR DEFAULT NULL
)
RETURNS INT AS $$
DECLARE
    v_id_cliente INT;
    v_role_norm VARCHAR := lower(trim(p_role));
BEGIN
    SELECT id_cliente INTO v_id_cliente
    FROM cliente
    WHERE telefono_whatsapp = trim(p_telefono);

    IF v_id_cliente IS NULL THEN
        INSERT INTO cliente (nombre, telefono_whatsapp, id_escuela)
        VALUES (trim(p_nombre), trim(p_telefono), p_id_escuela)
        RETURNING id_cliente INTO v_id_cliente;
    ELSE
        UPDATE cliente
        SET nombre = trim(p_nombre),
            id_escuela = COALESCE(p_id_escuela, id_escuela)
        WHERE id_cliente = v_id_cliente;
    END IF;

    IF v_role_norm = 'estudiante' THEN
        IF EXISTS (SELECT 1 FROM docente_administrativo WHERE id_cliente = v_id_cliente) THEN
            RAISE EXCEPTION 'Este número de WhatsApp ya está registrado como Docente/Administrativo (especialización disjunta).';
        END IF;

        INSERT INTO estudiante (id_cliente, boleta, carrera)
        VALUES (v_id_cliente, trim(p_boleta), trim(p_carrera))
        ON CONFLICT (id_cliente) DO UPDATE
        SET boleta = EXCLUDED.boleta,
            carrera = EXCLUDED.carrera;

    ELSIF v_role_norm = 'docente_administrativo' THEN
        IF EXISTS (SELECT 1 FROM estudiante WHERE id_cliente = v_id_cliente) THEN
            RAISE EXCEPTION 'Este número de WhatsApp ya está registrado como Estudiante (especialización disjunta).';
        END IF;

        INSERT INTO docente_administrativo (id_cliente, num_empleado, departamento)
        VALUES (v_id_cliente, trim(p_num_empleado), NULLIF(trim(COALESCE(p_departamento, '')), ''))
        ON CONFLICT (id_cliente) DO UPDATE
        SET num_empleado = EXCLUDED.num_empleado,
            departamento = EXCLUDED.departamento;
    ELSE
        RAISE EXCEPTION 'Rol IPN inválido: %. Debe ser estudiante o docente_administrativo.', p_role;
    END IF;

    RETURN v_id_cliente;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RPC 2: Registro atómico de COMPRA + múltiples renglones de DETALLE_COMPRA
CREATE OR REPLACE FUNCTION registrar_compra_completa(
    p_id_cliente INT,
    p_metodo_pago VARCHAR,
    p_estado_pago VARCHAR,
    p_items JSONB
)
RETURNS JSONB AS $$
DECLARE
    v_id_compra INT;
    v_item JSONB;
    v_renglon INT := 0;
    v_id_producto INT;
    v_cantidad INT;
    v_precio_venta DECIMAL(10,2);
    v_monto_final DECIMAL(10,2);
BEGIN
    IF p_items IS NULL OR jsonb_typeof(p_items) <> 'array' OR jsonb_array_length(p_items) = 0 THEN
        RAISE EXCEPTION 'Toda compra debe incluir al menos un producto en detalle_compra.';
    END IF;

    INSERT INTO compra (fecha_hora, monto_total, estado_pago, metodo_pago, id_cliente)
    VALUES (CURRENT_TIMESTAMP, 0.00, p_estado_pago, p_metodo_pago, p_id_cliente)
    RETURNING id_compra INTO v_id_compra;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_renglon := v_renglon + 1;
        v_id_producto := (v_item->>'id_producto')::INT;
        v_cantidad := (v_item->>'cantidad')::INT;

        SELECT precio_venta INTO v_precio_venta
        FROM producto
        WHERE id_producto = v_id_producto;

        IF v_precio_venta IS NULL THEN
            RAISE EXCEPTION 'Producto % no encontrado.', v_id_producto;
        END IF;

        INSERT INTO detalle_compra (id_compra, num_renglon, cantidad, precio_unitario, id_producto)
        VALUES (
            v_id_compra,
            v_renglon,
            v_cantidad,
            COALESCE((v_item->>'precio_unitario')::DECIMAL(10,2), v_precio_venta),
            v_id_producto
        );
    END LOOP;

    SELECT monto_total INTO v_monto_final
    FROM compra
    WHERE id_compra = v_id_compra;

    RETURN jsonb_build_object(
        'id_compra', v_id_compra,
        'monto_total', v_monto_final,
        'renglones', v_renglon
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- 10. DATOS SEMILLA DE ESCUELAS Y CATEGORÍAS DEL IPN
-- ============================================================================
INSERT INTO escuela (nombre) VALUES
('ESIME Zacatenco'), ('ESIME Ticomán'), ('ESIME Azcapotzalco'), ('ESIME Culhuacán'),
('ESIA Zacatenco'), ('ESIA Ticomán'), ('ESIA Tecamachalco'),
('ESCOM'), ('ESFM'), ('ESIQUIE'), ('ESIT'), ('UPIITA'),
('ENCB Santo Tomás'), ('ENCB Zacatenco'), ('ESM'), ('ENMH'), ('ENBA'), ('ESEO'),
('CICS Santo Tomás'), ('CICS Milpa Alta'), ('UPIBI'),
('ESCA Santo Tomás'), ('ESCA Tepepan'), ('ESE'), ('EST'), ('UPIICSA');

INSERT INTO categoria (nombre) VALUES
('Comida'),
('Servicios'),
('Tecnología'),
('Materiales'),
('Otros');

-- ============================================================================
-- 11. POLÍTICAS DE SEGURIDAD RLS PARA SUPABASE
-- ============================================================================
ALTER TABLE escuela ENABLE ROW LEVEL SECURITY;
ALTER TABLE categoria ENABLE ROW LEVEL SECURITY;
ALTER TABLE cliente ENABLE ROW LEVEL SECURITY;
ALTER TABLE estudiante ENABLE ROW LEVEL SECURITY;
ALTER TABLE docente_administrativo ENABLE ROW LEVEL SECURITY;
ALTER TABLE producto ENABLE ROW LEVEL SECURITY;
ALTER TABLE compra ENABLE ROW LEVEL SECURITY;
ALTER TABLE detalle_compra ENABLE ROW LEVEL SECURITY;
ALTER TABLE factura ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Acceso total escuela" ON escuela FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total categoria" ON categoria FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total cliente" ON cliente FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total estudiante" ON estudiante FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total docente_admin" ON docente_administrativo FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total producto" ON producto FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total compra" ON compra FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total detalle_compra" ON detalle_compra FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Acceso total factura" ON factura FOR ALL USING (true) WITH CHECK (true);

GRANT EXECUTE ON FUNCTION upsert_cliente_especializado TO anon, authenticated;
GRANT EXECUTE ON FUNCTION registrar_compra_completa TO anon, authenticated;

COMMIT;
