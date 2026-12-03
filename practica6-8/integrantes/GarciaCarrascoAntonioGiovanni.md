# Entrega Individual — Prácticas 6, 7 y 8

**Integrante:** Antonio Giovanni García Carrasco  
**Rol en el equipo:** Integrante 1 (Normalización y Migraciones — Parte 1.1 a 1.3)  
**Grupo:** 3CV4 — Ingeniería en Sistemas Computacionales (ESCOM - IPN)

---

## Parte I. Tres consultas propias en Álgebra Relacional y SQL

Las siguientes consultas operan sobre el **esquema normalizado de 9 tablas** (`escuela`, `cliente`, `estudiante`, `docente_administrativo`, `categoria`, `producto`, `compra`, `detalle_compra`, `factura`) y no repiten las consultas generales del equipo.

---

### Consulta 1: Reunión Externa Izquierda ($\betha$), Selección ($\sigma$) y Proyección ($\pi$)

* **Pregunta del dominio:** ¿Qué productos de la categoría `'Electrónica y Componentes'` aún no han sido adquiridos en ninguna compra registrada, mostrando su identificador, nombre, precio de venta y stock disponible?
* **Qué demuestra:** El uso de la reunión externa izquierda (`left outer join`) para conservar todas las tuplas de `producto` de dicha categoría incluso cuando no tienen correspondencia en `detalle_compra` (`id_compra IS NULL`).

#### Expresión en Álgebra Relacional
$$\text{Elec} \leftarrow \sigma_{\text{Categoria.nombre} = \text{'Electrónica y Componentes'}}(\text{Producto} \bowtie_{\text{Producto.id\_categoria} = \text{Categoria.id\_categoria}} \text{Categoria})$$
$$\text{Resultado}_1 \leftarrow \pi_{\text{Elec.id\_producto},\; \text{Elec.nombre},\; \text{Elec.precio\_venta},\; \text{Elec.stock\_disponible}}\Big(\sigma_{\text{Detalle\_Compra.id\_compra} = \text{null}}\big(\text{Elec} \betha_{\text{Elec.id\_producto} = \text{Detalle\_Compra.id\_producto}} \text{Detalle\_Compra}\big)\Big)$$

#### Sintaxis RelaX
```text
Elec = sigma Categoria.nombre = 'Electrónica y Componentes' (
  Producto join Producto.id_categoria = Categoria.id_categoria Categoria
)

pi Elec.id_producto, Elec.nombre, Elec.precio_venta, Elec.stock_disponible (
  sigma Detalle_Compra.id_compra = null (
    Elec left outer join Elec.id_producto = Detalle_Compra.id_producto Detalle_Compra
  )
)
```

#### Consulta SQL Equivalente
```sql
SELECT
    p.id_producto,
    p.nombre,
    p.precio_venta,
    p.stock_disponible
FROM producto p
INNER JOIN categoria c
    ON p.id_categoria = c.id_categoria
LEFT JOIN detalle_compra dc
    ON p.id_producto = dc.id_producto
WHERE c.nombre = 'Electrónica y Componentes'
  AND dc.id_compra IS NULL
ORDER BY p.id_producto;
```

* **Resultado verificado en la base poblada:** Devuelve el producto `15` (`Multímetro digital básico DT-830B`, `$145.00`, stock `6`), ya que los productos `3` y `4` sí cuentan con ventas registradas.
* **Captura de RelaX:** `evidencias/giovanni_consulta1_relax.png` *(pegar captura al exportar el grupo)*.

---

### Consulta 2: División Relacional ($\div$)

* **Pregunta del dominio:** ¿Qué clientes (`id_cliente`, `nombre`) han comprado artículos pertenecientes a **todas** las categorías registradas en el catálogo de PoliMercado?
* **Qué demuestra:** La operación de división relacional ($\div$) para responder consultas universales (*«para todos»*), junto con su equivalencia exacta en operadores básicos ($\pi, \times, -$) y en SQL mediante doble negación (`NOT EXISTS`).

#### Expresión en Álgebra Relacional
$$\text{Compras\_Cat} \leftarrow \pi_{\text{Compra.id\_cliente},\; \text{Producto.id\_categoria}}\big(\text{Compra} \bowtie \text{Detalle\_Compra} \bowtie \text{Producto}\big)$$
$$\text{Todas\_Cat} \leftarrow \pi_{\text{id\_categoria}}(\text{Categoria})$$
$$\text{Clientes\_Full} \leftarrow \text{Compras\_Cat} \div \text{Todas\_Cat}$$
$$\text{Resultado}_2 \leftarrow \pi_{\text{Cliente.id\_cliente},\; \text{Cliente.nombre}}\big(\text{Cliente} \bowtie \text{Clientes\_Full}\big)$$

#### Equivalencia en operadores primitivos (RelaX)
```text
ComprasCat = pi Compra.id_cliente, Producto.id_categoria (
  (Compra join Compra.id_compra = Detalle_Compra.id_compra Detalle_Compra)
  join Detalle_Compra.id_producto = Producto.id_producto Producto
)

TodasCat = pi id_categoria (Categoria)

ClientesFull = (pi id_cliente (ComprasCat)) except (
  pi id_cliente (
    ((pi id_cliente (ComprasCat)) cross join TodasCat) except ComprasCat
  )
)

pi Cliente.id_cliente, Cliente.nombre (
  Cliente join Cliente.id_cliente = ClientesFull.id_cliente ClientesFull
)
```

#### Consulta SQL Equivalente
```sql
SELECT
    cl.id_cliente,
    cl.nombre
FROM cliente cl
WHERE NOT EXISTS (
    SELECT cat.id_categoria
    FROM categoria cat
    WHERE NOT EXISTS (
        SELECT 1
        FROM compra co
        INNER JOIN detalle_compra dc
            ON co.id_compra = dc.id_compra
        INNER JOIN producto p
            ON dc.id_producto = p.id_producto
        WHERE co.id_cliente = cl.id_cliente
          AND p.id_categoria = cat.id_categoria
    )
);
```

* **Resultado verificado en la base poblada:** Devuelve únicamente a la clienta `2` (`Mariana López Hernández`), quien adquirió artículos en las 6 categorías existentes a través de sus compras `1`, `13` y `14`.
* **Captura de RelaX:** `evidencias/giovanni_consulta2_relax.png` *(pegar captura al exportar el grupo)*.

---

### Consulta 3: Reunión Natural ($\bowtie$), Diferencia ($-$) y Agrupación con Agregación ($\gamma$)

* **Pregunta del dominio:** ¿Cuántas compras facturadas y qué monto total facturado acumula cada plantel educativo considerando exclusivamente a compradores que son **estudiantes** (excluyendo docentes y administrativos)?
* **Qué demuestra:** La combinación de diferencia de conjuntos para aislar el subtipo de cliente, reuniones entre cuatro tablas y agrupación con funciones de agregación (`COUNT`, `SUM`).

#### Expresión en Álgebra Relacional
$$\text{IDs\_Estudiantes} \leftarrow \pi_{\text{id\_cliente}}(\text{Cliente}) - \pi_{\text{id\_cliente}}(\text{Docente\_Administrativo})$$
$$\text{Facturas\_Est} \leftarrow \text{Escuela} \bowtie_{\text{Escuela.id\_escuela} = \text{Cliente.id\_escuela}} \text{Cliente} \bowtie \text{IDs\_Estudiantes} \bowtie \text{Compra} \bowtie \text{Factura}$$
$$\text{Resultado}_3 \leftarrow {}_{\text{Escuela.nombre}}\gamma_{\text{COUNT}(\text{Factura.folio\_fiscal}) \rightarrow \text{total\_facturas},\; \text{SUM}(\text{Compra.monto\_total}) \rightarrow \text{monto\_facturado}}(\text{Facturas\_Est})$$

#### Sintaxis RelaX
```text
IDsEstudiantes = (pi id_cliente (Cliente)) except (pi id_cliente (Docente_Administrativo))

FacturasEst = (
  (((Escuela join Escuela.id_escuela = Cliente.id_escuela Cliente)
    join Cliente.id_cliente = IDsEstudiantes.id_cliente IDsEstudiantes)
    join Cliente.id_cliente = Compra.id_cliente Compra)
    join Compra.id_compra = Factura.id_compra Factura
)

gamma Escuela.nombre; count(Factura.folio_fiscal)->total_facturas, sum(Compra.monto_total)->monto_facturado (
  FacturasEst
)
```

#### Consulta SQL Equivalente
```sql
SELECT
    e.nombre AS escuela,
    COUNT(f.folio_fiscal) AS total_facturas,
    SUM(co.monto_total) AS monto_facturado
FROM escuela e
INNER JOIN cliente cl
    ON e.id_escuela = cl.id_escuela
INNER JOIN estudiante est
    ON cl.id_cliente = est.id_cliente
INNER JOIN compra co
    ON cl.id_cliente = co.id_cliente
INNER JOIN factura f
    ON co.id_compra = f.id_compra
GROUP BY e.nombre
ORDER BY monto_facturado DESC;
```

* **Resultado verificado en la base poblada:** Agrupa las 10 facturas emitidas a estudiantes por escuela (`ESCOM`: 3 facturas / `$780.00`, `UPIITA`: 1 factura / `$390.00`, `ESIME Zacatenco`: 1 factura / `$320.00`, `ESIA Zacatenco`: 1 factura / `$225.00`, `ESFM`: 1 factura / `$200.00`, `ENCB Zacatenco`: 1 factura / `$170.00`, `UPIICSA`: 1 factura / `$135.00`, `ESCA Santo Tomás`: 1 factura / `$70.00`).
* **Captura de RelaX:** `evidencias/giovanni_consulta3_relax.png` *(pegar captura al exportar el grupo)*.

---

## Parte II. Explicación con mis propias palabras de una descomposición de la Parte 1

En el diseño original de `polimercado.sql`, la tabla `producto` guardaba la categoría directamente como una cadena de texto (`categoria VARCHAR(100)`) en cada fila publicada. Aunque funcionalmente cada producto tenía un identificador único (`id_producto`), mezclar los datos propios de la publicación con el nombre textual de su categoría generaba tres problemas prácticos claros en el sistema: primero, no podíamos dar de alta una categoría nueva en la plataforma si ningún estudiante había publicado un artículo en ella (anomalía de inserción); segundo, si queríamos corregir o estandarizar el nombre de una categoría teníamos que modificar decenas de registros en `producto` corriendo el riesgo de dejar variantes mal escritas (anomalía de actualización); y tercero, si se borraba el último producto de una categoría, esa categoría desaparecía por completo de nuestra base de datos (anomalía de borrado).

Para resolverlo en la migración `001_normalizacion.sql`, extraje el catálogo de categorías a su propia tabla `categoria(id_categoria, nombre)` y sustituí la columna de texto en `producto` por la llave foránea `id_categoria`. En lugar de recapturar los datos a mano, poble `categoria` directamente desde los registros existentes usando `INSERT INTO categoria (nombre) SELECT DISTINCT TRIM(categoria) FROM producto ...` y enlacé cada producto con su identificador correspondiente antes de eliminar la columna redundante. Con esta descomposición eliminamos la dependencia transitiva entre el producto y el nombre de su categoría, garantizamos que ambos conjuntos de tablas puedan reconstruirse sin generar filas falsas (*reunión sin pérdida*) gracias al atributo común `id_categoria` —que es llave primaria en `categoria`— y dejamos el esquema cumpliendo tanto **3FN** como **BCNF**.
