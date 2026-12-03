-- ============================================================================
-- Migración 001: Normalización a 3FN / BCNF
-- Descripción:
--   1. Extrae el atributo repetitivo `categoria` de `producto` hacia una
--      tabla catálogo independiente `categoria(id_categoria, nombre)`.
--   2. Migra los valores existentes mediante INSERT INTO ... SELECT sin pérdida
--      de datos y enlaza `producto.id_categoria` como llave foránea NOT NULL.
--   3. Blinda las claves candidatas institucionales (`boleta`, `num_empleado`).
-- Autor: Antonio Giovanni García Carrasco (Integrante 1)
-- ============================================================================

BEGIN;

-- 1. Crear la nueva tabla normalizada `categoria`
CREATE TABLE IF NOT EXISTS categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE
);

-- Habilitar RLS coherente con el esquema de PoliMercado
ALTER TABLE categoria ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_policies
        WHERE schemaname = 'public' AND tablename = 'categoria' AND policyname = 'Lectura publica general'
    ) THEN
        CREATE POLICY "Lectura publica general" ON categoria FOR SELECT USING (true);
    END IF;
END $$;

-- 2. Migrar las categorías únicas existentes desde `producto`
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'producto' AND column_name = 'categoria'
    ) THEN
        INSERT INTO categoria (nombre)
        SELECT DISTINCT TRIM(categoria)
        FROM producto
        WHERE categoria IS NOT NULL AND TRIM(categoria) <> ''
        ORDER BY 1
        ON CONFLICT (nombre) DO NOTHING;

        -- 3. Agregar columna llave foránea en `producto`
        IF NOT EXISTS (
            SELECT 1 FROM information_schema.columns
            WHERE table_schema = 'public' AND table_name = 'producto' AND column_name = 'id_categoria'
        ) THEN
            ALTER TABLE producto
                ADD COLUMN id_categoria INT REFERENCES categoria(id_categoria) ON DELETE RESTRICT;
        END IF;

        -- 4. Poblar `id_categoria` conservando la correspondencia exacta de cada fila
        UPDATE producto p
        SET id_categoria = c.id_categoria
        FROM categoria c
        WHERE TRIM(p.categoria) = c.nombre
          AND p.id_categoria IS NULL;

        -- 5. Exigir integridad referencial obligatoria y eliminar columna redundante
        ALTER TABLE producto
            ALTER COLUMN id_categoria SET NOT NULL;

        ALTER TABLE producto
            DROP COLUMN categoria;
    END IF;
END $$;

-- 6. Blindar claves candidatas institucionales en subtipos de cliente
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'estudiante_boleta_key'
    ) THEN
        ALTER TABLE estudiante ADD CONSTRAINT estudiante_boleta_key UNIQUE (boleta);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'docente_administrativo_num_empleado_key'
    ) THEN
        ALTER TABLE docente_administrativo ADD CONSTRAINT docente_administrativo_num_empleado_key UNIQUE (num_empleado);
    END IF;
END $$;

COMMIT;
