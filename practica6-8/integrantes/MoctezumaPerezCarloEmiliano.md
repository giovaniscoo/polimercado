# Trabajo Individual — Carlo Emiliano Moctezuma Pérez

* **Integrante:** Carlo Emiliano Moctezuma Pérez
* **Boleta:** 2024630820
* **Grupo:** 3CV2 — Ingeniería en Sistemas Computacionales (ESCOM, IPN)
* **Proyecto:** PoliMercado

---

## 1. Explicación de la descomposición aplicada en la Parte 1

En el esquema inicial de **PoliMercado**, la tabla `producto` almacenaba el nombre de la categoría directamente como una cadena de texto (`categoria VARCHAR(100) NOT NULL`). Aunque la tabla tenía una clave primaria simple (`id_producto`) y no presentaba dependencias transitivas hacia otros atributos de categoría, mantener ese texto repetido en cada publicación generaba tres anomalías operativas:

1. **Anomalía de inserción:** No era posible dar de alta una categoría oficial en el catálogo del sistema hasta que algún estudiante o docente publicara al menos un producto dentro de ella.
2. **Anomalía de actualización:** Si el equipo decidía renombrar una categoría (por ejemplo, cambiar `"Comida"` por `"Alimentos y Bebidas"`), era necesario modificar decenas o cientos de filas en `producto`, con el riesgo de dejar inconsistencias ortográficas (`"Comida"`, `"comida"`, `"COMIDA"`).
3. **Anomalía de borrado:** Al eliminar el último producto perteneciente a una categoría, desaparecía por completo todo rastro de que dicha categoría existía en la plataforma.

Para resolverlo sin perder información, aplicamos una **descomposición sin pérdida** separando la relación original en dos tablas:
* `categoria(id_categoria, nombre)` con `nombre UNIQUE`.
* `producto(..., id_categoria, ...)` referenciando mediante llave foránea a `categoria(id_categoria)`.

**¿Por qué la descomposición es sin pérdida y preserva dependencias?**  
El atributo común entre ambas tablas resultantes es `id_categoria`, el cual es **clave primaria (superclave) de `categoria`**. Por el teorema de reunión sin pérdida, al realizar `producto ⋈ categoria` sobre `id_categoria`, cada fila de `producto` encuentra exactamente una coincidencia en `categoria`, reconstruyendo la tabla original sin generar tuplas espurias y conservando íntegras todas las dependencias funcionales y los registros migrados de las Prácticas 4 y 5.

---

## 2. Consultas Individuales en Álgebra Relacional y SQL

### Consulta Propia 1: Productos globales con margen de ganancia mayor o igual a $20

* **Pregunta:** ¿Qué productos marcados como globales (`es_global = 1`) generan una ganancia unitaria mayor o igual a $\$20.00$, mostrando el nombre del producto, su precio de costo, precio de venta y el teléfono WhatsApp del vendedor?
* **Expresión en Álgebra Relacional:**
  $$\text{GlobalesRentables} \leftarrow \sigma_{\text{es\_global} = 1 \land (\text{precio\_venta} - \text{precio\_costo}) \ge 20}(\text{producto})$$
  $$\pi_{\text{producto.nombre}, \text{precio\_costo}, \text{precio\_venta}, \text{telefono\_whatsapp}}\Big(\text{GlobalesRentables} \bowtie_{\text{id\_vendedor} = \text{id\_cliente}} \text{cliente}\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi producto.nombre, precio_costo, precio_venta, telefono_whatsapp (
    (sigma es_global = 1 and (precio_venta - precio_costo) >= 20 (producto))
    join id_vendedor = id_cliente cliente
  )
  ```
* **Consulta SQL Equivalente:**
  ```sql
  SELECT p.nombre AS producto,
         p.precio_costo,
         p.precio_venta,
         c.telefono_whatsapp
  FROM producto AS p
  INNER JOIN cliente AS c
    ON p.id_vendedor = c.id_cliente
  WHERE p.es_global = TRUE
    AND (p.precio_venta - p.precio_costo) >= 20.00;
  ```
* **Evidencia en RelaX:**
  ![Consulta Propia 1 RelaX](../evidencias/carlo-01-relax.png)

---

### Consulta Propia 2 (Reunión Externa): Compras pagadas y su información fiscal (conservando compras sin factura)

* **Pregunta:** ¿Qué compras tienen estado `'Pagado'`, mostrando su identificador, fecha/hora, monto total y, en caso de haber sido facturadas, su folio fiscal y RFC?
* **Expresión en Álgebra Relacional:**
  $$\text{Pagadas} \leftarrow \sigma_{\text{estado\_pago} = \text{'Pagado'}}(\text{compra})$$
  $$\pi_{\text{Pagadas.id\_compra}, \text{fecha\_hora}, \text{monto\_total}, \text{folio\_fiscal}, \text{rfc}}\Big(\text{Pagadas} \⟕_{\text{Pagadas.id\_compra} = \text{factura.id\_compra}} \text{factura}\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi Pagadas.id_compra, fecha_hora, monto_total, folio_fiscal, rfc (
    (rho Pagadas (sigma estado_pago = 'Pagado' (compra)))
    left join Pagadas.id_compra = factura.id_compra factura
  )
  ```
* **Consulta SQL Equivalente:**
  ```sql
  SELECT co.id_compra,
         co.fecha_hora,
         co.monto_total,
         f.folio_fiscal,
         f.rfc
  FROM compra AS co
  LEFT OUTER JOIN factura AS f
    ON co.id_compra = f.id_compra
  WHERE co.estado_pago = 'Pagado';
  ```
* **Evidencia en RelaX:**
  ![Consulta Propia 2 RelaX](../evidencias/carlo-02-relax.png)

---

### Consulta Propia 3 (División): Compradores que han adquirido productos de todas las categorías

* **Pregunta:** ¿Qué clientes (compradores) han comprado al menos un producto perteneciente a **todas** las categorías registradas en PoliMercado?
* **Expresión en Álgebra Relacional:**
  $$\text{ComprasClienteCat} \leftarrow \pi_{\text{compra.id\_cliente}, \text{producto.id\_categoria}}\Big(\text{compra} \bowtie \text{detalle\_compra} \bowtie \text{producto}\Big)$$
  $$\text{Categorias} \leftarrow \pi_{\text{id\_categoria}}(\text{categoria})$$
  $$\text{CompradoresUniversales} \leftarrow \text{ComprasClienteCat} \div \text{Categorias}$$
  $$\pi_{\text{cliente.id\_cliente}, \text{nombre}}\Big(\text{cliente} \bowtie \text{CompradoresUniversales}\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi cliente.id_cliente, nombre (
    cliente join (
      (pi compra.id_cliente, producto.id_categoria (compra join detalle_compra join producto))
      /
      (pi id_categoria (categoria))
    )
  )
  ```
* **Consulta SQL Equivalente:**
  ```sql
  SELECT c.id_cliente,
         c.nombre
  FROM cliente AS c
  WHERE EXISTS (SELECT 1 FROM categoria)
    AND NOT EXISTS (
      SELECT cat.id_categoria
      FROM categoria AS cat
      WHERE NOT EXISTS (
        SELECT 1
        FROM compra AS co
        INNER JOIN detalle_compra AS dc ON co.id_compra = dc.id_compra
        INNER JOIN producto AS p ON dc.id_producto = p.id_producto
        WHERE co.id_cliente = c.id_cliente
          AND p.id_categoria = cat.id_categoria
      )
    );
  ```
* **Evidencia en RelaX:**
  ![Consulta Propia 3 RelaX](../evidencias/carlo-03-relax.png)
