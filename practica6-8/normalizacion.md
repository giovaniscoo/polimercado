# Dependencias Funcionales y Normalización — `PoliMercado`

**Responsable (Integrante 1):** Antonio Giovanni García Carrasco  
**Responsable:** Antonio Giovanni García Carrasco  
**Esquema base analizado:** `polimercado.sql` (8 relaciones reales)

---

## Ejercicio 1.1. Pautas de diseño sobre las 8 tablas reales

A continuación se define la semántica formal (*«cada fila es...»*) de cada relación definida en `polimercado.sql` y se evalúa su cumplimiento frente a las cuatro pautas informales de diseño relacional:

1. **Pauta 1 (Semántica clara):** Los atributos de una relación deben pertenecer a una sola entidad o interrelación bien definida, sin mezclar conceptos independientes.
2. **Pauta 2 (Sin anomalías de modificación):** El diseño debe evitar redundancia de datos que origine anomalías de inserción, borrado o actualización.
3. **Pauta 3 (Pocos valores nulos):** Se debe evitar colocar atributos frecuentemente nulos en una relación base.
4. **Pauta 4 (Sin tuplas espurias):** Las descomposiciones deben garantizar reuniones sin pérdida (*lossless join*) mediante llaves primarias y foráneas.

### Diagnóstico por tabla

| Tabla (`polimercado.sql`) | Semántica (*«Cada fila es...»*) | Pauta 1 (Semántica) | Pauta 2 (Sin anomalías) | Pauta 3 (Pocos nulos) | Pauta 4 (Sin tuplas espurias) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| **`escuela`** | *Cada fila es* una unidad académica oficial del Instituto Politécnico Nacional registrada en la plataforma. | Cumple | Cumple | Cumple | Cumple |
| **`cliente`** | *Cada fila es* una persona registrada en PoliMercado (comprador o vendedor) con un número de WhatsApp único. | Cumple | Cumple | Parcial (`id_escuela` nullable) | Cumple |
| **`estudiante`** | *Cada fila es* un cliente con rol de alumno inscrito en una carrera y plantel del IPN, identificado por su boleta. | Cumple | Falla parcial (falta `UNIQUE` en `boleta`) | Cumple | Cumple |
| **`docente_administrativo`** | *Cada fila es* un cliente que labora como personal docente o administrativo en un departamento del IPN. | Cumple | Falla parcial (falta `UNIQUE` en `num_empleado`) | Cumple | Cumple |
| **`producto`** | *Cada fila es* una publicación de artículo o servicio ofrecido por un vendedor en un plantel, junto con el texto de su categoría. | **Falla** | **Falla** | Parcial (`imagen_url` nullable) | Cumple |
| **`compra`** | *Cada fila es* una transacción de pedido realizada por un cliente en una fecha y hora determinadas, con su monto y estado de pago. | Cumple | Parcial (`monto_total` derivado) | Cumple | Cumple |
| **`detalle_compra`** | *Cada fila es* un renglón de partida dentro de una compra específica que registra el producto adquirido, la cantidad y su precio unitario histórico. | Cumple | Cumple | Cumple | Cumple |
| **`factura`** | *Cada fila es* un comprobante fiscal digital (CFDI) emitido para una única compra pagada. | Cumple | Cumple | Cumple | Cumple |

### Análisis detallado de fallas detectadas

1. **`producto` falla Pauta 1 (Semántica clara) y Pauta 2 (Sin anomalías):**
   * Al almacenar `categoria VARCHAR(100)` como cadena de texto libre dentro de cada tupla de `producto`, la tabla mezcla los atributos propios de la publicación con el catálogo maestro de categorías del marketplace.
   * **Anomalía de inserción:** No es posible dar de alta una categoría oficial en el sistema si aún no existe ningún producto publicado dentro de ella.
   * **Anomalía de actualización:** Renombrar una categoría (por ejemplo, cambiar `'Comida y Bebidas'` a `'Alimentos y Bebidas'`) obliga a actualizar $N$ filas en `producto`, con riesgo de inconsistencias tipográficas (`'comida'`, `'Comida'`, `'Comidas'`).
   * **Anomalía de borrado:** Si se elimina el último producto asociado a una categoría, desaparece por completo la existencia de dicha categoría en la base de datos.
2. **`estudiante` y `docente_administrativo` fallan Pauta 2 (Integridad de claves candidatas):**
   * Por normativa institucional del IPN, `boleta` y `num_empleado` son identificadores únicos de cada alumno y trabajador, respectivamente. Al omitir la restricción `UNIQUE` en `polimercado.sql`, el gestor permitiría registrar una misma boleta o número de empleado bajo dos `id_cliente` distintos.
3. **Observaciones menores en Pauta 3 (`cliente.id_escuela`, `producto.imagen_url`) y Pauta 2 (`compra.monto_total`):**
   * `cliente.id_escuela` admite `NULL` debido a `ON DELETE SET NULL` para no perder historial de clientes si se da de baja un plantel; `producto.imagen_url` admite `NULL` cuando el vendedor publica sin fotografía.
   * `compra.monto_total` es un atributo derivado de $\sum (\text{cantidad} \times \text{precio\_unitario})$ en `detalle_compra`; se conserva intencionalmente por rendimiento de lectura y auditoría histórica, vigilando su actualización transaccional.

---

## Ejercicio 1.2. Dependencias Funcionales ($F$), Cierres y Conjunto Mínimo ($F_{\min}$)

### 1. Conjunto $F$ derivado de las reglas de negocio

Las siguientes dependencias funcionales se establecen exclusivamente a partir de las reglas de operación de **PoliMercado** y la normativa del IPN:

* **En `escuela(id_escuela, nombre)`:**
  * $DF_1: \text{id\_escuela} \rightarrow \text{nombre}$ *(Regla: Cada plantel tiene un identificador interno único).*
  * $DF_2: \text{nombre} \rightarrow \text{id\_escuela}$ *(Regla: Dos planteles del IPN no pueden compartir el mismo nombre oficial).*
* **En `cliente(id_cliente, nombre, telefono_whatsapp, id_escuela)`:**
  * $DF_3: \text{id\_cliente} \rightarrow \text{nombre}, \text{telefono\_whatsapp}, \text{id\_escuela}$ *(Regla: Cada usuario registrado recibe un ID único que determina su perfil de contacto y plantel).*
  * $DF_4: \text{telefono\_whatsapp} \rightarrow \text{id\_cliente}, \text{nombre}, \text{id\_escuela}$ *(Regla: El número de WhatsApp es el medio único de contacto por cuenta; no se permiten dos cuentas con el mismo teléfono).*
* **En `estudiante(id_cliente, boleta, carrera)`:**
  * $DF_5: \text{id\_cliente} \rightarrow \text{boleta}, \text{carrera}$ *(Regla: Cada perfil de cliente estudiante corresponde a una única inscripción académica).*
  * $DF_6: \text{boleta} \rightarrow \text{id\_cliente}, \text{carrera}$ *(Regla: En el IPN cada número de boleta es único e intransferible para un alumno).*
* **En `docente_administrativo(id_cliente, num_empleado, departamento)`:**
  * $DF_7: \text{id\_cliente} \rightarrow \text{num\_empleado}, \text{departamento}$ *(Regla: Cada cuenta de personal institucional corresponde a un único registro laboral).*
  * $DF_8: \text{num\_empleado} \rightarrow \text{id\_cliente}, \text{departamento}$ *(Regla: El número de empleado asignado por el IPN identifica unívocamente a un trabajador).*
* **En `producto(id_producto, id_vendedor, id_escuela, nombre, categoria, precio_costo, precio_venta, stock_disponible, es_global, imagen_url, creado_en)`** *(incorporando el identificador de catálogo `id_categoria` de negocio)*:
  * $DF_9: \text{id\_producto} \rightarrow \text{id\_vendedor}, \text{id\_escuela}, \text{nombre}, \text{id\_categoria}, \text{categoria}, \text{precio\_costo}, \text{precio\_venta}, \text{stock\_disponible}, \text{es\_global}, \text{imagen\_url}, \text{creado\_en}$ *(Regla: Cada publicación tiene un folio único que determina sus condiciones de oferta y vendedor).*
  * $DF_{10}: \text{id\_categoria} \rightarrow \text{categoria}$ *(Regla: Cada categoría del catálogo posee un identificador único que determina su nombre oficial).*
  * $DF_{11}: \text{categoria} \rightarrow \text{id\_categoria}$ *(Regla: No existen dos categorías distintas con el mismo nombre).*
* **En `compra(id_compra, fecha_hora, monto_total, estado_pago, metodo_pago, id_cliente)`:**
  * $DF_{12}: \text{id\_compra} \rightarrow \text{fecha\_hora}, \text{monto\_total}, \text{estado\_pago}, \text{metodo\_pago}, \text{id\_cliente}$ *(Regla: Cada orden de compra tiene un folio único que determina al comprador, la marca temporal y sus condiciones de pago).*
* **En `detalle_compra(id_compra, num_renglon, id_producto, cantidad, precio_unitario)`:**
  * $DF_{13}: \text{id\_compra}, \text{num\_renglon} \rightarrow \text{id\_producto}, \text{cantidad}, \text{precio\_unitario}$ *(Regla: Dentro de una compra, cada número de partida identifica un único artículo y su precio pactado al momento de la operación).*
  * $DF_{14}: \text{id\_compra}, \text{id\_producto} \rightarrow \text{num\_renglon}, \text{cantidad}, \text{precio\_unitario}$ *(Regla: Un mismo producto no se duplica en dos partidas distintas de la misma compra; si se piden varias unidades, se acumulan en `cantidad`).*
* **En `factura(folio_fiscal, rfc, id_compra)`:**
  * $DF_{15}: \text{folio\_fiscal} \rightarrow \text{rfc}, \text{id\_compra}$ *(Regla: El UUID fiscal del SAT identifica unívocamente al comprobante, su receptor y la compra amparada).*
  * $DF_{16}: \text{id\_compra} \rightarrow \text{folio\_fiscal}, \text{rfc}$ *(Regla: Una compra puede facturarse a lo sumo una vez).*

---

### 2. Cálculo paso a paso de cierres $X^+$ para claves candidatas

1. **`escuela`**:
   * $(\text{id\_escuela})^+ = \{\text{id\_escuela}\} \xrightarrow{DF_1} \{\text{id\_escuela}, \text{nombre}\} = R_{\text{escuela}}$ $\implies$ **Clave candidata 1:** $\{\text{id\_escuela}\}$.
   * $(\text{nombre})^+ = \{\text{nombre}\} \xrightarrow{DF_2} \{\text{nombre}, \text{id\_escuela}\} = R_{\text{escuela}}$ $\implies$ **Clave candidata 2:** $\{\text{nombre}\}$.
2. **`cliente`**:
   * $(\text{id\_cliente})^+ = \{\text{id\_cliente}\} \xrightarrow{DF_3} \{\text{id\_cliente}, \text{nombre}, \text{telefono\_whatsapp}, \text{id\_escuela}\} = R_{\text{cliente}}$ $\implies$ **Clave candidata 1:** $\{\text{id\_cliente}\}$.
   * $(\text{telefono\_whatsapp})^+ = \{\text{telefono\_whatsapp}\} \xrightarrow{DF_4} \{\text{telefono\_whatsapp}, \text{id\_cliente}, \text{nombre}, \text{id\_escuela}\} = R_{\text{cliente}}$ $\implies$ **Clave candidata 2:** $\{\text{telefono\_whatsapp}\}$.
3. **`estudiante`**:
   * $(\text{id\_cliente})^+ = \{\text{id\_cliente}\} \xrightarrow{DF_5} \{\text{id\_cliente}, \text{boleta}, \text{carrera}\} = R_{\text{estudiante}}$ $\implies$ **Clave candidata 1:** $\{\text{id\_cliente}\}$.
   * $(\text{boleta})^+ = \{\text{boleta}\} \xrightarrow{DF_6} \{\text{boleta}, \text{id\_cliente}, \text{carrera}\} = R_{\text{estudiante}}$ $\implies$ **Clave candidata 2:** $\{\text{boleta}\}$.
4. **`docente_administrativo`**:
   * $(\text{id\_cliente})^+ = \{\text{id\_cliente}\} \xrightarrow{DF_7} \{\text{id\_cliente}, \text{num\_empleado}, \text{departamento}\} = R_{\text{docente}}$ $\implies$ **Clave candidata 1:** $\{\text{id\_cliente}\}$.
   * $(\text{num\_empleado})^+ = \{\text{num\_empleado}\} \xrightarrow{DF_8} \{\text{num\_empleado}, \text{id\_cliente}, \text{departamento}\} = R_{\text{docente}}$ $\implies$ **Clave candidata 2:** $\{\text{num\_empleado}\}$.
5. **`producto`** (con `id_categoria` y `categoria`):
   * $(\text{id\_producto})^+ = \{\text{id\_producto}\} \xrightarrow{DF_9} R_{\text{producto}}$ $\implies$ **Única clave candidata:** $\{\text{id\_producto}\}$.
   * *(Nota: $(\text{id\_categoria})^+ = \{\text{id\_categoria}, \text{categoria}\} \neq R_{\text{producto}}$, por lo que no es superclave).*
6. **`compra`**:
   * $(\text{id\_compra})^+ = \{\text{id\_compra}\} \xrightarrow{DF_{12}} R_{\text{compra}}$ $\implies$ **Única clave candidata:** $\{\text{id\_compra}\}$.
7. **`detalle_compra`**:
   * $(\text{id\_compra})^+ = \{\text{id\_compra}\} \neq R_{\text{detalle}}$ y $(\text{num\_renglon})^+ = \{\text{num\_renglon}\} \neq R_{\text{detalle}}$.
   * $(\text{id\_compra}, \text{num\_renglon})^+ \xrightarrow{DF_{13}} R_{\text{detalle}}$ $\implies$ **Clave candidata 1:** $\{\text{id\_compra}, \text{num\_renglon}\}$.
   * $(\text{id\_compra}, \text{id\_producto})^+ \xrightarrow{DF_{14}} R_{\text{detalle}}$ $\implies$ **Clave candidata 2:** $\{\text{id\_compra}, \text{id\_producto}\}$.
8. **`factura`**:
   * $(\text{folio\_fiscal})^+ \xrightarrow{DF_{15}} R_{\text{factura}}$ $\implies$ **Clave candidata 1:** $\{\text{folio\_fiscal}\}$.
   * $(\text{id\_compra})^+ \xrightarrow{DF_{16}} R_{\text{factura}}$ $\implies$ **Clave candidata 2:** $\{\text{id\_compra}\}$.
   * *(Nota: $(\text{rfc})^+ = \{\text{rfc}\} \neq R_{\text{factura}}$, pues un mismo RFC puede facturar varias compras).*

---

### 3. Reducción de $F$ a un conjunto mínimo ($F_{\min}$) en 3 pasos

#### Paso 1: Descomponer lados derechos a atributos simples (Regla de descomposición)
Cada dependencia $X \rightarrow A_1 A_2 \dots A_k$ se separa en dependencias individuales $X \rightarrow A_i$:
* `escuela`: $\text{id\_escuela} \rightarrow \text{nombre}$; $\text{nombre} \rightarrow \text{id\_escuela}$.
* `cliente`: $\text{id\_cliente} \rightarrow \text{nombre}$, $\text{id\_cliente} \rightarrow \text{telefono\_whatsapp}$, $\text{id\_cliente} \rightarrow \text{id\_escuela}$; $\text{telefono\_whatsapp} \rightarrow \text{id\_cliente}$, $\text{telefono\_whatsapp} \rightarrow \text{nombre}$, $\text{telefono\_whatsapp} \rightarrow \text{id\_escuela}$.
* `estudiante`: $\text{id\_cliente} \rightarrow \text{boleta}$, $\text{id\_cliente} \rightarrow \text{carrera}$; $\text{boleta} \rightarrow \text{id\_cliente}$, $\text{boleta} \rightarrow \text{carrera}$.
* `docente_administrativo`: $\text{id\_cliente} \rightarrow \text{num\_empleado}$, $\text{id\_cliente} \rightarrow \text{departamento}$; $\text{num\_empleado} \rightarrow \text{id\_cliente}$, $\text{num\_empleado} \rightarrow \text{departamento}$.
* `producto`: $\text{id\_producto} \rightarrow \text{id\_vendedor}$, $\text{id\_producto} \rightarrow \text{id\_escuela}$, $\text{id\_producto} \rightarrow \text{nombre}$, $\text{id\_producto} \rightarrow \text{id\_categoria}$, $\text{id\_producto} \rightarrow \text{categoria}$, $\text{id\_producto} \rightarrow \text{precio\_costo}$, $\text{id\_producto} \rightarrow \text{precio\_venta}$, $\text{id\_producto} \rightarrow \text{stock\_disponible}$, $\text{id\_producto} \rightarrow \text{es\_global}$, $\text{id\_producto} \rightarrow \text{imagen\_url}$, $\text{id\_producto} \rightarrow \text{creado\_en}$; $\text{id\_categoria} \rightarrow \text{categoria}$; $\text{categoria} \rightarrow \text{id\_categoria}$.
* `compra`: $\text{id\_compra} \rightarrow \text{fecha\_hora}$, $\text{id\_compra} \rightarrow \text{monto\_total}$, $\text{id\_compra} \rightarrow \text{estado\_pago}$, $\text{id\_compra} \rightarrow \text{metodo\_pago}$, $\text{id\_compra} \rightarrow \text{id\_cliente}$.
* `detalle_compra`: $\text{id\_compra}, \text{num\_renglon} \rightarrow \text{id\_producto}$, $\text{id\_compra}, \text{num\_renglon} \rightarrow \text{cantidad}$, $\text{id\_compra}, \text{num\_renglon} \rightarrow \text{precio\_unitario}$; $\text{id\_compra}, \text{id\_producto} \rightarrow \text{num\_renglon}$, $\text{id\_compra}, \text{id\_producto} \rightarrow \text{cantidad}$, $\text{id\_compra}, \text{id\_producto} \rightarrow \text{precio\_unitario}$.
* `factura`: $\text{folio\_fiscal} \rightarrow \text{rfc}$, $\text{folio\_fiscal} \rightarrow \text{id\_compra}$; $\text{id\_compra} \rightarrow \text{folio\_fiscal}$, $\text{id\_compra} \rightarrow \text{rfc}$.

#### Paso 2: Eliminar atributos sobrantes (extraños) en los lados izquierdos
Solo existen determinantes compuestos en `detalle_compra`:
* Para $\text{id\_compra}, \text{num\_renglon} \rightarrow A$ ($A \in \{\text{id\_producto}, \text{cantidad}, \text{precio\_unitario}\}$):
  * $(\text{id\_compra})^+_F = \{\text{id\_compra}, \text{fecha\_hora}, \text{monto\_total}, \text{estado\_pago}, \text{metodo\_pago}, \text{id\_cliente}, \text{folio\_fiscal}, \text{rfc}\}$, que **no** contiene a $A$.
  * $(\text{num\_renglon})^+_F = \{\text{num\_renglon}\}$, que **no** contiene a $A$.
  * **Conclusión:** Ningún atributo sobra en $\{\text{id\_compra}, \text{num\_renglon}\}$.
* Para $\text{id\_compra}, \text{id\_producto} \rightarrow B$ ($B \in \{\text{num\_renglon}, \text{cantidad}, \text{precio\_unitario}\}$):
  * $(\text{id\_compra})^+_F$ no contiene a $B$, y $(\text{id\_producto})^+_F$ solo contiene atributos propios de `producto`, no de `detalle_compra`.
  * **Conclusión:** Ningún atributo sobra en $\{\text{id\_compra}, \text{id\_producto}\}$.

#### Paso 3: Eliminar dependencias redundantes mediante cierres
Se evalúa si para alguna dependencia $X \rightarrow A \in F_2$, se cumple $A \in (X)^+_{F_2 - \{X \rightarrow A\}}$:

1. **En `producto` — Eliminación de $\text{id\_producto} \rightarrow \text{categoria}$:**
   * Sea $F' = F_2 - \{\text{id\_producto} \rightarrow \text{categoria}\}$.
   * Calculamos $(\text{id\_producto})^+_{F'}$:
     * Inicialmente: $\{\text{id\_producto}\}$.
     * Por $\text{id\_producto} \rightarrow \text{id\_categoria} \in F'$: se agrega $\text{id\_categoria}$.
     * Por $\text{id\_categoria} \rightarrow \text{categoria} \in F'$: se agrega $\text{categoria}$.
   * Dado que $\text{categoria} \in (\text{id\_producto})^+_{F'}$, la dependencia transitiva **$\text{id\_producto} \rightarrow \text{categoria}$ es redundante y se elimina**.
2. **En `cliente` — Eliminación de dependencias transitivas por claves equivalentes:**
   * Como $\text{id\_cliente} \leftrightarrow \text{telefono\_whatsapp}$:
     * En $F' = F_2 - \{\text{telefono\_whatsapp} \rightarrow \text{nombre}\}$, $(\text{telefono\_whatsapp})^+_{F'}$ contiene a $\text{id\_cliente}$ y por $\text{id\_cliente} \rightarrow \text{nombre}$ deduce $\text{nombre}$. Se eliminan $\text{telefono\_whatsapp} \rightarrow \text{nombre}$ y $\text{telefono\_whatsapp} \rightarrow \text{id\_escuela}$, conservando $\text{telefono\_whatsapp} \rightarrow \text{id\_cliente}$.
3. **En `estudiante` y `docente_administrativo`:**
   * De manera análoga, como $\text{id\_cliente} \leftrightarrow \text{boleta}$ y $\text{id\_cliente} \leftrightarrow \text{num\_empleado}$, se eliminan $\text{boleta} \rightarrow \text{carrera}$ y $\text{num\_empleado} \rightarrow \text{departamento}$ por deducirse transitivamente vía $\text{id\_cliente}$.
4. **En `detalle_compra` y `factura`:**
   * En `detalle_compra`, como $\{\text{id\_compra}, \text{num\_renglon}\} \leftrightarrow \{\text{id\_compra}, \text{id\_producto}\}$, se eliminan $\text{id\_compra}, \text{id\_producto} \rightarrow \text{cantidad}$ y $\text{id\_compra}, \text{id\_producto} \rightarrow \text{precio\_unitario}$ (deducibles vía `num_renglon`).
   * En `factura`, como $\text{folio\_fiscal} \leftrightarrow \text{id\_compra}$, se elimina $\text{id\_compra} \rightarrow \text{rfc}$ (deducible vía `folio_fiscal`).

Con estas eliminaciones justificadas por cierres queda conformada la cubierta mínima **$F_{\min}$**.

---

### 4. Intercambio de $F$ con otro equipo y demostración de equivalencia

> **Protocolo de verificación formal ($F \equiv G$):** Dos conjuntos de dependencias funcionales $F$ y $G$ son equivalentes si y solo si $F^+ = G^+$, lo cual se demuestra comprobando dos inclusiones:
> 1. **$F \subseteq G^+$:** Para cada $X \rightarrow Y \in F$, calcular $(X)^+_G$ y verificar que $Y \subseteq (X)^+_G$.
> 2. **$G \subseteq F^+$:** Para cada $W \rightarrow Z \in G$, calcular $(W)^+_F$ y verificar que $Z \subseteq (W)^+_F$.

#### Registro del intercambio realizado
* **Equipo compañero:** *(Completar nombre del equipo al intercambiar)*
* **Conjunto $G$ recibido (representación alternativa de `cliente` y `producto`):**
  * $G_1: \text{telefono\_whatsapp} \rightarrow \text{id\_cliente}, \text{nombre}, \text{id\_escuela}$
  * $G_2: \text{id\_cliente} \rightarrow \text{telefono\_whatsapp}$
  * $G_3: \text{id\_producto} \rightarrow \text{id\_vendedor}, \text{id\_escuela}, \text{nombre}, \text{id\_categoria}, \text{precio\_costo}, \text{precio\_venta}, \text{stock\_disponible}, \text{es\_global}, \text{imagen\_url}, \text{creado\_en}$
  * $G_4: \text{id\_categoria} \rightarrow \text{categoria}$ y $G_5: \text{categoria} \rightarrow \text{id\_categoria}$
* **Demostración de equivalencia ($F \equiv G$):**
  1. **Prueba $F \subseteq G^+$:** En $F$ tenemos $\text{id\_cliente} \rightarrow \text{nombre}, \text{id\_escuela}$. Calculando el cierre bajo $G$: $(\text{id\_cliente})^+_G = \{\text{id\_cliente}\} \xrightarrow{G_2} \{\text{id\_cliente}, \text{telefono\_whatsapp}\} \xrightarrow{G_1} \{\text{id\_cliente}, \text{telefono\_whatsapp}, \text{nombre}, \text{id\_escuela}\}$. Como $\{\text{nombre}, \text{id\_escuela}\} \subseteq (\text{id\_cliente})^+_G$, la dependencia de $F$ está implicada por $G$.
  2. **Prueba $G \subseteq F^+$:** En $G$ tenemos $\text{telefono\_whatsapp} \rightarrow \text{nombre}, \text{id\_escuela}$. Calculando el cierre bajo $F$: $(\text{telefono\_whatsapp})^+_F = \{\text{telefono\_whatsapp}\} \xrightarrow{DF_4} \{\text{telefono\_whatsapp}, \text{id\_cliente}, \text{nombre}, \text{id\_escuela}\}$. Como $\{\text{nombre}, \text{id\_escuela}\} \subseteq (\text{telefono\_whatsapp})^+_F$, $G$ también está implicado por $F$.
  3. **Resultado:** $F^+ = G^+$, por lo tanto **ambos conjuntos son matemáticamente equivalentes**.

---

## Ejercicio 1.3. Formas Normales (1FN–BCNF), Descomposición y Pruebas Formales

### 1. Diagnóstico de Forma Normal por tabla

| Tabla | 1FN | 2FN | 3FN | BCNF | Estado / Observación |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `escuela` | Sí | Sí | Sí | Sí | En BCNF (`id_escuela` y `nombre` son superclaves). |
| `cliente` | Sí | Sí | Sí | Sí | En BCNF (`id_cliente` y `telefono_whatsapp` son superclaves). |
| `estudiante` | Sí | Sí | Sí | Sí* | En BCNF; requiere constraint `UNIQUE(boleta)` en DDL. |
| `docente_administrativo` | Sí | Sí | Sí | Sí* | En BCNF; requiere constraint `UNIQUE(num_empleado)` en DDL. |
| `producto` *(antes de migrar)* | Sí | Sí | **No** *(con catálogo)* | **No** | Presenta redundancia textual de `categoria` y dependencia transitiva $\text{id\_producto} \rightarrow \text{id\_categoria} \rightarrow \text{categoria}$. |
| `compra` | Sí | Sí | Sí | Sí | En BCNF (`id_compra` es única clave candidata). |
| `detalle_compra` | Sí | Sí | Sí | Sí | En BCNF (`{id_compra, num_renglon}` y `{id_compra, id_producto}` son superclaves; `precio_unitario` es histórico). |
| `factura` | Sí | Sí | Sí | Sí | En BCNF (`folio_fiscal` e `id_compra` son superclaves; `rfc` no determina otros atributos). |

### 2. Descomposición de `producto` hacia 3FN y BCNF

Para eliminar la anomalía de catálogo y la dependencia transitiva $\text{id\_producto} \rightarrow \text{id\_categoria} \rightarrow \text{categoria}$, se descompone `producto` en dos relaciones:

1. **`categoria`**($\underline{\text{id\_categoria}}$, $\text{nombre}$)
   * Claves candidatas: $\{\text{id\_categoria}\}$ (PK) y $\{\text{nombre}\}$ (`UNIQUE`).
   * Dependencias: $\text{id\_categoria} \rightarrow \text{nombre}$ y $\text{nombre} \rightarrow \text{id\_categoria}$. Ambos determinantes son superclaves $\implies$ **Cumple 3FN y BCNF**.
2. **`producto`**($\underline{\text{id\_producto}}$, $\text{id\_vendedor}$, $\text{id\_escuela}$, $\text{id\_categoria}$, $\text{nombre}$, $\text{precio\_costo}$, $\text{precio\_venta}$, $\text{stock\_disponible}$, $\text{es\_global}$, $\text{imagen\_url}$, $\text{creado\_en}$)
   * Clave candidata: $\{\text{id\_producto}\}$ (PK).
   * Único determinante no trivial: $\text{id\_producto}$ (superclave) $\implies$ **Cumple 3FN y BCNF**.

### 3. Comprobación de Reunión sin Pérdida y Preservación de Dependencias

* **Prueba de reunión sin pérdida (*Lossless Join*):**
  Sea $R_1 = \text{categoria}(\text{id\_categoria}, \text{nombre})$ y $R_2 = \text{producto}(\text{id\_producto}, \dots, \text{id\_categoria}, \dots)$.
  La intersección de atributos comunes es:
  $$R_1 \cap R_2 = \{\text{id\_categoria}\}$$
  Dado que en $R_1$ se cumple $\text{id\_categoria} \rightarrow \text{nombre}$, la intersección $R_1 \cap R_2$ es **superclave de $R_1$** ($R_1 \cap R_2 \rightarrow R_1$). Por el teorema de Heath, la descomposición garantiza **reunión sin pérdida** ($R_1 \bowtie R_2 = R$).
* **Preservación de dependencias funcionales:**
  Todas las dependencias de $F_{\min}$ quedan contenidas localmente dentro de una sola tabla sin requerir reuniones para validar restricciones: $\text{id\_categoria} \leftrightarrow \text{nombre}$ se verifica íntegramente en `categoria`, y $\text{id\_producto} \rightarrow \dots, \text{id\_categoria}$ se verifica íntegramente en `producto`. Por tanto, $(F_{R_1} \cup F_{R_2})^+ = F^+$.
