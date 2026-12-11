BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'rol_consulta'
    ) THEN
        CREATE ROLE rol_consulta NOLOGIN;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_roles
        WHERE rolname = 'rol_aplicacion'
    ) THEN
        CREATE ROLE rol_aplicacion NOLOGIN;
    END IF;
END;
$$;

REVOKE ALL ON ALL TABLES IN SCHEMA public
FROM PUBLIC, rol_consulta, rol_aplicacion;

REVOKE ALL ON ALL SEQUENCES IN SCHEMA public
FROM PUBLIC, rol_consulta, rol_aplicacion;

REVOKE CREATE ON SCHEMA public
FROM PUBLIC, rol_consulta, rol_aplicacion;

GRANT USAGE ON SCHEMA public
TO rol_consulta, rol_aplicacion;

GRANT SELECT ON vista_clientes_publicos
TO rol_consulta;

GRANT SELECT ON vista_reporte_compras
TO rol_consulta;

GRANT SELECT ON vista_productos_editables
TO rol_aplicacion;

GRANT EXECUTE ON PROCEDURE
registrar_compra(INT, INT, INT)
TO rol_aplicacion;

GRANT EXECUTE ON PROCEDURE
reabastecer_producto(INT, INT)
TO rol_aplicacion;

COMMIT;
