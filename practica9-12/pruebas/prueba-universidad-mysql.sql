USE universidad_avanzada;

START TRANSACTION;

SELECT 'ESTADO INICIAL' AS prueba;

SELECT COUNT(*) AS estudiantes FROM estudiantes;
SELECT COUNT(*) AS inscripciones FROM inscripciones;
SELECT SUM(inscritos) FROM grupos;
SELECT * FROM vista_inconsistencias;

SELECT 'PRUEBA A: INSERCION' AS prueba;

INSERT INTO inscripciones (
    matricula_estudiante,
    id_grupo,
    fecha_inscripcion
)
VALUES ('2021-003', 1, CURRENT_DATE);

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo = 1;

SELECT * FROM vista_inconsistencias;

SELECT 'PRUEBA B: ELIMINACION DIRECTA' AS prueba;

DELETE FROM inscripciones
WHERE matricula_estudiante = '2021-003'
AND id_grupo = 1;

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo = 1;

SELECT * FROM vista_inconsistencias;

SELECT 'PRUEBA C: CAMBIO DE GRUPO' AS prueba;

UPDATE inscripciones
SET id_grupo = 1
WHERE id_inscripcion = 30;

SELECT id_grupo, inscritos
FROM grupos WHERE id_grupo IN (1,8);

SELECT * FROM vista_inconsistencias;

SELECT 'PRUEBA D: ELIMINACION EN CASCADA' AS prueba;

DELETE FROM estudiantes
WHERE matricula = '2021-003';

SELECT COUNT(*) AS estudiantes FROM estudiantes;
SELECT COUNT(*) AS inscripciones FROM inscripciones;
SELECT SUM(inscritos) FROM grupos;

SELECT * FROM vista_inconsistencias;

SELECT COUNT(*) AS total_inconsistencias
FROM vista_inconsistencias;

ROLLBACK;

SELECT 'ESTADO FINAL RESTAURADO' AS prueba;

SELECT COUNT(*) AS estudiantes FROM estudiantes;
SELECT COUNT(*) AS inscripciones FROM inscripciones;
SELECT SUM(inscritos) FROM grupos;
SELECT * FROM vista_inconsistencias;
