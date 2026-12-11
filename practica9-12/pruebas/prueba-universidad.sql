\set ON_ERROR_STOP on
\set PROMPT1 '2026630072 %/%R%# '
\pset pager off

BEGIN;

\echo 'ESTADO INICIAL'

SELECT SUM(inscritos) FROM grupos;
SELECT COUNT(*) FROM inscripciones;
SELECT * FROM vista_inconsistencias;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vista_inconsistencias) THEN
        RAISE EXCEPTION 'FAIL: Inconsistencias iniciales';
    END IF;
END;
$$;

\echo 'PRUEBA A: Insertar inscripcion'

INSERT INTO inscripciones (
    matricula_estudiante,
    id_grupo,
    fecha_inscripcion
)
VALUES ('2021-003', 1, CURRENT_DATE);

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo = 1;

SELECT * FROM vista_inconsistencias;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vista_inconsistencias) THEN
        RAISE EXCEPTION 'FAIL: Insercion';
    END IF;

    RAISE NOTICE 'PASS: Insercion correcta';
END;
$$;

\echo 'PRUEBA B: Eliminar inscripcion'

DELETE FROM inscripciones
WHERE matricula_estudiante = '2021-003'
AND id_grupo = 1;

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo = 1;

SELECT * FROM vista_inconsistencias;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vista_inconsistencias) THEN
        RAISE EXCEPTION 'FAIL: Eliminacion';
    END IF;

    RAISE NOTICE 'PASS: Eliminacion correcta';
END;
$$;

\echo 'PRUEBA C: Cambiar de grupo'

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo IN (8,1);

UPDATE inscripciones
SET id_grupo = 1
WHERE id_inscripcion = 30;

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo IN (8,1);

SELECT * FROM vista_inconsistencias;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vista_inconsistencias) THEN
        RAISE EXCEPTION 'FAIL: Cambio de grupo';
    END IF;

    RAISE NOTICE 'PASS: Cambio de grupo correcto';
END;
$$;

\echo 'PRUEBA D: Eliminacion en cascada'

SELECT COUNT(*) AS estudiantes_antes
FROM estudiantes;

SELECT COUNT(*) AS inscripciones_antes
FROM inscripciones;

SELECT *
FROM inscripciones
WHERE matricula_estudiante = '2021-003';

DELETE FROM estudiantes
WHERE matricula = '2021-003';

SELECT COUNT(*) AS estudiantes_despues
FROM estudiantes;

SELECT COUNT(*) AS inscripciones_despues
FROM inscripciones;

SELECT SUM(inscritos) FROM grupos;

SELECT * FROM vista_inconsistencias;

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM vista_inconsistencias)
    OR (SELECT COUNT(*) FROM estudiantes) <> 14
    OR (SELECT COUNT(*) FROM inscripciones) <> 29
    THEN
        RAISE EXCEPTION 'FAIL: Eliminacion en cascada';
    END IF;

    RAISE NOTICE 'PASS: Eliminacion en cascada correcta';
END;
$$;

ROLLBACK;

\echo 'ESTADO FINAL RESTAURADO'

SELECT COUNT(*) AS estudiantes FROM estudiantes;
SELECT COUNT(*) AS inscripciones FROM inscripciones;
SELECT SUM(inscritos) FROM grupos;
SELECT * FROM vista_inconsistencias;
