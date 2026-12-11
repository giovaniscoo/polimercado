# Disparadores de bases de datos

## 1. Base de datos universitaria

Se utilizaron PostgreSQL 16 y MySQL 8.4.

Se recalculo el atributo grupos.inscritos
a partir de las inscripciones existentes.

Estado inicial:

- 15 estudiantes.
- 24 grupos.
- 31 inscripciones.
- 0 inconsistencias.

Se implementaron tres disparadores:

- AFTER INSERT: incrementa inscritos.
- AFTER DELETE: decrementa inscritos.
- AFTER UPDATE: actualiza los contadores
  cuando un estudiante cambia de grupo.

## 2. Resultados experimentales

| Operacion | PostgreSQL | MySQL |
|---|---|---|
| Insertar inscripcion | Correcto | Correcto |
| Eliminar inscripcion | Correcto | Correcto |
| Cambiar de grupo | Correcto | Correcto |
| Eliminar estudiante en cascada | 0 inconsistencias | 2 inconsistencias |

Se utilizo el estudiante 2021-003
para realizar las pruebas.

### Eliminacion en cascada

| Indicador | PostgreSQL | MySQL |
|---|---:|---:|
| Estudiantes restantes | 14 | 14 |
| Inscripciones reales | 29 | 29 |
| Suma de inscritos | 29 | 31 |
| Inconsistencias | 0 | 2 |

Grupos afectados en MySQL:

| Grupo | Registrados | Reales |
|---|---:|---:|
| 1 | 3 | 2 |
| 22 | 1 | 0 |

PostgreSQL ejecuta los disparadores asociados
a las eliminaciones producidas por una llave
foranea con ON DELETE CASCADE.

MySQL no activa los disparadores mediante
acciones referenciales en cascada.

Por lo tanto, el contador derivado queda
desactualizado en MySQL.

Una alternativa consiste en eliminar
explicitamente las inscripciones antes
de eliminar al estudiante, dentro de una
misma transaccion.

ROLLBACK restauro los 15 estudiantes,
31 inscripciones y cero inconsistencias.

El experimento de MySQL se ejecuto dos veces
con los mismos resultados.

## 3. Disparadores de PoliMercado

### tr_validar_producto

Tipo: BEFORE INSERT OR UPDATE.

Valida precios e inventarios no negativos.

Tambien impide reducir el precio mas del
50 por ciento en una sola actualizacion.

CHECK puede validar valores negativos,
pero no comparar OLD con NEW.

La limitacion del 50 por ciento es una
regla de negocio propuesta para el proyecto.

### tr_auditar_producto

Tipo: AFTER UPDATE.

Registra el identificador del producto,
usuario de sesion, fecha, operacion,
valores anteriores y valores nuevos.

Solo se activa cuando existen cambios reales.

CHECK, UNIQUE y FOREIGN KEY no permiten
registrar un historial de modificaciones.

Prueba realizada:

- Precio anterior: 45.00.
- Precio nuevo: 50.00.
- Registros de auditoria generados: 1.
- Actualizacion sin cambios: 0 registros nuevos.

### tr_actualizar_total

Tipo: AFTER INSERT OR UPDATE OR DELETE.

Mantiene actualizado el monto de una compra
a partir de sus detalles.

Una restriccion CHECK convencional no puede
mantener automaticamente un agregado de
registros pertenecientes a otra tabla.

Resultados:

| Operacion | Monto |
|---|---:|
| Original | 115.00 |
| UPDATE | 160.00 |
| INSERT | 205.00 |
| DELETE | 160.00 |
| ROLLBACK | 115.00 |

La prueba fue realizada en una sola sesion.
Se requiere evaluar concurrencia antes de
utilizar esta implementacion en produccion.

## 4. Disparadores por fila y por sentencia

FOR EACH ROW ejecuta el disparador una vez
por cada fila afectada.

FOR EACH STATEMENT ejecuta el disparador
una vez por sentencia.

PostgreSQL admite ambas modalidades.
MySQL admite disparadores por fila.

## 5. Impacto sobre 100000 registros

| Escenario | Tiempo |
|---|---:|
| Con disparadores | 4172.368 ms |
| Sin disparadores de usuario | 2694.317 ms |

Sobrecosto observado: 54.86 por ciento.

Los resultados corresponden a una medicion
experimental, no a un promedio estadistico.

Consultar rendimiento.md para mas detalles.

## 6. Evidencias

- evidencias/prueba-disparadores.txt
- evidencias/universidad-disparadores.txt
- evidencias/prueba-universidad.txt
- evidencias/mysql-disparadores.txt
- evidencias/prueba-universidad-mysql.txt
- evidencias/rendimiento.txt
