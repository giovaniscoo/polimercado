# Analisis de rendimiento de PoliMercado

## 1. Entorno experimental

- Motor: PostgreSQL 16.
- Entorno: Docker.
- Tabla analizada: producto.
- Registros originales: 18.
- Registros sinteticos: 100000.
- Total analizado: 100018.
- Herramienta: EXPLAIN (ANALYZE, BUFFERS).

Se ejecuto ANALYZE para actualizar las estadisticas
utilizadas por el optimizador.

## 2. Consulta seleccionada

    SELECT *
    FROM producto
    WHERE nombre = 'Producto rendimiento 99999';

Indice utilizado:

    CREATE INDEX idx_producto_nombre
    ON producto(nombre);

## 3. Resultados

| Caracteristica | Sin indice | Con indice |
|---|---:|---:|
| Tiempo de ejecucion | 5.604 ms | 0.052 ms |
| Operador | Seq Scan | Index Scan |
| Filas devueltas | 1 | 1 |
| Tiempo de planificacion | 0.112 ms | 0.177 ms |

Factor de aceleracion:

5.604 / 0.052 = 107.77 veces.

Reduccion porcentual:

((5.604 - 0.052) / 5.604) * 100 = 99.07%.

El indice ocupa 4997120 bytes, equivalentes
aproximadamente a 4.77 MiB.

## 4. Consulta que no utiliza el indice

    SELECT AVG(precio_venta)
    FROM producto;

Tiempo de ejecucion: 11.947 ms.

El optimizador selecciono Aggregate y Seq Scan.
La consulta necesita recorrer los precios de todos
los productos. El indice sobre nombre no beneficia
esta operacion.

## 5. Insercion masiva

Se insertaron 10000 productos adicionales en cada prueba.

| Escenario | Tiempo |
|---|---:|
| Sin indice | 259.609 ms |
| Con indice | 248.986 ms |

La insercion con indice fue 4.09% mas rapida
en esta medicion particular.

Sin embargo, el mantenimiento de indices requiere
operaciones adicionales.

- Sin indice: 40299 shared hits.
- Con indice: 70462 shared hits y 6 reads.

Una sola medicion no demuestra que insertar con
indice sea generalmente mas rapido. La cache,
el orden de ejecucion y el estado de las paginas
pueden afectar los resultados.

## 6. Impacto de los disparadores

Se actualizaron 100000 productos.

| Escenario | Tiempo |
|---|---:|
| Con disparadores | 4172.368 ms |
| Sin disparadores de usuario | 2694.317 ms |

Sobrecosto observado:

((4172.368 - 2694.317) / 2694.317) * 100
= 54.86%.

Tiempo adicional observado: 1478.051 ms.

El disparador de auditoria realizo 100000 llamadas
y acumulo 1154.794 ms.

El disparador de validacion realizo 100000 llamadas
y acumulo 72.789 ms.

Los disparadores FOR EACH ROW se ejecutan una vez
por cada fila afectada.

Los disparadores FOR EACH STATEMENT se ejecutan
una vez por sentencia, independientemente de la
cantidad de filas afectadas.

En PostgreSQL, las tablas de transicion permiten
procesar conjuntos de filas en ciertos disparadores
AFTER FOR EACH STATEMENT.

Las restricciones de integridad referencial
permanecieron activas en ambas pruebas.

## 7. Conclusion

Los indices mejoran significativamente las consultas
selectivas, pero consumen almacenamiento y requieren
mantenimiento durante las escrituras.

Los disparadores permiten automatizar reglas de
negocio, auditorias y datos derivados, aunque
incrementan el trabajo durante las modificaciones.

Los resultados corresponden a una ejecucion
experimental y no constituyen un promedio de
multiples mediciones controladas.

ROLLBACK restauro los 18 productos originales
y dejo cero registros de auditoria.

## 8. Evidencia

- Script: pruebas/rendimiento.sql.
- Resultados: evidencias/rendimiento.txt.
