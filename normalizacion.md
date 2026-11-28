# Normalización del Esquema `PoliMercado` (1FN, 2FN, 3FN y FNBC)

## 1. Contexto y Decisión de Normalización

Durante el diseño inicial de **PoliMercado**, los datos necesarios para publicar un artículo dentro de los planteles del IPN se concentraban en una relación universal denominada `Publicacion_Universal`, donde cada fila almacenaba simultáneamente los datos del producto anunciado, la información del vendedor (identificado institucionalmente mediante su **número de boleta o número de empleado**) y los datos del plantel académico.

### Relación Universal Inicial ($R_0$)

$$R_0(\text{id\_producto}, \text{titulo}, \text{descripcion}, \text{precio}, \text{disponible}, \text{fecha\_publicacion}, \text{id\_categoria}, \text{nombre\_categoria}, \text{numero\_boleta\_empleado}, \text{nombre\_vendedor}, \text{correo}, \text{telefono}, \text{siglas\_escuela}, \text{nombre\_escuela}, \text{alcaldia})$$

Mantener esta estructura en una sola tabla provocaba **anomalías de inserción** (no poder registrar un plantel o categoría sin tener un producto publicado), **anomalías de actualización** (tener que modificar el teléfono o plantel de un vendedor en decenas de filas) y **anomalías de borrado** (perder los datos del vendedor al eliminar su último producto).

---

## 2. Dependencias Funcionales ($DF$) y Claves Candidatas

A partir de las reglas de negocio de `PoliMercado`, se identifican las siguientes dependencias funcionales no triviales:

1. $DF_1: \text{id\_producto} \rightarrow \text{titulo}, \text{descripcion}, \text{precio}, \text{disponible}, \text{fecha\_publicacion}, \text{id\_categoria}, \text{numero\_boleta\_empleado}, \text{siglas\_escuela}$
2. $DF_2: \text{id\_categoria} \rightarrow \text{nombre\_categoria}$
3. $DF_3: \text{numero\_boleta\_empleado} \rightarrow \text{nombre\_vendedor}, \text{correo}, \text{telefono}, \text{siglas\_escuela}$
4. $DF_4: \text{correo} \rightarrow \text{numero\_boleta\_empleado}, \text{nombre\_vendedor}, \text{telefono}, \text{siglas\_escuela}$
5. $DF_5: \text{siglas\_escuela} \rightarrow \text{nombre\_escuela}, \text{alcaldia}$

### Determinación de Claves Candidatas

Calculando el cierre de atributos $(\text{id\_producto})^+$ sobre $R_0$:

* De $DF_1$ se obtienen: $\text{titulo}, \text{descripcion}, \text{precio}, \text{disponible}, \text{fecha\_publicacion}, \text{id\_categoria}, \text{numero\_boleta\_empleado}, \text{siglas\_escuela}$.
* Aplicando $DF_2$ sobre $\text{id\_categoria}$ se obtiene: $\text{nombre\_categoria}$.
* Aplicando $DF_3$ sobre $\text{numero\_boleta\_empleado}$ se obtienen: $\text{nombre\_vendedor}, \text{correo}, \text{telefono}$.
* Aplicando $DF_5$ sobre $\text{siglas\_escuela}$ se obtienen: $\text{nombre\_escuela}, \text{alcaldia}$.

Por lo tanto, $(\text{id\_producto})^+ = R_0$, confirmando que **$\text{id\_producto}$** es la única clave candidata (y clave primaria) de la relación universal.

---

## 3. Proceso de Normalización Paso a Paso

### Primera Forma Normal (1FN)
* **Regla:** Todos los atributos deben contener valores atómicos (indivisibles) y no deben existir grupos repetitivos.
* **Aplicación:** Se garantiza que cada registro de `Publicacion_Universal` corresponda a un único producto con un único número de contacto y una única escuela asociada, eliminando listas separadas por comas en categorías o etiquetas.

### Segunda Forma Normal (2FN)
* **Regla:** La relación debe estar en 1FN y todo atributo no primo debe depender funcionalmente de forma completa de toda clave candidata (sin dependencias parciales).
* **Aplicación:** Dado que la clave primaria de $R_0$ es simple ($\text{id\_producto}$), no existen dependencias parciales respecto a claves compuestas; sin embargo, al descomponer entidades con claves propias (`Usuario` y `Escuela`), se asegura que cada atributo dependa íntegramente de la clave de su entidad.

### Tercera Forma Normal (3FN)
* **Regla:** La relación debe estar en 2FN y ningún atributo no primo debe depender transitivamente de una clave candidata (es decir, para toda $DF$ no trivial $X \rightarrow A$, $X$ es superclave o $A$ es atributo primo).
* **Detección de dependencias transitivas en $R_0$:**
  * $\text{id\_producto} \rightarrow \text{id\_categoria} \rightarrow \text{nombre\_categoria}$
  * $\text{id\_producto} \rightarrow \text{numero\_boleta\_empleado} \rightarrow \text{nombre\_vendedor}, \text{correo}, \text{telefono}$
  * $\text{id\_producto} \rightarrow \text{siglas\_escuela} \rightarrow \text{nombre\_escuela}, \text{alcaldia}$
* **Descomposición resultante en 3FN:**
  1. **`Escuela`**($\underline{\text{siglas\_escuela}}$, $\text{nombre\_escuela}$, $\text{alcaldia}$)
  2. **`Categoria`**($\underline{\text{id\_categoria}}$, $\text{nombre\_categoria}$)
  3. **`Usuario`**($\underline{\text{numero\_boleta\_empleado}}$, $\text{nombre\_vendedor}$, $\text{correo}$, $\text{telefono}$, $\text{siglas\_escuela}$ [FK])
  4. **`Producto`**($\underline{\text{id\_producto}}$, $\text{titulo}$, $\text{descripcion}$, $\text{precio}$, $\text{disponible}$, $\text{fecha\_publicacion}$, $\text{id\_categoria}$ [FK], $\text{numero\_boleta\_empleado}$ [FK], $\text{siglas\_escuela}$ [FK])

---

## 4. Comprobación de Forma Normal de Boyce-Codd (FNBC)

Una relación está en **FNBC** si y solo si para toda dependencia funcional no trivial $X \rightarrow Y$ que se cumple en ella, el determinante $X$ es una **superclave** de dicha relación:

1. **En `Escuela`:** La única $DF$ no trivial es $\text{siglas\_escuela} \rightarrow \text{nombre\_escuela}, \text{alcaldia}$. Como $\text{siglas\_escuela}$ es clave primaria (superclave), cumple FNBC.
2. **En `Categoria`:** La única $DF$ no trivial es $\text{id\_categoria} \rightarrow \text{nombre\_categoria}$. Como $\text{id\_categoria}$ es clave primaria (superclave), cumple FNBC.
3. **En `Usuario`:** Las $DF$ no triviales son:
   * $\text{numero\_boleta\_empleado} \rightarrow \text{nombre\_vendedor}, \text{correo}, \text{telefono}, \text{siglas\_escuela}$
   * $\text{correo} \rightarrow \text{numero\_boleta\_empleado}, \text{nombre\_vendedor}, \text{telefono}, \text{siglas\_escuela}$
   Al declarar `correo` con restricción `UNIQUE` en la base de datos, tanto $\text{numero\_boleta\_empleado}$ como $\text{correo}$ son claves candidatas (superclaves), por lo que cumple FNBC.
4. **En `Producto`:** La única $DF$ no trivial es $\text{id\_producto} \rightarrow \text{titulo}, \text{descripcion}, \text{precio}, \text{disponible}, \text{fecha\_publicacion}, \text{id\_categoria}, \text{numero\_boleta\_empleado}, \text{siglas\_escuela}$. Como $\text{id\_producto}$ es superclave, cumple FNBC.

**Conclusión:** El esquema descompuesto preserva todas las dependencias funcionales sin pérdida de información y satisface tanto **3FN** como **FNBC**.
