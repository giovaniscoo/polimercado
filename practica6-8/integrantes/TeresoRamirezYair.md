# Entrega Individual — Tereso Ramírez Yair

* **Rol en el equipo:** Integrante 2 (Almacén y formas normales, consultas de selección/proyección/conjuntos/producto cartesiano y análisis algebraico del proyecto asignado).
* **Repositorio:** `giovaniscoo/polimercado` (rama `practica6-8`).

---

## 1. Tres Consultas Propias en Álgebra Relacional y SQL

### Consulta Propia 1 — División (÷): Escuelas que ofrecen productos de todas las categorías
* **Pregunta:** ¿Qué identificadores de escuelas (`id_escuela`) cuentan con al menos un producto publicado en **todas** las categorías registradas en `categoria`?
* **Expresión en Álgebra Relacional:** `pi id_escuela, id_categoria (producto) / pi id_categoria (categoria)`
* **Sintaxis en RelaX:** `(pi id_escuela, id_categoria (producto)) / (pi id_categoria (categoria))`
* **Captura en RelaX:** ![Consulta Propia 1 RelaX](../evidencias/yair-propia-01.png)
* **SQL Equivalente:**
  `SELECT e.id_escuela, e.nombre FROM escuela AS e WHERE NOT EXISTS (SELECT c.id_categoria FROM categoria AS c WHERE NOT EXISTS (SELECT 1 FROM producto AS p WHERE p.id_escuela = e.id_escuela AND p.id_categoria = c.id_categoria));`

### Consulta Propia 2 — Reunión Externa Izquierda (⟕): Todas las categorías y los productos asociados
* **Pregunta:** ¿Cuál es el listado de todas las categorías del catálogo junto con el nombre de sus productos publicados, conservando incluso aquellas categorías que aún no tienen artículos registrados?
* **Expresión en Álgebra Relacional:** `pi categoria.nombre, producto.nombre (categoria left outer join categoria.id_categoria = producto.id_categoria producto)`
* **Sintaxis en RelaX:** `pi categoria.nombre, producto.nombre (categoria left outer join categoria.id_categoria = producto.id_categoria producto)`
* **Captura en RelaX:** ![Consulta Propia 2 RelaX](../evidencias/yair-propia-02.png)
* **SQL Equivalente:**
  `SELECT c.nombre AS categoria, p.nombre AS producto FROM categoria AS c LEFT JOIN producto AS p ON c.id_categoria = p.id_categoria ORDER BY c.id_categoria, p.id_producto;`

### Consulta Propia 3 — Selección, Reunión y Proyección (π, ⋈, σ): Estudiantes compradores con compras pendientes
* **Pregunta:** ¿Cuál es el nombre, boleta y carrera de los estudiantes que tienen compras registradas con estado `Pendiente`?
* **Expresión en Álgebra Relacional:** `pi nombre, boleta, carrera, monto_total (cliente join estudiante join (sigma estado_pago = 'Pendiente' (compra)))`
* **Sintaxis en RelaX:** `pi nombre, boleta, carrera, monto_total (cliente join estudiante join (sigma estado_pago = 'Pendiente' (compra)))`
* **Captura en RelaX:** ![Consulta Propia 3 RelaX](../evidencias/yair-propia-03.png)
* **SQL Equivalente:**
  `SELECT cl.nombre, es.boleta, es.carrera, co.monto_total FROM cliente AS cl INNER JOIN estudiante AS es USING (id_cliente) INNER JOIN compra AS co USING (id_cliente) WHERE co.estado_pago = 'Pendiente';`

---

## 2. Explicación con Palabras Propias de la Descomposición (`producto` -> `categoria`)

En el diseño original de `polimercado.sql`, la tabla `producto` guardaba la categoría directamente como una cadena de texto (`categoria VARCHAR(100)`). Aunque su clave primaria simple (`id_producto`) hacía que cumpliera Primera y Segunda Forma Normal, mantener el nombre de la categoría repetido en cada artículo provocaba anomalías operativas: si un vendedor escribía `"Comida"` y otro `"comida"`, se fragmentaba el catálogo (anomalía de actualización), no era posible dar de alta una categoría oficial antes de que existiera un producto en ella (anomalía de inserción) y, al borrar el único artículo de un rubro, desaparecía la referencia a esa categoría (anomalía de borrado).

Para resolverlo sin perder información, aplicamos una proyección en dos relaciones: creamos el catálogo maestro `categoria(id_categoria, nombre)` con restricción `UNIQUE` en el nombre, y sustituimos el texto libre en `producto` por la llave foránea `id_categoria`. De este modo, el atributo común `id_categoria` funciona como clave primaria en `categoria`, garantizando que al hacer `producto ⋈ categoria` reconstruyamos exactamente las tuplas originales sin generar registros falsos (reunión sin pérdida) y preservando todas las dependencias funcionales del modelo.
