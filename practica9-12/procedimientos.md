# Procedimientos almacenados de PoliMercado

## 1. registrar_compra

Parametros:

- p_cliente: identificador del comprador.
- p_producto: identificador del producto.
- p_cantidad: unidades solicitadas.

Tablas involucradas:

- cliente.
- producto.
- compra.
- detalle_compra.

El procedimiento valida la existencia del
cliente y del producto, la cantidad positiva
y la disponibilidad de inventario.

SELECT FOR UPDATE bloquea el producto
durante la operacion de compra.

El procedimiento registra la compra,
inserta el detalle y descuenta el inventario.

### Prueba exitosa

    CALL registrar_compra(2, 1, 2);

Total de compra: 90.00.

| Indicador | Antes | Despues |
|---|---:|---:|
| Compras | 14 | 15 |
| Detalles | 23 | 24 |
| Inventario | 15 | 13 |

### Prueba rechazada

    CALL registrar_compra(2, 1, 99999);

Mensaje:

Inventario insuficiente. Disponible: 13,
solicitado: 99999.

Se verifico que no existieran modificaciones
parciales en las tablas involucradas.

## 2. reabastecer_producto

Parametros:

- p_producto.
- p_cantidad.

Prueba exitosa:

    CALL reabastecer_producto(1, 10);

Inventario anterior: 13.
Inventario posterior: 23.

Prueba rechazada:

    CALL reabastecer_producto(1, -10);

Mensaje: La cantidad debe ser positiva.

ROLLBACK restauro los datos originales:

- 14 compras.
- 23 detalles.
- 15 unidades del producto 1.

## 3. Seguridad

Se utilizaron procedimientos SECURITY DEFINER.

El rol de aplicacion puede ejecutar
los procedimientos autorizados, pero no
modificar directamente las tablas.

### Matriz de permisos actualizada

| Objeto u operacion | rol_consulta | rol_aplicacion |
|---|---|---|
| SELECT vista_clientes_publicos | Si | No |
| SELECT vista_reporte_compras | Si | No |
| SELECT vista_productos_editables | No | Si |
| SELECT tabla cliente | No | No |
| INSERT directo en tablas | No | No |
| UPDATE directo en tablas | No | No |
| DELETE directo en tablas | No | No |
| CALL registrar_compra | No | Si |
| CALL reabastecer_producto | No | Si |

Los nombres de los roles fueron definidos
para este bloque y deben cotejarse con
los utilizados en la practica 4.

Las pruebas confirmaron el rechazo de
la escritura directa y la ejecucion
autorizada mediante registrar_compra.

## 4. Portabilidad a MySQL

Cambios necesarios:

- Sustituir PL/pgSQL por la sintaxis de MySQL.
- Utilizar SIGNAL SQLSTATE '45000'
  en lugar de RAISE EXCEPTION.
- Utilizar LAST_INSERT_ID() en lugar
  de INSERT RETURNING.
- Utilizar SQL SECURITY DEFINER.
- Adaptar el manejo de excepciones
  mediante DECLARE HANDLER.
- Conservar la atomicidad mediante
  transacciones y manejo de errores.

Estos cambios describen la adaptacion
necesaria; los procedimientos de PoliMercado
todavia no se han ejecutado en MySQL.

## 5. Evidencias

- migraciones/004_procedimientos.sql
- migraciones/005_permisos.sql
- pruebas/prueba-procedimientos.sql
- pruebas/prueba-permisos.sql
- evidencias/prueba-procedimientos.txt
- evidencias/prueba-permisos.txt
