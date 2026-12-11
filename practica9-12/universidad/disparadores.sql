\set ON_ERROR_STOP on
\pset pager off

BEGIN;

UPDATE grupos g
SET inscritos = (
    SELECT COUNT(*)
    FROM inscripciones i
    WHERE i.id_grupo = g.id_grupo
);

CREATE OR REPLACE FUNCTION fn_actualizar_inscritos()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN

        UPDATE grupos
        SET inscritos = inscritos + 1
        WHERE id_grupo = NEW.id_grupo;

    ELSIF TG_OP = 'DELETE' THEN

        UPDATE grupos
        SET inscritos = inscritos - 1
        WHERE id_grupo = OLD.id_grupo;

    ELSIF TG_OP = 'UPDATE' THEN

        IF OLD.id_grupo IS DISTINCT FROM NEW.id_grupo THEN

            UPDATE grupos
            SET inscritos = inscritos - 1
            WHERE id_grupo = OLD.id_grupo;

            UPDATE grupos
            SET inscritos = inscritos + 1
            WHERE id_grupo = NEW.id_grupo;

        END IF;

    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER tr_inscripcion_insert
AFTER INSERT ON inscripciones
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_inscritos();

CREATE TRIGGER tr_inscripcion_delete
AFTER DELETE ON inscripciones
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_inscritos();

CREATE TRIGGER tr_inscripcion_update
AFTER UPDATE OF id_grupo ON inscripciones
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_inscritos();

CREATE OR REPLACE VIEW vista_inconsistencias AS
SELECT
    g.id_grupo,
    g.inscritos AS registrados,
    COUNT(i.id_inscripcion) AS reales
FROM grupos g
LEFT JOIN inscripciones i
ON g.id_grupo = i.id_grupo
GROUP BY g.id_grupo, g.inscritos
HAVING g.inscritos <> COUNT(i.id_inscripcion);

COMMIT;

\echo 'Total de inscritos despues de recalcular'

SELECT SUM(inscritos) FROM grupos;

\echo 'Inconsistencias iniciales'

SELECT * FROM vista_inconsistencias;

\echo 'Estudiantes disponibles'

SELECT matricula, nombre
FROM estudiantes
ORDER BY matricula;

\echo 'Grupos disponibles'

SELECT id_grupo, inscritos, cupo
FROM grupos
ORDER BY id_grupo;

\echo 'Inscripciones disponibles'

SELECT id_inscripcion, matricula_estudiante, id_grupo
FROM inscripciones
ORDER BY id_inscripcion;

\echo 'Estudiantes sin tutorias asociadas'

SELECT e.matricula
FROM estudiantes e
WHERE NOT EXISTS (
    SELECT 1 FROM tutorias t
    WHERE t.matricula_estudiante = e.matricula
)
AND EXISTS (
    SELECT 1 FROM inscripciones i
    WHERE i.matricula_estudiante = e.matricula
);
