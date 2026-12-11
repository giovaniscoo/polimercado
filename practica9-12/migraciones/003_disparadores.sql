BEGIN;

CREATE TABLE IF NOT EXISTS auditoria_producto (
    id_auditoria BIGSERIAL PRIMARY KEY,
    id_producto INT NOT NULL,
    operacion VARCHAR(10) NOT NULL,
    usuario TEXT NOT NULL,
    fecha TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    datos_anteriores JSONB,
    datos_nuevos JSONB
);

-- DISPARADOR 1: Validacion de productos

CREATE OR REPLACE FUNCTION fn_validar_producto()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.precio_venta < 0
       OR NEW.precio_costo < 0
       OR NEW.stock_disponible < 0 THEN
        RAISE EXCEPTION
        'Los precios y el inventario no pueden ser negativos';
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF NEW.precio_venta < OLD.precio_venta * 0.5 THEN
            RAISE EXCEPTION
            'No se permite reducir el precio mas del 50 por ciento en una sola operacion';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tr_validar_producto ON producto;

CREATE TRIGGER tr_validar_producto
BEFORE INSERT OR UPDATE ON producto
FOR EACH ROW
EXECUTE FUNCTION fn_validar_producto();

-- DISPARADOR 2: Auditoria de modificaciones

CREATE OR REPLACE FUNCTION fn_auditar_producto()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO auditoria_producto (
        id_producto,
        operacion,
        usuario,
        datos_anteriores,
        datos_nuevos
    )
    VALUES (
        NEW.id_producto,
        TG_OP,
        SESSION_USER,
        TO_JSONB(OLD),
        TO_JSONB(NEW)
    );

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tr_auditar_producto ON producto;

CREATE TRIGGER tr_auditar_producto
AFTER UPDATE ON producto
FOR EACH ROW
WHEN (OLD.* IS DISTINCT FROM NEW.*)
EXECUTE FUNCTION fn_auditar_producto();

-- DISPARADOR 3: Actualizacion del monto total

CREATE OR REPLACE FUNCTION fn_actualizar_total()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP IN ('DELETE', 'UPDATE') THEN
        UPDATE compra
        SET monto_total = COALESCE((
            SELECT SUM(cantidad * precio_unitario)
            FROM detalle_compra
            WHERE id_compra = OLD.id_compra
        ), 0)
        WHERE id_compra = OLD.id_compra;
    END IF;

    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        UPDATE compra
        SET monto_total = COALESCE((
            SELECT SUM(cantidad * precio_unitario)
            FROM detalle_compra
            WHERE id_compra = NEW.id_compra
        ), 0)
        WHERE id_compra = NEW.id_compra;
    END IF;

    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS tr_actualizar_total ON detalle_compra;

CREATE TRIGGER tr_actualizar_total
AFTER INSERT OR UPDATE OR DELETE
ON detalle_compra
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_total();

COMMIT;
