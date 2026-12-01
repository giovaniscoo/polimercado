# Álgebra Relacional y Validación SQL — PoliMercado

## Ejercicio 2.2: Consultas del Equipo en Álgebra Relacional

> **Nota:** Las consultas `01` a `07` corresponden al bloque de selección, proyección, teoría de conjuntos y producto cartesiano (Integrante 2). Las consultas `08` a `13` corresponden al bloque de reuniones, agregación/agrupación y división (Integrante 3).

---

### Bloque A: Selección, Proyección, Conjuntos y Producto Cartesiano (Consultas 01–07)

*(Pendiente de integrar por Integrante 2: Consultas 01 a 07 con sus expresiones, capturas de RelaX y comprobación SQL).*

---

### Bloque B: Reuniones, Agregación y División (Consultas 08–13)

#### Consulta 08 — Reunión Natural ($\bowtie$)
* **Pregunta:** ¿Cuál es el catálogo de productos con existencias disponibles, mostrando su nombre, precio de venta, stock, nombre de categoría y nombre de escuela?
* **Expresión en Álgebra Relacional:**
  $$\text{Disp} \leftarrow \sigma_{\text{stock\_disponible} > 0}(\text{producto})$$
  $$\text{Cat} \leftarrow \rho_{\text{cat}(\text{id\_categoria}, \text{nombre\_categoria})}(\text{categoria})$$
  $$\text{Esc} \leftarrow \rho_{\text{esc}(\text{id\_escuela}, \text{nombre\_escuela})}(\text{escuela})$$
  $$\pi_{\text{nombre}, \text{precio\_venta}, \text{stock\_disponible}, \text{nombre\_categoria}, \text{nombre\_escuela}}(\text{Disp} \bowtie \text{Cat} \bowtie \text{Esc})$$
* **Sintaxis en RelaX:**
  ```text
  pi producto.nombre, precio_venta, stock_disponible, nombre_categoria, nombre_escuela (
    (sigma stock_disponible > 0 (producto))
    join (rho cat(id_categoria, nombre_categoria) (categoria))
    join (rho esc(id_escuela, nombre_escuela) (escuela))
  )
  ```
* **Captura en RelaX:**
  ![Consulta 08 RelaX](./evidencias/08-relax.png)
* **SQL Equivalente (`consultas/08-reunion-natural.sql`):**
  ```sql
  SELECT p.nombre AS producto,
         p.precio_venta,
         p.stock_disponible,
         cat.nombre AS categoria,
         esc.nombre AS escuela
  FROM producto AS p
  INNER JOIN categoria AS cat USING (id_categoria)
  INNER JOIN escuela AS esc USING (id_escuela)
  WHERE p.stock_disponible > 0
  ORDER BY p.id_producto;
  ```
* **Comprobación:** Devuelve exactamente las mismas filas de productos con `stock_disponible > 0` tanto en PostgreSQL como en RelaX.

---

#### Consulta 09 — Reunión Theta ($\bowtie_\theta$)
* **Pregunta:** ¿Qué pares de productos pertenecen a la misma categoría donde el primero tiene un precio de venta estrictamente menor que el segundo?
* **Expresión en Álgebra Relacional:**
  $$P_1 \leftarrow \rho_{p_1}(\text{producto}), \quad P_2 \leftarrow \rho_{p_2}(\text{producto})$$
  $$\pi_{p_1.\text{nombre}, p_1.\text{precio\_venta}, p_2.\text{nombre}, p_2.\text{precio\_venta}}\Big(P_1 \bowtie_{p_1.\text{id\_categoria} = p_2.\text{id\_categoria} \land p_1.\text{precio\_venta} < p_2.\text{precio\_venta}} P_2\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi p1.nombre, p1.precio_venta, p2.nombre, p2.precio_venta (
    (rho p1 (producto))
    join p1.id_categoria = p2.id_categoria and p1.precio_venta < p2.precio_venta
    (rho p2 (producto))
  )
  ```
* **Captura en RelaX:**
  ![Consulta 09 RelaX](./evidencias/09-relax.png)
* **SQL Equivalente (`consultas/09-reunion-theta.sql`):**
  ```sql
  SELECT p1.nombre AS producto_economico,
         p1.precio_venta AS precio_menor,
         p2.nombre AS producto_caro,
         p2.precio_venta AS precio_mayor
  FROM producto AS p1
  INNER JOIN producto AS p2
    ON p1.id_categoria = p2.id_categoria
   AND p1.precio_venta < p2.precio_venta
  ORDER BY p1.id_categoria, p1.precio_venta;
  ```
* **Comprobación:** Empareja únicamente productos de igual categoría con desigualdad estricta de precio, evitando comparar un producto consigo mismo o duplicar pares invertidos.

---

#### Consulta 10 — Reunión Externa Izquierda ($\⟕$)
* **Pregunta:** ¿Cuáles son todos los clientes registrados en la plataforma y sus compras realizadas, conservando también a los clientes que aún no han efectuado ninguna compra?
* **Filas que se conservan y filas que se pierden:** La reunión externa izquierda (`cliente` $\⟕$ `compra`) **conserva el 100 % de las tuplas de `cliente`** (rellenando con `NULL` los atributos `id_compra` y `monto_total` cuando el cliente no tiene compras registradas) y **conserva** todas las tuplas de `compra` que coinciden con un cliente válido. A diferencia de una reunión interna ($\bowtie$), **no se pierde ningún cliente sin historial de compra**.
* **Expresión en Álgebra Relacional:**
  $$\pi_{\text{cliente.id\_cliente}, \text{nombre}, \text{id\_compra}, \text{monto\_total}}\Big(\text{cliente} \⟕_{\text{cliente.id\_cliente} = \text{compra.id\_cliente}} \text{compra}\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi cliente.id_cliente, nombre, id_compra, monto_total (
    cliente left join cliente.id_cliente = compra.id_cliente compra
  )
  ```
* **Captura en RelaX:**
  ![Consulta 10 RelaX](./evidencias/10-relax.png)
* **SQL Equivalente (`consultas/10-reunion-externa.sql`):**
  ```sql
  SELECT c.id_cliente,
         c.nombre AS cliente,
         co.id_compra,
         co.monto_total
  FROM cliente AS c
  LEFT OUTER JOIN compra AS co
    ON c.id_cliente = co.id_cliente
  ORDER BY c.id_cliente;
  ```
* **Comprobación:** Tanto PostgreSQL como RelaX muestran los clientes con compra asociada junto con los clientes sin compras (`id_compra = null`).

---

#### Consulta 11 — Agregación y Agrupación ($\gamma$) #1
* **Pregunta:** ¿Cuál es el total de productos publicados, el precio de venta promedio y el precio máximo registrado por cada escuela?
* **Expresión en Álgebra Relacional:**
  $$\text{ProdEsc} \leftarrow \text{producto} \bowtie \rho_{\text{esc}(\text{id\_escuela}, \text{nombre\_escuela})}(\text{escuela})$$
  $${}_{\text{nombre\_escuela}}\gamma_{\text{COUNT}(\text{id\_producto}) \rightarrow \text{total\_productos},\; \text{AVG}(\text{precio\_venta}) \rightarrow \text{precio\_promedio},\; \text{MAX}(\text{precio\_venta}) \rightarrow \text{precio\_maximo}}(\text{ProdEsc})$$
* **Sintaxis en RelaX:**
  ```text
  gamma nombre_escuela; count(id_producto)->total_productos, avg(precio_venta)->precio_promedio, max(precio_venta)->precio_maximo (
    producto join (rho esc(id_escuela, nombre_escuela) (escuela))
  )
  ```
* **Captura en RelaX:**
  ![Consulta 11 RelaX](./evidencias/11-relax.png)
* **SQL Equivalente (`consultas/11-agrupacion-escuela.sql`):**
  ```sql
  SELECT esc.nombre AS escuela,
         COUNT(p.id_producto) AS total_productos,
         ROUND(AVG(p.precio_venta), 2) AS precio_promedio,
         MAX(p.precio_venta) AS precio_maximo
  FROM producto AS p
  INNER JOIN escuela AS esc USING (id_escuela)
  GROUP BY esc.nombre
  ORDER BY total_productos DESC;
  ```
* **Comprobación:** Agrupa correctamente los productos por plantel educativo y entrega exactamente los mismos conteos y métricas en ambos motores.

---

#### Consulta 12 — Agregación y Agrupación ($\gamma$) #2
* **Pregunta:** ¿Cuántos productos distintos y cuántas unidades totales en inventario existen por cada categoría?
* **Expresión en Álgebra Relacional:**
  $$\text{ProdCat} \leftarrow \text{producto} \bowtie \rho_{\text{cat}(\text{id\_categoria}, \text{nombre\_categoria})}(\text{categoria})$$
  $${}_{\text{nombre\_categoria}}\gamma_{\text{COUNT}(\text{id\_producto}) \rightarrow \text{productos\_distintos},\; \text{SUM}(\text{stock\_disponible}) \rightarrow \text{unidades\_totales}}(\text{ProdCat})$$
* **Sintaxis en RelaX:**
  ```text
  gamma nombre_categoria; count(id_producto)->productos_distintos, sum(stock_disponible)->unidades_totales (
    producto join (rho cat(id_categoria, nombre_categoria) (categoria))
  )
  ```
* **Captura en RelaX:**
  ![Consulta 12 RelaX](./evidencias/12-relax.png)
* **SQL Equivalente (`consultas/12-agrupacion-categoria.sql`):**
  ```sql
  SELECT cat.nombre AS categoria,
         COUNT(p.id_producto) AS productos_distintos,
         SUM(p.stock_disponible) AS unidades_totales
  FROM producto AS p
  INNER JOIN categoria AS cat USING (id_categoria)
  GROUP BY cat.nombre
  ORDER BY unidades_totales DESC;
  ```
* **Comprobación:** Coincide fila por fila en el conteo de artículos y la suma de existencias por categoría entre PostgreSQL y RelaX.

---

#### Consulta 13 — División ($\div$)
* **Pregunta:** ¿Qué vendedores tienen productos publicados en **todas** las categorías registradas en el catálogo?
* **Expresión en Álgebra Relacional:**
  $$\text{VendedorCat} \leftarrow \pi_{\text{id\_vendedor}, \text{id\_categoria}}(\text{producto})$$
  $$\text{TodasCat} \leftarrow \pi_{\text{id\_categoria}}(\text{categoria})$$
  $$\text{IdsCompletos} \leftarrow \text{VendedorCat} \div \text{TodasCat}$$
  $$\pi_{\text{id\_cliente}, \text{nombre}}\Big(\text{cliente} \bowtie_{\text{id\_cliente} = \text{id\_vendedor}} \text{IdsCompletos}\Big)$$
* **Sintaxis en RelaX:**
  ```text
  pi id_cliente, nombre (
    cliente join id_cliente = id_vendedor (
      (pi id_vendedor, id_categoria (producto)) / (pi id_categoria (categoria))
    )
  )
  ```
* **Captura en RelaX:**
  ![Consulta 13 RelaX](./evidencias/13-relax.png)
* **SQL Equivalente (`consultas/13-division-categorias.sql`):**
  ```sql
  SELECT c.id_cliente AS id_vendedor,
         c.nombre AS vendedor
  FROM cliente AS c
  WHERE EXISTS (SELECT 1 FROM categoria)
    AND NOT EXISTS (
      SELECT cat.id_categoria
      FROM categoria AS cat
      WHERE NOT EXISTS (
        SELECT 1
        FROM producto AS p
        WHERE p.id_vendedor = c.id_cliente
          AND p.id_categoria = cat.id_categoria
      )
    )
  ORDER BY c.id_cliente;
  ```
* **Comprobación:** La doble negación (`NOT EXISTS ... NOT EXISTS`) en SQL devuelve los mismos vendedores universales que el operador de división (`/`) en RelaX.

---

## Ejercicio 2.3: Álgebra Relacional del Proyecto Asignado (`Seismic_Data_Geosciences`)

*(Pendiente de integrar por Integrante 2: 3 consultas del sistema asignado con su árbol de operadores y análisis del operador que realiza el trabajo pesado).*
