-- ============================================
-- BASE DE DATOS: SISTEMA DE GESTIÓN UNIVERSITARIA
-- Archivo: DML_ANSISQL.sql
-- Compatible con: MySQL 8.0+, MariaDB 10.3+, PostgreSQL 10+
-- Fecha: 2025-10-28 · revisado 2026-10-27 (semestre 2027-1)
--
-- IMPORTANTE: ejecute SIEMPRE primero el DDL, que borra y recrea la base, y
-- después este archivo. Si ejecuta este archivo dos veces seguidas, los
-- INSERT fallan por llaves duplicadas y los id generados ya no coinciden con
-- los que usan las inscripciones: ese no es un error del script.
-- ============================================

-- ============================================
-- INSERTAR DATOS: DEPARTAMENTOS
-- ============================================
INSERT INTO departamentos (nombre, presupuesto, edificio, telefono) VALUES
('Ciencias de la Computación', 500000.00, 'Edificio A', '555-1000'),
('Matemáticas', 450000.00, 'Edificio B', '555-2000'),
('Ingeniería de Software', 550000.00, 'Edificio C', '555-3000'),
('Sistemas de Información', 480000.00, 'Edificio A', '555-4000'),
('Inteligencia Artificial', 600000.00, 'Edificio D', '555-5000'),
('Redes y Telecomunicaciones', 520000.00, 'Edificio E', '555-6000'),
('Seguridad Informática', 530000.00, 'Edificio F', '555-7000');

-- ============================================
-- INSERTAR DATOS: PROFESORES
-- ============================================
INSERT INTO profesores (DNI, nombre, apellido, categoria, id_departamento, fecha_ingreso, salario, email, jefe_departamento) VALUES
('P001', 'Ana', 'García Martínez', 'TIT', 1, DATE '2015-09-01', 55000.00, 'ana.garcia@uni.edu', TRUE),
('P002', 'Luis', 'Pérez Rodríguez', 'ASO', 1, DATE '2018-03-15', 42000.00, 'luis.perez@uni.edu', FALSE),
('P003', 'María', 'López Fernández', 'TIT', 2, DATE '2010-06-20', 58000.00, 'maria.lopez@uni.edu', TRUE),
('P004', 'Carlos', 'Ruiz Sánchez', 'ASO', 3, DATE '2020-01-10', 40000.00, 'carlos.ruiz@uni.edu', FALSE),
('P005', 'Laura', 'Gómez Torres', 'TIT', 3, DATE '2012-09-01', 56000.00, 'laura.gomez@uni.edu', TRUE),
('P006', 'Jorge', 'Martín Díaz', 'ASO', 4, DATE '2019-02-15', 41000.00, 'jorge.martin@uni.edu', TRUE),
('P007', 'Patricia', 'Hernández Cruz', 'TIT', 5, DATE '2016-08-25', 60000.00, 'patricia.hernandez@uni.edu', TRUE),
('P008', 'Roberto', 'Silva Moreno', 'AUX', 1, DATE '2021-01-10', 32000.00, 'roberto.silva@uni.edu', FALSE),
('P009', 'Carmen', 'Vega Ramírez', 'ASO', 5, DATE '2017-05-20', 43000.00, 'carmen.vega@uni.edu', FALSE),
('P010', 'Miguel', 'Torres Castillo', 'TIT', 6, DATE '2013-03-15', 57000.00, 'miguel.torres@uni.edu', TRUE),
('P011', 'Elena', 'Jiménez Ortiz', 'ASO', 6, DATE '2018-09-01', 42000.00, 'elena.jimenez@uni.edu', FALSE),
('P012', 'Fernando', 'Castro Mora', 'TIT', 7, DATE '2014-02-10', 59000.00, 'fernando.castro@uni.edu', TRUE),
('P013', 'Isabel', 'Ramos Vargas', 'ASO', 7, DATE '2019-06-15', 41000.00, 'isabel.ramos@uni.edu', FALSE),
('P014', 'Diego', 'Flores Núñez', 'AUX', 2, DATE '2022-01-20', 30000.00, 'diego.flores@uni.edu', FALSE),
('P015', 'Sofía', 'Mendoza Cruz', 'VIS', 4, DATE '2023-02-01', 38000.00, 'sofia.mendoza@uni.edu', FALSE);

-- ============================================
-- INSERTAR DATOS: ASIGNATURAS
-- ============================================
INSERT INTO asignaturas (codigo, nombre, creditos_teoria, creditos_practica, nivel, id_departamento, cupo_maximo) VALUES
('CS101', 'Introducción a la Programación', 4.0, 2.0, 'Básico', 1, 40),
('CS102', 'Estructuras de Datos', 4.0, 2.0, 'Básico', 1, 35),
('CS201', 'Algoritmos Avanzados', 4.0, 2.0, 'Intermedio', 1, 30),
('CS202', 'Bases de Datos', 4.0, 3.0, 'Intermedio', 1, 35),
('CS301', 'Inteligencia Artificial', 4.0, 2.0, 'Avanzado', 5, 25),
('CS302', 'Aprendizaje Automático', 4.0, 3.0, 'Avanzado', 5, 20),
('CS401', 'Deep Learning', 3.0, 3.0, 'Especialización', 5, 15),
('MA101', 'Cálculo I', 5.0, 1.0, 'Básico', 2, 45),
('MA102', 'Cálculo II', 5.0, 1.0, 'Básico', 2, 40),
('MA201', 'Álgebra Lineal', 4.0, 2.0, 'Intermedio', 2, 35),
('MA301', 'Matemáticas Discretas', 4.0, 2.0, 'Avanzado', 2, 30),
('SE201', 'Ingeniería de Software I', 4.0, 2.0, 'Intermedio', 3, 35),
('SE202', 'Ingeniería de Software II', 4.0, 3.0, 'Intermedio', 3, 30),
('SE301', 'Arquitectura de Software', 4.0, 2.0, 'Avanzado', 3, 25),
('SI201', 'Sistemas de Información', 4.0, 2.0, 'Intermedio', 4, 30),
('SI301', 'Business Intelligence', 3.0, 3.0, 'Avanzado', 4, 25),
('NET201', 'Redes de Computadoras', 4.0, 3.0, 'Intermedio', 6, 30),
('NET301', 'Redes Avanzadas', 3.0, 3.0, 'Avanzado', 6, 20),
('SEC201', 'Fundamentos de Seguridad', 4.0, 2.0, 'Intermedio', 7, 30),
('SEC301', 'Criptografía', 4.0, 3.0, 'Avanzado', 7, 20),
('SEC401', 'Ethical Hacking', 3.0, 4.0, 'Especialización', 7, 15);

-- ============================================
-- INSERTAR DATOS: PREREQUISITOS
-- ============================================
INSERT INTO prerequisitos (asignatura, prerequisito, obligatorio) VALUES
('CS102', 'CS101', TRUE),
('CS201', 'CS102', TRUE),
('CS202', 'CS102', TRUE),
('CS301', 'CS201', TRUE),
('CS301', 'MA201', TRUE),
('CS302', 'CS301', TRUE),
('CS302', 'MA301', TRUE),
('CS401', 'CS302', TRUE),
('MA102', 'MA101', TRUE),
('MA201', 'MA102', TRUE),
('MA301', 'MA201', FALSE),
('SE202', 'SE201', TRUE),
('SE301', 'SE202', TRUE),
('SI301', 'SI201', TRUE),
('SI301', 'CS202', TRUE),
('NET301', 'NET201', TRUE),
('SEC301', 'SEC201', TRUE),
('SEC301', 'MA301', TRUE),
('SEC401', 'SEC301', TRUE);

-- ============================================
-- INSERTAR DATOS: ESTUDIANTES
-- ============================================
INSERT INTO estudiantes (matricula, nombre, apellido, fecha_nacimiento, email, telefono, direccion, fecha_ingreso, creditos_acumulados, promedio, tutor_dni) VALUES
('2023-001', 'Juan', 'Pérez López', DATE '2005-03-15', 'juan.perez@estudiante.edu', '555-0101', 'Calle Luna 123', DATE '2023-08-01', 24, 8.50, 'P001'),
('2023-002', 'María', 'González Ruiz', DATE '2004-07-22', 'maria.gonzalez@estudiante.edu', '555-0102', 'Av. Sol 456', DATE '2023-08-01', 30, 9.20, 'P001'),
('2023-003', 'Pedro', 'Martínez Silva', DATE '2005-11-08', 'pedro.martinez@estudiante.edu', '555-0103', 'Calle Estrella 789', DATE '2023-08-01', 18, 7.80, 'P002'),
('2023-004', 'Laura', 'Sánchez Torres', DATE '2004-05-30', 'laura.sanchez@estudiante.edu', '555-0104', 'Av. Libertad 321', DATE '2023-08-01', 27, 8.90, 'P003'),
('2023-005', 'Diego', 'Ramírez Cruz', DATE '2005-09-12', 'diego.ramirez@estudiante.edu', '555-0105', 'Calle Paz 654', DATE '2023-08-01', 21, 8.10, 'P003'),
('2022-001', 'Carmen', 'Flores Vega', DATE '2003-12-25', 'carmen.flores@estudiante.edu', '555-0106', 'Av. Central 147', DATE '2022-08-01', 54, 9.50, 'P005'),
('2022-002', 'Roberto', 'Castro Mora', DATE '2004-02-18', 'roberto.castro@estudiante.edu', '555-0107', 'Calle Norte 258', DATE '2022-08-01', 48, 8.70, 'P005'),
('2022-003', 'Ana', 'Jiménez Ortiz', DATE '2003-08-05', 'ana.jimenez@estudiante.edu', '555-0108', 'Av. Sur 369', DATE '2022-08-01', 51, 9.10, 'P007'),
('2022-004', 'Luis', 'Torres Ramos', DATE '2004-06-14', 'luis.torres@estudiante.edu', '555-0109', 'Calle Este 741', DATE '2022-08-01', 45, 8.40, 'P007'),
('2022-005', 'Isabel', 'Vargas Núñez', DATE '2003-10-28', 'isabel.vargas@estudiante.edu', '555-0110', 'Av. Oeste 852', DATE '2022-08-01', 57, 9.30, 'P010'),
('2021-001', 'Andrés', 'Morales Herrera', DATE '2002-04-10', 'andres.morales@estudiante.edu', '555-0111', 'Calle Reforma 963', DATE '2021-08-01', 84, 8.80, 'P012'),
('2021-002', 'Gabriela', 'Ríos Delgado', DATE '2003-01-20', 'gabriela.rios@estudiante.edu', '555-0112', 'Av. Juárez 159', DATE '2021-08-01', 90, 9.40, 'P012'),
('2021-003', 'Francisco', 'Navarro Campos', DATE '2002-09-05', 'francisco.navarro@estudiante.edu', '555-0113', 'Calle Hidalgo 753', DATE '2021-08-01', 78, 8.60, 'P001'),
('2024-001', 'Valentina', 'Rojas Méndez', DATE '2006-02-28', 'valentina.rojas@estudiante.edu', '555-0114', 'Av. Insurgentes 357', DATE '2024-08-01', 12, 8.20, 'P002'),
('2024-002', 'Sebastián', 'Guzmán Parra', DATE '2005-12-10', 'sebastian.guzman@estudiante.edu', '555-0115', 'Calle Madero 951', DATE '2024-08-01', 9, 7.90, 'P006');

-- ============================================
-- INSERTAR DATOS: GRUPOS
-- La columna inscritos es la cifra oficial de control escolar: cuenta a todos
-- los alumnos del grupo, no solo a los 15 que trae esta base de ejemplo, por eso
-- no coincide con el número de filas de inscripciones.
-- Revisión 2027-1: CS101-B queda exactamente en su cupo y MA101-B con sobrecupo,
-- para que la pregunta 36 tenga casos; CS102-B pasa de P008 a P001, para que la
-- pregunta 32 no tenga empate y la 38 tenga un profesor sin grupos.
-- ============================================
INSERT INTO grupos (codigo_asignatura, dni_profesor, numero_grupo, horario, aula, cupo, inscritos, semestre) VALUES
('CS101', 'P001', 'A', 'Lun-Mie 8-10', 'A101', 40, 35, '2024-1'),
('CS101', 'P002', 'B', 'Mar-Jue 10-12', 'A102', 40, 40, '2024-1'),
('CS102', 'P001', 'A', 'Lun-Mie 10-12', 'A103', 35, 30, '2024-1'),
('CS102', 'P001', 'B', 'Mar-Jue 14-16', 'A104', 35, 28, '2024-1'),
('CS201', 'P002', 'A', 'Lun-Mie 14-16', 'A105', 30, 25, '2024-1'),
('CS202', 'P001', 'A', 'Mar-Jue 8-10', 'B201', 35, 32, '2024-1'),
('CS301', 'P007', 'A', 'Mie-Vie 10-12', 'D301', 25, 20, '2024-1'),
('CS302', 'P007', 'A', 'Lun-Mie 16-18', 'D302', 20, 15, '2024-1'),
('CS401', 'P009', 'A', 'Mar-Jue 16-18', 'D303', 15, 12, '2024-1'),
('MA101', 'P003', 'A', 'Lun-Mie-Vie 8-9', 'B101', 45, 40, '2024-1'),
('MA101', 'P014', 'B', 'Mar-Jue-Vie 9-10', 'B102', 45, 46, '2024-1'),
('MA102', 'P003', 'A', 'Lun-Mie-Vie 10-11', 'B103', 40, 35, '2024-1'),
('MA201', 'P003', 'A', 'Mar-Jue 14-16', 'B201', 35, 30, '2024-1'),
('MA301', 'P014', 'A', 'Mie-Vie 14-16', 'B202', 30, 22, '2024-1'),
('SE201', 'P004', 'A', 'Lun-Mie 8-10', 'C101', 35, 30, '2024-1'),
('SE202', 'P005', 'A', 'Mar-Jue 10-12', 'C102', 30, 25, '2024-1'),
('SE301', 'P005', 'A', 'Mie-Vie 14-16', 'C103', 25, 18, '2024-1'),
('SI201', 'P006', 'A', 'Lun-Mie 10-12', 'A201', 30, 28, '2024-1'),
('SI301', 'P015', 'A', 'Mar-Jue 14-16', 'A202', 25, 20, '2024-1'),
('NET201', 'P010', 'A', 'Lun-Mie 14-16', 'E101', 30, 27, '2024-1'),
('NET301', 'P011', 'A', 'Mar-Jue 16-18', 'E102', 20, 15, '2024-1'),
('SEC201', 'P012', 'A', 'Mie-Vie 8-10', 'F101', 30, 25, '2024-1'),
('SEC301', 'P013', 'A', 'Lun-Mie 16-18', 'F102', 20, 16, '2024-1'),
('SEC401', 'P012', 'A', 'Mar-Jue 18-20', 'F103', 15, 10, '2024-1');

-- ============================================
-- INSERTAR DATOS: INSCRIPCIONES
-- ============================================
INSERT INTO inscripciones (matricula_estudiante, id_grupo, fecha_inscripcion, calificacion_parcial1, calificacion_parcial2, calificacion_parcial3, calificacion_final, estado) VALUES
('2024-001', 1, DATE '2024-08-15', 8.0, 7.5, NULL, NULL, 'Cursando'),
('2024-001', 10, DATE '2024-08-15', 7.8, 8.2, NULL, NULL, 'Cursando'),
('2024-002', 1, DATE '2024-08-15', 8.5, 8.0, NULL, NULL, 'Cursando'),
('2024-002', 10, DATE '2024-08-15', 8.0, 7.5, NULL, NULL, 'Cursando'),
('2023-001', 3, DATE '2024-08-15', 9.0, 8.5, 9.0, 8.83, 'Aprobado'),
('2023-001', 6, DATE '2024-08-15', 8.5, 9.0, NULL, NULL, 'Cursando'),
('2023-002', 3, DATE '2024-08-15', 9.5, 9.0, 9.5, 9.33, 'Aprobado'),
('2023-002', 5, DATE '2024-08-15', 9.0, 9.5, NULL, NULL, 'Cursando'),
('2023-003', 4, DATE '2024-08-15', 7.5, 7.0, 8.0, 7.50, 'Aprobado'),
('2023-003', 12, DATE '2024-08-15', 7.8, 8.0, NULL, NULL, 'Cursando'),
('2023-004', 13, DATE '2024-08-15', 9.0, 8.8, 9.2, 9.00, 'Aprobado'),
('2023-004', 15, DATE '2024-08-15', 8.5, 8.0, NULL, NULL, 'Cursando'),
('2023-005', 12, DATE '2024-08-15', 8.0, 7.5, 8.5, 8.00, 'Aprobado'),
('2023-005', 18, DATE '2024-08-15', 8.2, 8.5, NULL, NULL, 'Cursando'),
('2022-001', 7, DATE '2024-08-15', 9.5, 9.0, 9.8, 9.43, 'Aprobado'),
('2022-001', 8, DATE '2024-08-15', 9.0, 9.5, NULL, NULL, 'Cursando'),
('2022-001', 17, DATE '2024-08-15', 9.2, 9.0, 9.5, 9.23, 'Aprobado'),
('2022-002', 6, DATE '2024-08-15', 8.5, 8.0, 8.8, 8.43, 'Aprobado'),
('2022-002', 16, DATE '2024-08-15', 8.0, 8.5, NULL, NULL, 'Cursando'),
('2022-003', 7, DATE '2024-08-15', 9.8, 9.5, 9.9, 9.73, 'Aprobado'),
('2022-003', 19, DATE '2024-08-15', 9.0, 9.2, NULL, NULL, 'Cursando'),
('2022-004', 5, DATE '2024-08-15', 8.0, 8.5, 8.2, 8.23, 'Aprobado'),
('2022-004', 20, DATE '2024-08-15', 8.5, 8.0, NULL, NULL, 'Cursando'),
('2022-005', 20, DATE '2024-08-15', 9.5, 9.0, 9.3, 9.27, 'Aprobado'),
('2022-005', 21, DATE '2024-08-15', 9.0, 8.8, NULL, NULL, 'Cursando'),
('2021-001', 9, DATE '2024-08-15', 8.5, 8.8, NULL, NULL, 'Cursando'),
('2021-001', 23, DATE '2024-08-15', 9.0, 8.5, 9.2, 8.90, 'Aprobado'),
('2021-002', 9, DATE '2024-08-15', 9.5, 9.8, NULL, NULL, 'Cursando'),
('2021-002', 24, DATE '2024-08-15', 9.8, 9.5, 9.9, 9.73, 'Aprobado'),
('2021-003', 8, DATE '2024-08-15', 8.8, 8.5, 9.0, 8.77, 'Aprobado'),
('2021-003', 22, DATE '2024-08-15', 8.5, 9.0, NULL, NULL, 'Cursando');

-- ============================================
-- INSERTAR DATOS: PROYECTOS_INVESTIGACION
-- ============================================
INSERT INTO proyectos_investigacion (titulo, descripcion, dni_investigador_principal, id_departamento, fecha_inicio, fecha_fin, presupuesto, estado) VALUES
('Optimización de Algoritmos de Búsqueda', 'Investigación sobre algoritmos de búsqueda eficientes en grandes volúmenes de datos', 'P001', 1, DATE '2023-01-15', DATE '2025-01-15', 150000.00, 'En_curso'),
('Machine Learning para Diagnóstico Médico', 'Aplicación de técnicas de ML en diagnóstico temprano de enfermedades', 'P007', 5, DATE '2023-06-01', NULL, 250000.00, 'En_curso'),
('Sistemas Distribuidos de Alta Disponibilidad', 'Desarrollo de arquitecturas distribuidas tolerantes a fallos', 'P005', 3, DATE '2022-09-01', DATE '2024-09-01', 180000.00, 'Finalizado'),
('Criptografía Post-Cuántica', 'Investigación en algoritmos criptográficos resistentes a computación cuántica', 'P012', 7, DATE '2024-01-10', NULL, 200000.00, 'En_curso'),
('Optimización de Redes 5G', 'Mejora del rendimiento en redes de quinta generación', 'P010', 6, DATE '2023-03-15', NULL, 175000.00, 'En_curso'),
('Business Intelligence para PYMEs', 'Desarrollo de herramientas BI accesibles para pequeñas empresas', 'P006', 4, DATE '2023-08-01', DATE '2024-12-31', 120000.00, 'En_curso'),
('Detección de Intrusiones con IA', 'Sistema de detección de amenazas usando inteligencia artificial', 'P012', 7, DATE '2022-05-01', DATE '2024-05-01', 190000.00, 'Finalizado'),
('Modelado Matemático de Sistemas Complejos', 'Aplicación de matemáticas avanzadas a sistemas dinámicos', 'P003', 2, DATE '2023-02-20', NULL, 140000.00, 'En_curso');

-- ============================================
-- INSERTAR DATOS: COLABORADORES_PROYECTO
-- ============================================
INSERT INTO colaboradores_proyecto (id_proyecto, dni_colaborador, rol, horas_semanales, fecha_inicio, fecha_fin) VALUES
(1, 'P002', 'Co-investigador', 10, DATE '2023-01-15', NULL),
(1, 'P008', 'Asistente de Investigación', 15, DATE '2023-02-01', NULL),
(2, 'P009', 'Co-investigador', 12, DATE '2023-06-01', NULL),
(2, 'P001', 'Asesor', 5, DATE '2023-06-15', NULL),
(3, 'P004', 'Co-investigador', 10, DATE '2022-09-01', DATE '2024-09-01'),
(4, 'P013', 'Co-investigador', 12, DATE '2024-01-10', NULL),
(4, 'P003', 'Asesor Matemático', 6, DATE '2024-02-01', NULL),
(5, 'P011', 'Co-investigador', 10, DATE '2023-03-15', NULL),
(6, 'P015', 'Co-investigador', 8, DATE '2023-08-01', NULL),
(7, 'P013', 'Co-investigador', 10, DATE '2022-05-01', DATE '2024-05-01'),
(7, 'P007', 'Asesor en IA', 5, DATE '2022-06-01', DATE '2024-05-01'),
(8, 'P014', 'Asistente de Investigación', 12, DATE '2023-02-20', NULL);

-- ============================================
-- INSERTAR DATOS: PUBLICACIONES
-- ============================================
INSERT INTO publicaciones (titulo, revista, anio, doi, id_proyecto, tipo) VALUES
('Efficient Search Algorithms for Big Data Applications', 'Journal of Computer Science', 2024, '10.1234/jcs.2024.001', 1, 'Artículo'),
('Deep Learning Approaches for Medical Diagnosis', 'Nature Machine Intelligence', 2024, '10.1038/nmi.2024.045', 2, 'Artículo'),
('Distributed Systems: Theory and Practice', 'ACM Computing Surveys', 2024, '10.1145/acm.2024.123', 3, 'Artículo'),
('Post-Quantum Cryptography: A Survey', 'IEEE Security & Privacy', 2024, '10.1109/isp.2024.089', 4, 'Artículo'),
('5G Network Optimization Techniques', 'IEEE Communications Magazine', 2024, '10.1109/com.2024.567', 5, 'Artículo'),
('Business Intelligence for Small Enterprises', 'Information Systems Research', 2024, '10.1287/isr.2024.234', 6, 'Artículo'),
('AI-based Intrusion Detection Systems', 'Computers & Security', 2023, '10.1016/cs.2023.678', 7, 'Artículo'),
('Mathematical Modeling of Complex Systems', 'Applied Mathematics and Computation', 2024, '10.1016/amc.2024.345', 8, 'Artículo'),
('Machine Learning in Healthcare: Challenges and Opportunities', 'Proceedings of ICML 2024', 2024, '10.5555/icml.2024.789', 2, 'Conferencia'),
('Security in Distributed Cloud Environments', 'Cloud Computing Handbook', 2024, '10.1007/book.2024.456', 3, 'Capítulo');

-- ============================================
-- INSERTAR DATOS: AUTORES_PUBLICACION
-- ============================================
INSERT INTO autores_publicacion (id_publicacion, dni_autor, orden_autoria) VALUES
(1, 'P001', 1),
(1, 'P002', 2),
(1, 'P008', 3),
(2, 'P007', 1),
(2, 'P009', 2),
(2, 'P001', 3),
(3, 'P005', 1),
(3, 'P004', 2),
(4, 'P012', 1),
(4, 'P013', 2),
(4, 'P003', 3),
(5, 'P010', 1),
(5, 'P011', 2),
(6, 'P006', 1),
(6, 'P015', 2),
(7, 'P012', 1),
(7, 'P013', 2),
(7, 'P007', 3),
(8, 'P003', 1),
(8, 'P014', 2),
(9, 'P007', 1),
(9, 'P009', 2),
(10, 'P005', 1),
(10, 'P004', 2);

-- ============================================
-- INSERTAR DATOS: TUTORIAS
-- ============================================
INSERT INTO tutorias (dni_profesor, matricula_estudiante, asignatura, fecha_tutoria, duracion_minutos, tema, observaciones) VALUES
('P001', '2023-001', 'CS102', TIMESTAMP '2024-09-15 10:00:00', 60, 'Listas enlazadas y recursión', 'Estudiante muestra buen progreso'),
('P001', '2023-002', 'CS102', TIMESTAMP '2024-09-20 14:00:00', 90, 'Árboles binarios', 'Excelente comprensión del tema'),
('P002', '2023-003', 'CS201', TIMESTAMP '2024-09-18 11:00:00', 60, 'Análisis de complejidad algoritmica', 'Requiere más práctica'),
('P003', '2023-004', 'MA201', TIMESTAMP '2024-09-22 15:00:00', 60, 'Espacios vectoriales', 'Buena participación'),
('P003', '2023-005', 'MA102', TIMESTAMP '2024-09-25 09:00:00', 60, 'Integrales definidas', 'Necesita reforzar conceptos básicos'),
('P005', '2022-002', 'SE202', TIMESTAMP '2024-10-01 16:00:00', 75, 'Patrones de diseño', 'Excelente aplicación práctica'),
('P007', '2022-001', 'CS301', TIMESTAMP '2024-10-05 10:00:00', 90, 'Algoritmos genéticos', 'Estudiante muy interesado en el tema'),
('P007', '2022-003', 'CS301', TIMESTAMP '2024-10-08 14:00:00', 60, 'Redes neuronales básicas', 'Buen entendimiento teórico'),
('P010', '2022-004', 'NET201', TIMESTAMP '2024-09-28 11:00:00', 60, 'Protocolo TCP/IP', 'Requiere más práctica de laboratorio'),
('P012', '2021-001', 'SEC201', TIMESTAMP '2024-10-03 15:00:00', 60, 'Tipos de ataques cibernéticos', 'Muy participativo'),
('P012', '2021-002', 'SEC401', TIMESTAMP '2024-10-10 16:00:00', 90, 'Técnicas de penetration testing', 'Excelente nivel técnico'),
('P001', '2024-001', 'CS101', TIMESTAMP '2024-10-12 10:00:00', 45, 'Introducción a funciones', 'Primer tutoría, buen inicio'),
('P006', '2023-005', 'SI201', TIMESTAMP '2024-10-07 13:00:00', 60, 'Modelado de procesos de negocio', 'Buena comprensión conceptual');

-- ============================================
-- INSERTAR DATOS: EVALUACIONES_DOCENTES
-- ============================================
INSERT INTO evaluaciones_docentes (id_grupo, matricula_estudiante, puntaje_dominio, puntaje_metodologia, puntaje_puntualidad, puntaje_comunicacion, comentarios, fecha_evaluacion) VALUES
(1, '2024-001', 5, 5, 5, 5, 'Excelente profesor, explica muy bien los conceptos', DATE '2024-10-15'),
(1, '2024-002', 5, 4, 5, 5, 'Muy buena metodología de enseñanza', DATE '2024-10-15'),
(3, '2023-001', 5, 5, 5, 4, 'Domina completamente el tema', DATE '2024-10-16'),
(3, '2023-002', 5, 5, 5, 5, 'Mejor profesor que he tenido', DATE '2024-10-16'),
(7, '2022-001', 5, 5, 5, 5, 'Inspirador y muy conocedor del tema', DATE '2024-10-17'),
(7, '2022-003', 5, 4, 5, 5, 'Excelente manejo de IA', DATE '2024-10-17'),
(10, '2024-001', 4, 5, 5, 4, 'Buen profesor, a veces va muy rápido', DATE '2024-10-18'),
(12, '2023-005', 4, 4, 4, 4, 'Buen profesor en general', DATE '2024-10-18'),
(15, '2023-004', 5, 5, 4, 5, 'Excelente en ingeniería de software', DATE '2024-10-19'),
(20, '2022-004', 5, 4, 5, 5, 'Muy buen profesor de redes', DATE '2024-10-20');

-- ============================================
-- INSERTAR DATOS: HISTORIAL_CAMBIOS_ACADEMICOS
-- ============================================
INSERT INTO historial_cambios_academicos (tipo_cambio, entidad_afectada, id_entidad_anterior, id_entidad_nueva, usuario_responsable, motivo) VALUES
('Cambio_Grupo', 'inscripcion', '1', '2', 'admin_academico', 'Conflicto de horario'),
('Cambio_Tutor', 'estudiante', 'P002', 'P001', 'coordinador', 'Cambio de especialidad del estudiante'),
('Cambio_Departamento', 'profesor', '3', '2', 'director', 'Reestructuración departamental'),
('Cambio_Codigo', 'asignatura', 'CS100', 'CS101', 'admin_academico', 'Estandarización de códigos');

-- ============================================
-- CONSULTAS DE VERIFICACIÓN
-- ============================================

-- Contar registros por tabla
SELECT 'departamentos' as Tabla, COUNT(*) as Registros FROM departamentos
UNION ALL SELECT 'profesores', COUNT(*) FROM profesores
UNION ALL SELECT 'asignaturas', COUNT(*) FROM asignaturas
UNION ALL SELECT 'prerequisitos', COUNT(*) FROM prerequisitos
UNION ALL SELECT 'estudiantes', COUNT(*) FROM estudiantes
UNION ALL SELECT 'grupos', COUNT(*) FROM grupos
UNION ALL SELECT 'inscripciones', COUNT(*) FROM inscripciones
UNION ALL SELECT 'proyectos_investigacion', COUNT(*) FROM proyectos_investigacion
UNION ALL SELECT 'colaboradores_proyecto', COUNT(*) FROM colaboradores_proyecto
UNION ALL SELECT 'publicaciones', COUNT(*) FROM publicaciones
UNION ALL SELECT 'autores_publicacion', COUNT(*) FROM autores_publicacion
UNION ALL SELECT 'tutorias', COUNT(*) FROM tutorias
UNION ALL SELECT 'evaluaciones_docentes', COUNT(*) FROM evaluaciones_docentes
UNION ALL SELECT 'historial_cambios_academicos', COUNT(*) FROM historial_cambios_academicos;

-- ============================================
-- FIN DEL ARCHIVO DML ANSI
-- ============================================