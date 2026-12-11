\set PROMPT1 '2026630072 %/%R%# '
\pset pager off

\echo '21. Profesores con su departamento'
SELECT CONCAT(p.nombre,' ',p.apellido) AS profesor,
       d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d
ON p.id_departamento = d.id_departamento
ORDER BY p.dni;

\echo '22. Estudiantes inscritos en Ciencias de la Computacion'
SELECT COUNT(DISTINCT i.matricula_estudiante) AS total
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';

\echo '23. Asignaturas con sus prerequisitos'
SELECT a.nombre AS asignatura,
       b.nombre AS prerequisito
FROM asignaturas a
LEFT JOIN prerequisitos p ON a.codigo = p.asignatura
LEFT JOIN asignaturas b ON p.prerequisito = b.codigo
ORDER BY a.codigo, b.codigo;

\echo '24. Profesores TIT que imparten grupos en 2024-1'
SELECT COUNT(DISTINCT p.dni) AS total
FROM profesores p
JOIN grupos g ON p.dni = g.dni_profesor
WHERE p.categoria = 'TIT'
AND g.semestre = '2024-1';

\echo '25. Estudiantes con tutor de Matematicas'
SELECT COUNT(*) AS total
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.dni
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';

\echo '26. Profesor con salario mas alto'
SELECT CONCAT(nombre,' ',apellido) AS profesor, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);

\echo '27. Profesores con salario superior al promedio'
SELECT COUNT(*) AS total
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);

\echo '28. Estudiante con promedio mas alto'
SELECT CONCAT(nombre,' ',apellido) AS estudiante, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);

\echo '29. Asignaturas con creditos superiores al promedio'
SELECT COUNT(*) AS total
FROM asignaturas
WHERE creditos_teoria + creditos_practica >
(
    SELECT AVG(creditos_teoria + creditos_practica)
    FROM asignaturas
);

\echo '30. Departamento con mayor presupuesto'
SELECT nombre, presupuesto
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos);

\echo '31. Departamento con mas profesores'
WITH conteo AS (
    SELECT d.nombre, COUNT(p.dni) AS cantidad
    FROM departamentos d
    LEFT JOIN profesores p
    ON d.id_departamento = p.id_departamento
    GROUP BY d.id_departamento, d.nombre
)
SELECT *
FROM conteo
WHERE cantidad = (SELECT MAX(cantidad) FROM conteo);

\echo '32. Profesor que imparte mas grupos en 2024-1'
WITH conteo AS (
    SELECT p.dni,
           CONCAT(p.nombre,' ',p.apellido) AS profesor,
           COUNT(*) AS grupos
    FROM profesores p
    JOIN grupos g ON p.dni = g.dni_profesor
    WHERE g.semestre = '2024-1'
    GROUP BY p.dni, p.nombre, p.apellido
)
SELECT profesor, grupos
FROM conteo
WHERE grupos = (SELECT MAX(grupos) FROM conteo);

\echo '33. Tutores con mas de dos estudiantes'
SELECT CONCAT(p.nombre,' ',p.apellido) AS tutor,
       COUNT(e.matricula) AS estudiantes
FROM profesores p
JOIN estudiantes e ON p.dni = e.tutor_dni
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2;

\echo '34. Promedio de calificaciones finales aprobadas'
SELECT ROUND(AVG(calificacion_final),2) AS promedio
FROM inscripciones
WHERE estado = 'Aprobado';

\echo '35. Asignaturas por nivel'
SELECT nivel, COUNT(*) AS cantidad
FROM asignaturas
GROUP BY nivel
ORDER BY nivel;

\echo '36. Grupos al limite o sobrecupo'
SELECT COUNT(*) AS total
FROM grupos
WHERE inscritos >= cupo;

\echo '37. Asignaturas sin prerequisitos'
SELECT COUNT(*) AS total
FROM asignaturas a
WHERE NOT EXISTS (
    SELECT 1
    FROM prerequisitos p
    WHERE p.asignatura = a.codigo
);

\echo '38. Profesores que no imparten grupos en 2024-1'
SELECT COUNT(*) AS total
FROM profesores p
WHERE NOT EXISTS (
    SELECT 1
    FROM grupos g
    WHERE g.dni_profesor = p.dni
    AND g.semestre = '2024-1'
);

\echo '39. Estudiantes con promedio superior al general'
SELECT COUNT(*) AS total
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);

\echo '40. Asignatura con mas inscripciones en 2024-1'
WITH conteo AS (
    SELECT a.codigo, a.nombre,
           COUNT(i.id_inscripcion) AS inscripciones
    FROM asignaturas a
    JOIN grupos g ON a.codigo = g.codigo_asignatura
    JOIN inscripciones i ON g.id_grupo = i.id_grupo
    WHERE g.semestre = '2024-1'
    GROUP BY a.codigo, a.nombre
)
SELECT nombre, inscripciones
FROM conteo
WHERE inscripciones = (
    SELECT MAX(inscripciones) FROM conteo
);
