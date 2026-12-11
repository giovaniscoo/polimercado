-- ============================================
-- BASE DE DATOS: SISTEMA DE GESTIÓN UNIVERSITARIA
-- Archivo: DDL_PostgreSQL.sql
-- Compatible con: PostgreSQL 10+
-- Fecha: 2025-10-28 · revisado 2026-10-27 (semestre 2027-1)
-- ============================================

-- Eliminar base de datos si existe
DROP DATABASE IF EXISTS universidad_avanzada;

-- Crear base de datos
CREATE DATABASE universidad_avanzada
    WITH
    ENCODING = 'UTF8'
    -- Corrección 2027-1: 'en_US.UTF-8' no existe en muchos Windows ni en
    -- imágenes de Docker; la configuración regional C existe en todas.
    LC_COLLATE = 'C'
    LC_CTYPE = 'C'
    TEMPLATE = template0;

-- Conectar a la base de datos
\c universidad_avanzada

-- ============================================
-- VERIFICAR CONEXIÓN
-- ============================================
SELECT current_database() as base_datos_actual;

-- ============================================
-- TABLA: DEPARTAMENTOS
-- ============================================
CREATE TABLE departamentos (
    id_departamento SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    presupuesto NUMERIC(10,2),
    edificio VARCHAR(20),
    telefono VARCHAR(15)
);

-- ============================================
-- TABLA: PROFESORES
-- ============================================
CREATE TABLE profesores (
    DNI VARCHAR(10) PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    apellido VARCHAR(40) NOT NULL,
    categoria VARCHAR(3) NOT NULL,
    id_departamento INTEGER,
    fecha_ingreso DATE NOT NULL,
    salario NUMERIC(8,2) NOT NULL,
    email VARCHAR(50) UNIQUE,
    jefe_departamento BOOLEAN DEFAULT FALSE,
    CONSTRAINT chk_prof_categoria CHECK (categoria IN ('TIT', 'ASO', 'AUX', 'VIS')),
    CONSTRAINT fk_prof_depto FOREIGN KEY (id_departamento) 
        REFERENCES departamentos(id_departamento) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE INDEX idx_prof_categoria ON profesores(categoria);
CREATE INDEX idx_prof_departamento ON profesores(id_departamento);

-- ============================================
-- TABLA: ASIGNATURAS
-- ============================================
CREATE TABLE asignaturas (
    codigo VARCHAR(8) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    creditos_teoria NUMERIC(3,1) NOT NULL,
    creditos_practica NUMERIC(3,1) NOT NULL,
    nivel VARCHAR(20) NOT NULL,
    id_departamento INTEGER NOT NULL,
    cupo_maximo INTEGER DEFAULT 30,
    activa BOOLEAN DEFAULT TRUE,
    CONSTRAINT chk_asig_nivel CHECK (nivel IN ('Básico', 'Intermedio', 'Avanzado', 'Especialización')),
    CONSTRAINT fk_asig_depto FOREIGN KEY (id_departamento) 
        REFERENCES departamentos(id_departamento) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

CREATE INDEX idx_asig_nivel ON asignaturas(nivel);
CREATE INDEX idx_asig_departamento ON asignaturas(id_departamento);

-- ============================================
-- TABLA: PREREQUISITOS
-- ============================================
CREATE TABLE prerequisitos (
    id_prerequisito SERIAL PRIMARY KEY,
    asignatura VARCHAR(8) NOT NULL,
    prerequisito VARCHAR(8) NOT NULL,
    obligatorio BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_prereq_asig FOREIGN KEY (asignatura) 
        REFERENCES asignaturas(codigo) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_prereq_prereq FOREIGN KEY (prerequisito) 
        REFERENCES asignaturas(codigo) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT uq_prereq UNIQUE (asignatura, prerequisito),
    CONSTRAINT chk_prereq_self CHECK (asignatura <> prerequisito)
);

CREATE INDEX idx_prereq_asignatura ON prerequisitos(asignatura);
CREATE INDEX idx_prereq_prerequisito ON prerequisitos(prerequisito);

-- ============================================
-- TABLA: ESTUDIANTES
-- ============================================
CREATE TABLE estudiantes (
    matricula VARCHAR(12) PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    apellido VARCHAR(40) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    email VARCHAR(50) UNIQUE NOT NULL,
    telefono VARCHAR(15),
    direccion VARCHAR(100),
    fecha_ingreso DATE NOT NULL,
    creditos_acumulados INTEGER DEFAULT 0,
    promedio NUMERIC(4,2) DEFAULT 0.00,
    tutor_dni VARCHAR(10),
    activo BOOLEAN DEFAULT TRUE,
    CONSTRAINT fk_est_tutor FOREIGN KEY (tutor_dni) 
        REFERENCES profesores(DNI) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE INDEX idx_est_tutor ON estudiantes(tutor_dni);
CREATE INDEX idx_est_activo ON estudiantes(activo);

-- ============================================
-- TABLA: GRUPOS
-- ============================================
CREATE TABLE grupos (
    id_grupo SERIAL PRIMARY KEY,
    codigo_asignatura VARCHAR(8) NOT NULL,
    dni_profesor VARCHAR(10),
    numero_grupo VARCHAR(5) NOT NULL,
    horario VARCHAR(30),
    aula VARCHAR(10),
    cupo INTEGER DEFAULT 30,
    inscritos INTEGER DEFAULT 0,
    semestre VARCHAR(10) NOT NULL,
    CONSTRAINT fk_grupo_asig FOREIGN KEY (codigo_asignatura) 
        REFERENCES asignaturas(codigo) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_grupo_prof FOREIGN KEY (dni_profesor) 
        REFERENCES profesores(DNI) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT uq_grupo UNIQUE (codigo_asignatura, numero_grupo, semestre)
);

CREATE INDEX idx_grupo_semestre ON grupos(semestre);
CREATE INDEX idx_grupo_profesor ON grupos(dni_profesor);

-- ============================================
-- TABLA: INSCRIPCIONES
-- ============================================
CREATE TABLE inscripciones (
    id_inscripcion SERIAL PRIMARY KEY,
    matricula_estudiante VARCHAR(12) NOT NULL,
    id_grupo INTEGER NOT NULL,
    fecha_inscripcion DATE NOT NULL,
    calificacion_parcial1 NUMERIC(4,2),
    calificacion_parcial2 NUMERIC(4,2),
    calificacion_parcial3 NUMERIC(4,2),
    calificacion_final NUMERIC(4,2),
    estado VARCHAR(10) DEFAULT 'Inscrito',
    CONSTRAINT chk_insc_estado CHECK (estado IN ('Inscrito', 'Cursando', 'Aprobado', 'Reprobado', 'Retirado')),
    CONSTRAINT fk_insc_est FOREIGN KEY (matricula_estudiante) 
        REFERENCES estudiantes(matricula) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_insc_grupo FOREIGN KEY (id_grupo) 
        REFERENCES grupos(id_grupo) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT uq_inscripcion UNIQUE (matricula_estudiante, id_grupo)
);

CREATE INDEX idx_insc_estado ON inscripciones(estado);
CREATE INDEX idx_insc_estudiante ON inscripciones(matricula_estudiante);

-- ============================================
-- TABLA: PROYECTOS_INVESTIGACION
-- ============================================
CREATE TABLE proyectos_investigacion (
    id_proyecto SERIAL PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    descripcion TEXT,
    dni_investigador_principal VARCHAR(10) NOT NULL,
    id_departamento INTEGER NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    presupuesto NUMERIC(10,2),
    estado VARCHAR(15) DEFAULT 'Propuesto',
    CONSTRAINT chk_proy_estado CHECK (estado IN ('Propuesto', 'En_curso', 'Finalizado', 'Cancelado')),
    CONSTRAINT fk_proy_invest FOREIGN KEY (dni_investigador_principal) 
        REFERENCES profesores(DNI) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_proy_depto FOREIGN KEY (id_departamento) 
        REFERENCES departamentos(id_departamento) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE
);

CREATE INDEX idx_proy_estado ON proyectos_investigacion(estado);
CREATE INDEX idx_proy_investigador ON proyectos_investigacion(dni_investigador_principal);

-- ============================================
-- TABLA: COLABORADORES_PROYECTO
-- ============================================
CREATE TABLE colaboradores_proyecto (
    id_colaboracion SERIAL PRIMARY KEY,
    id_proyecto INTEGER NOT NULL,
    dni_colaborador VARCHAR(10),
    rol VARCHAR(50),
    horas_semanales INTEGER,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    CONSTRAINT fk_colab_proy FOREIGN KEY (id_proyecto) 
        REFERENCES proyectos_investigacion(id_proyecto) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_colab_prof FOREIGN KEY (dni_colaborador) 
        REFERENCES profesores(DNI) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE INDEX idx_colab_proyecto ON colaboradores_proyecto(id_proyecto);
CREATE INDEX idx_colab_colaborador ON colaboradores_proyecto(dni_colaborador);

-- ============================================
-- TABLA: PUBLICACIONES
-- ============================================
CREATE TABLE publicaciones (
    id_publicacion SERIAL PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    revista VARCHAR(100),
    anio INTEGER NOT NULL,
    doi VARCHAR(50) UNIQUE,
    id_proyecto INTEGER,
    tipo VARCHAR(15) NOT NULL,
    CONSTRAINT chk_pub_tipo CHECK (tipo IN ('Artículo', 'Conferencia', 'Libro', 'Capítulo')),
    CONSTRAINT fk_pub_proy FOREIGN KEY (id_proyecto) 
        REFERENCES proyectos_investigacion(id_proyecto) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE INDEX idx_pub_anio ON publicaciones(anio);
CREATE INDEX idx_pub_tipo ON publicaciones(tipo);

-- ============================================
-- TABLA: AUTORES_PUBLICACION
-- ============================================
CREATE TABLE autores_publicacion (
    id_autoria SERIAL PRIMARY KEY,
    id_publicacion INTEGER NOT NULL,
    dni_autor VARCHAR(10),
    orden_autoria INTEGER NOT NULL,
    CONSTRAINT fk_autor_pub FOREIGN KEY (id_publicacion) 
        REFERENCES publicaciones(id_publicacion) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_autor_prof FOREIGN KEY (dni_autor) 
        REFERENCES profesores(DNI) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT uq_autoria UNIQUE (id_publicacion, orden_autoria)
);

CREATE INDEX idx_autor_publicacion ON autores_publicacion(id_publicacion);
CREATE INDEX idx_autor_autor ON autores_publicacion(dni_autor);

-- ============================================
-- TABLA: TUTORIAS
-- ============================================
CREATE TABLE tutorias (
    id_tutoria SERIAL PRIMARY KEY,
    dni_profesor VARCHAR(10),
    matricula_estudiante VARCHAR(12) NOT NULL,
    asignatura VARCHAR(8),
    fecha_tutoria TIMESTAMP NOT NULL,
    duracion_minutos INTEGER DEFAULT 60,
    tema VARCHAR(100),
    observaciones TEXT,
    CONSTRAINT fk_tut_prof FOREIGN KEY (dni_profesor) 
        REFERENCES profesores(DNI) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE,
    CONSTRAINT fk_tut_est FOREIGN KEY (matricula_estudiante) 
        REFERENCES estudiantes(matricula) 
        ON DELETE RESTRICT 
        ON UPDATE CASCADE,
    CONSTRAINT fk_tut_asig FOREIGN KEY (asignatura) 
        REFERENCES asignaturas(codigo) 
        ON DELETE SET NULL 
        ON UPDATE CASCADE
);

CREATE INDEX idx_tut_fecha ON tutorias(fecha_tutoria);
CREATE INDEX idx_tut_profesor ON tutorias(dni_profesor);
CREATE INDEX idx_tut_estudiante ON tutorias(matricula_estudiante);

-- ============================================
-- TABLA: EVALUACIONES_DOCENTES
-- ============================================
CREATE TABLE evaluaciones_docentes (
    id_evaluacion SERIAL PRIMARY KEY,
    id_grupo INTEGER NOT NULL,
    matricula_estudiante VARCHAR(12) NOT NULL,
    puntaje_dominio INTEGER,
    puntaje_metodologia INTEGER,
    puntaje_puntualidad INTEGER,
    puntaje_comunicacion INTEGER,
    comentarios TEXT,
    fecha_evaluacion DATE NOT NULL,
    CONSTRAINT chk_eval_dominio CHECK (puntaje_dominio BETWEEN 1 AND 5),
    CONSTRAINT chk_eval_metodologia CHECK (puntaje_metodologia BETWEEN 1 AND 5),
    CONSTRAINT chk_eval_puntualidad CHECK (puntaje_puntualidad BETWEEN 1 AND 5),
    CONSTRAINT chk_eval_comunicacion CHECK (puntaje_comunicacion BETWEEN 1 AND 5),
    CONSTRAINT fk_eval_grupo FOREIGN KEY (id_grupo) 
        REFERENCES grupos(id_grupo) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT fk_eval_est FOREIGN KEY (matricula_estudiante) 
        REFERENCES estudiantes(matricula) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    CONSTRAINT uq_evaluacion UNIQUE (id_grupo, matricula_estudiante)
);

CREATE INDEX idx_eval_fecha ON evaluaciones_docentes(fecha_evaluacion);

-- ============================================
-- TABLA: HISTORIAL_CAMBIOS_ACADEMICOS
-- ============================================
CREATE TABLE historial_cambios_academicos (
    id_cambio SERIAL PRIMARY KEY,
    tipo_cambio VARCHAR(25) NOT NULL,
    entidad_afectada VARCHAR(20),
    id_entidad_anterior VARCHAR(12),
    id_entidad_nueva VARCHAR(12),
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_responsable VARCHAR(50),
    motivo TEXT,
    CONSTRAINT chk_hist_tipo CHECK (tipo_cambio IN ('Cambio_Grupo', 'Cambio_Tutor', 'Cambio_Departamento', 'Cambio_Codigo'))
);

CREATE INDEX idx_hist_tipo ON historial_cambios_academicos(tipo_cambio);
CREATE INDEX idx_hist_fecha ON historial_cambios_academicos(fecha_cambio);

-- ============================================
-- VISTAS
-- ============================================
-- Corrección 2027-1: la versión anterior escribía a mano 11 de las 21 claves
-- foráneas, así que respondía mal a las preguntas sobre las que faltaban.
-- Ahora la vista lee las políticas reales del catálogo del gestor.
CREATE VIEW politicas_integridad AS
SELECT tc.table_name   AS tabla,
       kcu.column_name AS campo_fk,
       ccu.table_name  AS tabla_referenciada,
       rc.delete_rule  AS on_delete,
       rc.update_rule  AS on_update
FROM information_schema.referential_constraints rc
JOIN information_schema.table_constraints tc
  ON tc.constraint_name = rc.constraint_name
 AND tc.constraint_schema = rc.constraint_schema
JOIN information_schema.key_column_usage kcu
  ON kcu.constraint_name = rc.constraint_name
 AND kcu.constraint_schema = rc.constraint_schema
JOIN information_schema.constraint_column_usage ccu
  ON ccu.constraint_name = rc.constraint_name
 AND ccu.constraint_schema = rc.constraint_schema
WHERE tc.table_schema = 'public';

CREATE VIEW estadisticas_generales AS
SELECT 'Departamentos' as entidad, COUNT(*) as total FROM departamentos
UNION ALL SELECT 'Profesores', COUNT(*) FROM profesores
UNION ALL SELECT 'Asignaturas', COUNT(*) FROM asignaturas
UNION ALL SELECT 'Estudiantes', COUNT(*) FROM estudiantes
UNION ALL SELECT 'Grupos', COUNT(*) FROM grupos
UNION ALL SELECT 'Inscripciones', COUNT(*) FROM inscripciones;

-- ============================================
-- VERIFICACIÓN FINAL
-- ============================================
SELECT 
    schemaname as esquema,
    tablename as tabla
FROM pg_tables 
WHERE schemaname = 'public'
ORDER BY tablename;

-- ============================================
-- MENSAJE DE ÉXITO
-- ============================================
\echo '✅ Base de datos creada correctamente'
\echo '✅ Todas las tablas creadas'
\echo '📊 Ejecuta ahora: psql -U postgres -d universidad_avanzada -f DML_ANSISQL.sql'