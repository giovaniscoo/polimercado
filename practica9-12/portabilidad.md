# Portabilidad de PoliMercado

## 1. Gestores utilizados

- PostgreSQL 16.
- MySQL 8.4.
- Docker como entorno de ejecucion.

## 2. Adaptaciones del esquema

| PostgreSQL | MySQL |
|---|---|
| SERIAL y secuencias | AUTO_INCREMENT |
| NUMERIC | DECIMAL |
| BOOLEAN | BOOLEAN / TINYINT |
| JSONB | JSON |
| TIMESTAMPTZ | TIMESTAMP con sesion UTC |
| TIMESTAMP sin zona | DATETIME |
| PL/pgSQL | Sintaxis de procedimientos MySQL |
| Row Level Security | Vistas y permisos como alternativa |

Se conservaron las llaves primarias,
llaves foraneas, restricciones UNIQUE
y relaciones del modelo normalizado.

Las adaptaciones de procedimientos y RLS
se describen conceptualmente, pero no
se implementaron en el esquema MySQL.

## 3. Migracion de datos

Los registros se exportaron desde PostgreSQL
en formato CSV.

Se desarrollo un programa en Python para
generar instrucciones INSERT compatibles
con MySQL.

Se conservaron los identificadores,
valores NULL y caracteres especiales.

## 4. Verificacion de registros

| Tabla | PostgreSQL | MySQL |
|---|---:|---:|
| escuela | 26 | 26 |
| categoria | 6 | 6 |
| cliente | 20 | 20 |
| estudiante | 10 | 10 |
| docente_administrativo | 10 | 10 |
| producto | 18 | 18 |
| compra | 14 | 14 |
| detalle_compra | 23 | 23 |
| factura | 12 | 12 |
| auditoria_producto | 0 | 0 |
| Total | 139 | 139 |

## 5. Consultas ejecutadas

| Consulta | PostgreSQL | MySQL |
|---|---:|---:|
| Productos con precio menor a 100 | 11 | 11 |
| Clientes de ESCOM | 5 | 5 |
| Productos por categoria | 6 | 6 |
| Clientes sin compras | 8 | 8 |
| Vendedores de todas las categorias | 0 | 0 |

Las cinco consultas utilizaron el mismo
codigo SQL en ambos gestores.

Se exportaron los resultados en formato TSV
y se compararon mediante diff.

Resultado obtenido:

    EXITO: Los resultados de ambos motores son identicos

## 6. Problemas encontrados

### Formato de fechas

PostgreSQL exporto fechas con desplazamiento
UTC +00.

La version de Python utilizada requeria
el formato +00:00.

Se adapto el conversor para normalizar
las fechas antes de importarlas.

### Codificacion de caracteres

Inicialmente el cliente MySQL mostraba
signos de interrogacion en lugar de
caracteres acentuados.

Se soluciono utilizando:

    --default-character-set=utf8mb4

La comparacion posterior confirmo que
los resultados eran identicos.

## 7. Diferencias entre gestores

PostgreSQL permite disparadores por fila
y por sentencia.

MySQL permite disparadores por fila.

El experimento universitario demostro
que las eliminaciones referenciales en
cascada no activan los disparadores
correspondientes en MySQL.

Consultar disparadores.md.

## 8. Evidencias

- mysql/001_esquema.sql
- mysql/002_datos.sql
- mysql/003_consultas.sql
- mysql/convertir_datos.py
- evidencias/mysql-conteos.txt
- evidencias/portabilidad-postgresql.txt
- evidencias/portabilidad-mysql.txt
- evidencias/postgresql-comparacion.tsv
- evidencias/mysql-comparacion.tsv

## 9. Conclusion

Se comprobo la portabilidad del modelo
relacional y de cinco consultas SQL.

Ambos gestores conservaron los 139
registros y devolvieron los mismos
resultados en las consultas seleccionadas.

La portabilidad completa de los mecanismos
de seguridad y procedimientos requiere
adaptaciones adicionales.
