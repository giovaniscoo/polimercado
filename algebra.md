# Práctica Integrada (6, 7 y 8): Álgebra Relacional y RelaX — `PoliMercado`

## Esquema Relacional de Referencia

* `Escuela(siglas_escuela, nombre_escuela, alcaldia)`
* `Usuario(numero_boleta_empleado, nombre_vendedor, correo, telefono, siglas_escuela)`
* `Categoria(id_categoria, nombre_categoria)`
* `Producto(id_producto, titulo, descripcion, precio, disponible, id_categoria, numero_boleta_empleado, siglas_escuela)`

---

## Parte A: Conjunto de Ejercicios de Álgebra Relacional

### 1. Selección ($\sigma$)
* **Consulta:** Obtener todos los productos disponibles en ESCOM cuyo precio sea menor o igual a $\$150$.
* **Expresión en Álgebra Relacional:**
  $$\sigma_{\text{siglas\_escuela} = \text{'ESCOM'} \land \text{disponible} = 1 \land \text{precio} \le 150}(\text{Producto})$$
* **Sintaxis RelaX:**
  ```text
  sigma siglas_escuela = 'ESCOM' and disponible = 1 and precio <= 150 (Producto)
  ```

### 2. Proyección ($\pi$)
* **Consulta:** Mostrar únicamente el título, el precio y la escuela de todos los productos registrados.
* **Expresión en Álgebra Relacional:**
  $$\pi_{\text{titulo}, \text{precio}, \text{siglas\_escuela}}(\text{Producto})$$
* **Sintaxis RelaX:**
  ```text
  pi titulo, precio, siglas_escuela (Producto)
  ```

### 3. Operaciones de Conjuntos ($\cup$, $\cap$, $-$)

* **3a. Unión ($\cup$):** Obtener los identificadores institucionales (`numero_boleta_empleado`) de usuarios que pertenecen a `ESCOM` o a `UPIITA`.
  $$\pi_{\text{numero\_boleta\_empleado}}(\sigma_{\text{siglas\_escuela} = \text{'ESCOM'}}(\text{Usuario})) \cup \pi_{\text{numero\_boleta\_empleado}}(\sigma_{\text{siglas\_escuela} = \text{'UPIITA'}}(\text{Usuario}))$$
  ```text
  (pi numero_boleta_empleado (sigma siglas_escuela = 'ESCOM' (Usuario))) union (pi numero_boleta_empleado (sigma siglas_escuela = 'UPIITA' (Usuario)))
  ```

* **3b. Intersección ($\cap$):** Obtener las siglas de las escuelas que cuentan tanto con productos de la categoría `1` (Comida) como con productos de la categoría `2` (Material Académico).
  $$\pi_{\text{siglas\_escuela}}(\sigma_{\text{id\_categoria} = 1}(\text{Producto})) \cap \pi_{\text{siglas\_escuela}}(\sigma_{\text{id\_categoria} = 2}(\text{Producto}))$$
  ```text
  (pi siglas_escuela (sigma id_categoria = 1 (Producto))) intersect (pi siglas_escuela (sigma id_categoria = 2 (Producto)))
  ```

* **3c. Diferencia ($-$):** Obtener el número de boleta o empleado de los usuarios registrados que **aún no** han publicado ningún producto.
  $$\pi_{\text{numero\_boleta\_empleado}}(\text{Usuario}) - \pi_{\text{numero\_boleta\_empleado}}(\text{Producto})$$
  ```text
  (pi numero_boleta_empleado (Usuario)) except (pi numero_boleta_empleado (Producto))
  ```

### 4. Producto Cartesiano ($\times$)
* **Consulta:** Generar todas las combinaciones posibles entre las escuelas registradas y las categorías existentes en el sistema.
* **Expresión en Álgebra Relacional:**
  $$\pi_{\text{siglas\_escuela}, \text{nombre\_escuela}}(\text{Escuela}) \times \pi_{\text{id\_categoria}, \text{nombre\_categoria}}(\text{Categoria})$$
* **Sintaxis RelaX:**
  ```text
  (pi siglas_escuela, nombre_escuela (Escuela)) cross join (pi id_categoria, nombre_categoria (Categoria))
  ```

### 5. Reuniones ($\bowtie$)
* **Consulta:** Obtener el catálogo detallado con el título del producto, su precio, el nombre de su categoría y el nombre completo del vendedor (incluyendo su boleta/empleado) para productos disponibles.
* **Expresión en Álgebra Relacional:**
  $$\pi_{\text{titulo}, \text{precio}, \text{nombre\_categoria}, \text{nombre\_vendedor}, \text{numero\_boleta\_empleado}}\Big(\sigma_{\text{disponible} = 1}(\text{Producto}) \bowtie \text{Categoria} \bowtie \text{Usuario}\Big)$$
* **Sintaxis RelaX:**
  ```text
  pi titulo, precio, nombre_categoria, nombre_vendedor, numero_boleta_empleado (
    (sigma disponible = 1 (Producto)) join Categoria join Usuario
  )
  ```

### 6. Agrupación y Funciones de Agregación ($\gamma$)
* **Consulta:** Calcular el total de productos publicados, el precio promedio y el precio máximo por cada plantel (`siglas_escuela`).
* **Expresión en Álgebra Relacional:**
  $${}_{\text{siglas\_escuela}}\gamma_{\text{COUNT}(\text{id\_producto}) \rightarrow \text{total\_productos},\; \text{AVG}(\text{precio}) \rightarrow \text{precio\_promedio},\; \text{MAX}(\text{precio}) \rightarrow \text{precio\_maximo}}(\text{Producto})$$
* **Sintaxis RelaX:**
  ```text
  gamma siglas_escuela; count(id_producto)->total_productos, avg(precio)->precio_promedio, max(precio)->precio_maximo (Producto)
  ```

### 7. División ($\div$)
* **Consulta:** Encontrar el `numero_boleta_empleado` de los vendedores que tienen publicaciones en **todas** las categorías registradas en `Categoria`.
* **Expresión en Álgebra Relacional:**
  $$\pi_{\text{numero\_boleta\_empleado}, \text{id\_categoria}}(\text{Producto}) \div \pi_{\text{id\_categoria}}(\text{Categoria})$$
* **Equivalencia con operadores básicos (compatible con cualquier versión de RelaX):**
  $$\pi_{\text{numero\_boleta\_empleado}}(\text{Producto}) - \pi_{\text{numero\_boleta\_empleado}}\Big(\big(\pi_{\text{numero\_boleta\_empleado}}(\text{Producto}) \times \pi_{\text{id\_categoria}}(\text{Categoria})\big) - \pi_{\text{numero\_boleta\_empleado}, \text{id\_categoria}}(\text{Producto})\Big)$$
* **Sintaxis RelaX:**
  ```text
  (pi numero_boleta_empleado, id_categoria (Producto)) / (pi id_categoria (Categoria))
  ```

---

## Parte B: Consulta Representativa en RelaX vs. SQL Equivalente

### Pregunta de negocio
> *"¿Qué productos disponibles en ESCOM tienen un precio menor a $\$120$, mostrando el título del producto, su precio, la categoría y el nombre junto con el número de boleta/empleado del vendedor?"*

### 1. Expresión en Álgebra Relacional y RelaX
$$\pi_{\text{titulo}, \text{precio}, \text{nombre\_categoria}, \text{nombre\_vendedor}, \text{numero\_boleta\_empleado}}\Big(\sigma_{\text{Producto.siglas\_escuela} = \text{'ESCOM'} \land \text{disponible} = 1 \land \text{precio} < 120}(\text{Producto}) \bowtie \text{Categoria} \bowtie \text{Usuario}\Big)$$

```text
pi Producto.titulo, Producto.precio, Categoria.nombre_categoria, Usuario.nombre_vendedor, Usuario.numero_boleta_empleado (
  (sigma Producto.siglas_escuela = 'ESCOM' and Producto.disponible = 1 and Producto.precio < 120 (Producto))
  join Producto.id_categoria = Categoria.id_categoria Categoria
  join Producto.numero_boleta_empleado = Usuario.numero_boleta_empleado Usuario
)
```

### 2. Consulta SQL Equivalente
```sql
SELECT 
    p.titulo,
    p.precio,
    c.nombre_categoria,
    u.nombre_vendedor,
    u.numero_boleta_empleado
FROM Producto p
INNER JOIN Categoria c ON p.id_categoria = c.id_categoria
INNER JOIN Usuario u ON p.numero_boleta_empleado = u.numero_boleta_empleado
WHERE p.siglas_escuela = 'ESCOM'
  AND p.disponible = 1
  AND p.precio < 120;
```

### 3. Comparación de Resultados (RelaX vs. Gestor SQL)

| Campo | Resultado esperado en RelaX | Resultado esperado en SQL | ¿Coinciden? |
| :--- | :--- | :--- | :--- |
| `titulo` | `Chilaquiles verdes` | `Chilaquiles verdes` | Sí |
| `precio` | `45` | `45.00` | Sí |
| `nombre_categoria` | `Comida y Bebidas` | `Comida y Bebidas` | Sí |
| `nombre_vendedor` | `Giovanni García` | `Giovanni García` | Sí |
| `numero_boleta_empleado` | `2023630145` | `2023630145` | Sí |

#### Evidencia visual de ejecución
* **Captura en RelaX:**
  > *TODO (Giovanni): Pegar aquí la captura de RelaX ejecutando la consulta representativa (`img/captura_relax_polimercado.png`).*
* **Captura en Gestor SQL:**
  > *TODO (Giovanni): Pegar aquí la captura del gestor SQL ejecutando el `SELECT` equivalente (`img/captura_sql_polimercado.png`).*
