# Cuestionario 21-40

## Base de datos universidad_avanzada

- Gestor: PostgreSQL 16.
- Version de los datos: semestre 2027-1.
- Boleta: 2026630072.
- Total de consultas ejecutadas: 20.
- Ejecucion completada sin errores.

## Verificacion inicial

| Entidad | Registros |
|---|---:|
| Departamentos | 7 |
| Profesores | 15 |
| Asignaturas | 21 |
| Estudiantes | 15 |
| Grupos | 24 |
| Inscripciones | 31 |

## Resumen de resultados

| Pregunta | Resultado |
|---|---|
| 21 | 15 profesores con sus departamentos |
| 22 | 7 estudiantes |
| 23 | 25 filas, incluyendo asignaturas sin prerequisitos |
| 24 | 6 profesores |
| 25 | 2 estudiantes |
| 26 | Patricia Hernández Cruz, salario 60000 |
| 27 | 6 profesores |
| 28 | Carmen Flores Vega, promedio 9.50 |
| 29 | 6 asignaturas |
| 30 | Inteligencia Artificial, presupuesto 600000 |
| 31 | Ciencias de la Computación, 3 profesores |
| 32 | Ana García Martínez, 4 grupos |
| 33 | Ana García Martínez, 3 estudiantes |
| 34 | 8.88 |
| 35 | Avanzado 7, Básico 4, Especialización 2, Intermedio 8 |
| 36 | 2 grupos |
| 37 | 6 asignaturas |
| 38 | 1 profesor |
| 39 | 8 estudiantes |
| 40 | Estructuras de Datos, 3 inscripciones |

## Criterios de verificacion

- Se utiliza DISTINCT cuando se requiere contar entidades sin duplicados.
- Las consultas de valores maximos conservan los empates.
- La pregunta 23 utiliza LEFT JOIN para incluir asignaturas sin prerequisitos.
- La pregunta 36 utiliza la columna oficial grupos.inscritos.
- La pregunta 40 utiliza las inscripciones registradas.
- Las consultas no modifican los datos originales.

## Evidencia de ejecucion

Las siguientes consultas y resultados fueron obtenidos mediante
la ejecucion de PostgreSQL en Docker.


```text
\set PROMPT1 '2026630072 %/%R%# '
\pset pager off
Pager usage is off.
\echo '21. Profesores con su departamento'
21. Profesores con su departamento
SELECT CONCAT(p.nombre,' ',p.apellido) AS profesor,
       d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d
ON p.id_departamento = d.id_departamento
ORDER BY p.dni;
        profesor         |        departamento        
-------------------------+----------------------------
 Ana García Martínez     | Ciencias de la Computación
 Luis Pérez Rodríguez    | Ciencias de la Computación
 María López Fernández   | Matemáticas
 Carlos Ruiz Sánchez     | Ingeniería de Software
 Laura Gómez Torres      | Ingeniería de Software
 Jorge Martín Díaz       | Sistemas de Información
 Patricia Hernández Cruz | Inteligencia Artificial
 Roberto Silva Moreno    | Ciencias de la Computación
 Carmen Vega Ramírez     | Inteligencia Artificial
 Miguel Torres Castillo  | Redes y Telecomunicaciones
 Elena Jiménez Ortiz     | Redes y Telecomunicaciones
 Fernando Castro Mora    | Seguridad Informática
 Isabel Ramos Vargas     | Seguridad Informática
 Diego Flores Núñez      | Matemáticas
 Sofía Mendoza Cruz      | Sistemas de Información
(15 rows)

\echo '22. Estudiantes inscritos en Ciencias de la Computacion'
22. Estudiantes inscritos en Ciencias de la Computacion
SELECT COUNT(DISTINCT i.matricula_estudiante) AS total
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';
 total 
-------
     7
(1 row)

\echo '23. Asignaturas con sus prerequisitos'
23. Asignaturas con sus prerequisitos
SELECT a.nombre AS asignatura,
       b.nombre AS prerequisito
FROM asignaturas a
LEFT JOIN prerequisitos p ON a.codigo = p.asignatura
LEFT JOIN asignaturas b ON p.prerequisito = b.codigo
ORDER BY a.codigo, b.codigo;
           asignatura           |          prerequisito          
--------------------------------+--------------------------------
 Introducción a la Programación | 
 Estructuras de Datos           | Introducción a la Programación
 Algoritmos Avanzados           | Estructuras de Datos
 Bases de Datos                 | Estructuras de Datos
 Inteligencia Artificial        | Algoritmos Avanzados
 Inteligencia Artificial        | Álgebra Lineal
 Aprendizaje Automático         | Inteligencia Artificial
 Aprendizaje Automático         | Matemáticas Discretas
 Deep Learning                  | Aprendizaje Automático
 Cálculo I                      | 
 Cálculo II                     | Cálculo I
 Álgebra Lineal                 | Cálculo II
 Matemáticas Discretas          | Álgebra Lineal
 Redes de Computadoras          | 
 Redes Avanzadas                | Redes de Computadoras
 Ingeniería de Software I       | 
 Ingeniería de Software II      | Ingeniería de Software I
 Arquitectura de Software       | Ingeniería de Software II
 Fundamentos de Seguridad       | 
 Criptografía                   | Matemáticas Discretas
 Criptografía                   | Fundamentos de Seguridad
 Ethical Hacking                | Criptografía
 Sistemas de Información        | 
 Business Intelligence          | Bases de Datos
 Business Intelligence          | Sistemas de Información
(25 rows)

\echo '24. Profesores TIT que imparten grupos en 2024-1'
24. Profesores TIT que imparten grupos en 2024-1
SELECT COUNT(DISTINCT p.dni) AS total
FROM profesores p
JOIN grupos g ON p.dni = g.dni_profesor
WHERE p.categoria = 'TIT'
AND g.semestre = '2024-1';
 total 
-------
     6
(1 row)

\echo '25. Estudiantes con tutor de Matematicas'
25. Estudiantes con tutor de Matematicas
SELECT COUNT(*) AS total
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.dni
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';
 total 
-------
     2
(1 row)

\echo '26. Profesor con salario mas alto'
26. Profesor con salario mas alto
SELECT CONCAT(nombre,' ',apellido) AS profesor, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);
        profesor         | salario  
-------------------------+----------
 Patricia Hernández Cruz | 60000.00
(1 row)

\echo '27. Profesores con salario superior al promedio'
27. Profesores con salario superior al promedio
SELECT COUNT(*) AS total
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);
 total 
-------
     6
(1 row)

\echo '28. Estudiante con promedio mas alto'
28. Estudiante con promedio mas alto
SELECT CONCAT(nombre,' ',apellido) AS estudiante, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);
     estudiante     | promedio 
--------------------+----------
 Carmen Flores Vega |     9.50
(1 row)

\echo '29. Asignaturas con creditos superiores al promedio'
29. Asignaturas con creditos superiores al promedio
SELECT COUNT(*) AS total
FROM asignaturas
WHERE creditos_teoria + creditos_practica >
(
    SELECT AVG(creditos_teoria + creditos_practica)
    FROM asignaturas
);
 total 
-------
     6
(1 row)

\echo '30. Departamento con mayor presupuesto'
30. Departamento con mayor presupuesto
SELECT nombre, presupuesto
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos);
         nombre          | presupuesto 
-------------------------+-------------
 Inteligencia Artificial |   600000.00
(1 row)

\echo '31. Departamento con mas profesores'
31. Departamento con mas profesores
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
           nombre           | cantidad 
----------------------------+----------
 Ciencias de la Computación |        3
(1 row)

\echo '32. Profesor que imparte mas grupos en 2024-1'
32. Profesor que imparte mas grupos en 2024-1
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
      profesor       | grupos 
---------------------+--------
 Ana García Martínez |      4
(1 row)

\echo '33. Tutores con mas de dos estudiantes'
33. Tutores con mas de dos estudiantes
SELECT CONCAT(p.nombre,' ',p.apellido) AS tutor,
       COUNT(e.matricula) AS estudiantes
FROM profesores p
JOIN estudiantes e ON p.dni = e.tutor_dni
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(e.matricula) > 2;
        tutor        | estudiantes 
---------------------+-------------
 Ana García Martínez |           3
(1 row)

\echo '34. Promedio de calificaciones finales aprobadas'
34. Promedio de calificaciones finales aprobadas
SELECT ROUND(AVG(calificacion_final),2) AS promedio
FROM inscripciones
WHERE estado = 'Aprobado';
 promedio 
----------
     8.88
(1 row)

\echo '35. Asignaturas por nivel'
35. Asignaturas por nivel
SELECT nivel, COUNT(*) AS cantidad
FROM asignaturas
GROUP BY nivel
ORDER BY nivel;
      nivel      | cantidad 
-----------------+----------
 Avanzado        |        7
 Básico          |        4
 Especialización |        2
 Intermedio      |        8
(4 rows)

\echo '36. Grupos al limite o sobrecupo'
36. Grupos al limite o sobrecupo
SELECT COUNT(*) AS total
FROM grupos
WHERE inscritos >= cupo;
 total 
-------
     2
(1 row)

\echo '37. Asignaturas sin prerequisitos'
37. Asignaturas sin prerequisitos
SELECT COUNT(*) AS total
FROM asignaturas a
WHERE NOT EXISTS (
    SELECT 1
    FROM prerequisitos p
    WHERE p.asignatura = a.codigo
);
 total 
-------
     6
(1 row)

\echo '38. Profesores que no imparten grupos en 2024-1'
38. Profesores que no imparten grupos en 2024-1
SELECT COUNT(*) AS total
FROM profesores p
WHERE NOT EXISTS (
    SELECT 1
    FROM grupos g
    WHERE g.dni_profesor = p.dni
    AND g.semestre = '2024-1'
);
 total 
-------
     1
(1 row)

\echo '39. Estudiantes con promedio superior al general'
39. Estudiantes con promedio superior al general
SELECT COUNT(*) AS total
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);
 total 
-------
     8
(1 row)

\echo '40. Asignatura con mas inscripciones en 2024-1'
40. Asignatura con mas inscripciones en 2024-1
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
        nombre        | inscripciones 
----------------------+---------------
 Estructuras de Datos |             3
(1 row)


```
