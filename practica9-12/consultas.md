# Consultas SQL de PoliMercado

Gestor: PostgreSQL 16.

Resultados obtenidos mediante Docker.


## Q01. Que categorias tienen productos publicados?

**Tema:** Proyeccion y ordenamiento

### Consulta SQL

```sql
SELECT DISTINCT c.nombre
FROM categoria c
JOIN producto p ON p.id_categoria = c.id_categoria
ORDER BY c.nombre;
```

### Resultado real

```text
nombre           
---------------------------
 Accesorios y Merch IPN
 Asesorías Académicas
 Comida y Bebidas
 Electrónica y Componentes
 Libros y Apuntes
 Papelería y Dibujo
(6 rows)
```

**Filas devueltas:** 6.


## Q02. Como se ordenan los productos por precio y nombre?

**Tema:** Proyeccion y ordenamiento

### Consulta SQL

```sql
SELECT id_producto, nombre, precio_venta
FROM producto
ORDER BY precio_venta DESC, nombre ASC, id_producto;
```

### Resultado real

```text
id_producto |                   nombre                    | precio_venta 
-------------+---------------------------------------------+--------------
          18 | Sudadera universitaria guinda talla M       |       390.00
           5 | Cálculo de una Variable - Stewart 7a ed.    |       320.00
           4 | Kit Arduino Uno R3 compatible               |       280.00
          15 | Multímetro digital básico DT-830B           |       145.00
          10 | Asesoría 1h Programación en C y Estructuras |       120.00
           3 | Protoboard 830 puntos + cables jumper       |       110.00
           9 | Asesoría 1h Cálculo y Álgebra Lineal        |       100.00
           7 | Juego de escuadras profesionales sin bisel  |        95.00
          17 | Portaminas metálico 0.5 mm                  |        75.00
           8 | Block marquilla A4 30 hojas                 |        65.00
          12 | Lanyard porta credencial guinda ESCOM       |        55.00
          16 | Guía resuelta ETS Diseño Digital            |        50.00
           1 | Chilaquiles verdes con pollo                |        45.00
          11 | Pin metálico Burrito Blanco IPN             |        40.00
          13 | Sándwich integral de atún y panela          |        38.00
           6 | Formulario impreso Ecuaciones Diferenciales |        35.00
           2 | Café americano de olla 16 oz                |        25.00
          14 | Brownie casero de chocolate                 |        22.00
(18 rows)
```

**Filas devueltas:** 18.


## Q03. Que productos contienen la palabra Arduino?

**Tema:** Seleccion LIKE

### Consulta SQL

```sql
SELECT id_producto, nombre
FROM producto
WHERE nombre LIKE '%Arduino%';
```

### Resultado real

```text
id_producto |            nombre             
-------------+-------------------------------
           4 | Kit Arduino Uno R3 compatible
(1 row)
```

**Filas devueltas:** 1.


## Q04. Que productos cuestan entre 50 y 300 pesos?

**Tema:** Seleccion BETWEEN

### Consulta SQL

```sql
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta BETWEEN 50 AND 300
ORDER BY precio_venta;
```

### Resultado real

```text
nombre                    | precio_venta 
---------------------------------------------+--------------
 Guía resuelta ETS Diseño Digital            |        50.00
 Lanyard porta credencial guinda ESCOM       |        55.00
 Block marquilla A4 30 hojas                 |        65.00
 Portaminas metálico 0.5 mm                  |        75.00
 Juego de escuadras profesionales sin bisel  |        95.00
 Asesoría 1h Cálculo y Álgebra Lineal        |       100.00
 Protoboard 830 puntos + cables jumper       |       110.00
 Asesoría 1h Programación en C y Estructuras |       120.00
 Multímetro digital básico DT-830B           |       145.00
 Kit Arduino Uno R3 compatible               |       280.00
(10 rows)
```

**Filas devueltas:** 10.


## Q05. Que clientes pertenecen a ESCOM, ESFM o no tienen escuela?

**Tema:** Seleccion IN e IS NULL

### Consulta SQL

```sql
SELECT id_cliente, nombre, id_escuela
FROM cliente
WHERE id_escuela IN (8,9)
OR id_escuela IS NULL;
```

### Resultado real

```text
id_cliente |              nombre              | id_escuela 
------------+----------------------------------+------------
          1 | Antonio Giovanni García Carrasco |          8
          2 | Mariana López Hernández          |          8
          6 | Valeria Guadalupe Ortiz Vega     |          9
         10 | Daniela Monserrat Flores Reyes   |          8
         11 | Dr. Héctor Manuel Salinas Gómez  |          8
         19 | M. en C. Arturo Domínguez León   |          8
(6 rows)
```

**Filas devueltas:** 6.


## Q06. Cual es el inventario y precio promedio?

**Tema:** Funciones de agregacion

### Consulta SQL

```sql
SELECT COUNT(*) AS productos,
       SUM(stock_disponible) AS unidades,
       ROUND(AVG(precio_venta),2) AS precio_promedio
FROM producto;
```

### Resultado real

```text
productos | unidades | precio_promedio 
-----------+----------+-----------------
        18 |      229 |          111.67
(1 row)
```

**Filas devueltas:** 1.


## Q07. Cuales son los precios extremos y cuantas imagenes existen?

**Tema:** Agregacion y valores NULL

### Consulta SQL

```sql
SELECT MIN(precio_venta) AS minimo,
       MAX(precio_venta) AS maximo,
       COUNT(imagen_url) AS con_imagen,
       COUNT(*) - COUNT(imagen_url) AS sin_imagen
FROM producto;
```

### Resultado real

```text
minimo | maximo | con_imagen | sin_imagen 
--------+--------+------------+------------
  22.00 | 390.00 |         18 |          0
(1 row)
```

**Filas devueltas:** 1.


## Q08. Cuantos productos existen por categoria?

**Tema:** GROUP BY

### Consulta SQL

```sql
SELECT c.nombre, COUNT(p.id_producto) AS total
FROM categoria c
LEFT JOIN producto p ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nombre
ORDER BY total DESC, c.nombre;
```

### Resultado real

```text
nombre           | total 
---------------------------+-------
 Comida y Bebidas          |     4
 Accesorios y Merch IPN    |     3
 Electrónica y Componentes |     3
 Libros y Apuntes          |     3
 Papelería y Dibujo        |     3
 Asesorías Académicas      |     2
(6 rows)
```

**Filas devueltas:** 6.


## Q09. Que vendedores publicaron dos o mas productos?

**Tema:** GROUP BY y HAVING

### Consulta SQL

```sql
SELECT c.id_cliente, c.nombre,
       COUNT(p.id_producto) AS productos
FROM cliente c
JOIN producto p ON c.id_cliente = p.id_vendedor
GROUP BY c.id_cliente, c.nombre
HAVING COUNT(p.id_producto) >= 2
ORDER BY productos DESC;
```

### Resultado real

```text
id_cliente |              nombre              | productos 
------------+----------------------------------+-----------
          1 | Antonio Giovanni García Carrasco |         4
          5 | Diego Alejandro Mendoza Ruiz     |         3
          4 | Fernanda Sofía Torres Cruz       |         2
         10 | Daniela Monserrat Flores Reyes   |         2
          6 | Valeria Guadalupe Ortiz Vega     |         2
          7 | Jorge Luis Hernández Díaz        |         2
(6 rows)
```

**Filas devueltas:** 6.


## Q10. Que categorias tienen al menos dos productos de precio mayor o igual a 50?

**Tema:** WHERE y HAVING

### Consulta SQL

```sql
SELECT c.nombre, COUNT(*) AS productos
FROM producto p
JOIN categoria c ON p.id_categoria = c.id_categoria
WHERE p.precio_venta >= 50
GROUP BY c.id_categoria, c.nombre
HAVING COUNT(*) >= 2;
```

### Resultado real

```text
nombre           | productos 
---------------------------+-----------
 Electrónica y Componentes |         3
 Papelería y Dibujo        |         3
 Asesorías Académicas      |         2
 Accesorios y Merch IPN    |         2
 Libros y Apuntes          |         2
(5 rows)
```

**Filas devueltas:** 5.


## Q11. Quien vende cada producto?

**Tema:** INNER JOIN

### Consulta SQL

```sql
SELECT p.nombre AS producto,
       c.nombre AS vendedor
FROM producto p
INNER JOIN cliente c ON p.id_vendedor = c.id_cliente
ORDER BY p.id_producto;
```

### Resultado real

```text
producto                   |             vendedor             
---------------------------------------------+----------------------------------
 Chilaquiles verdes con pollo                | Antonio Giovanni García Carrasco
 Café americano de olla 16 oz                | Antonio Giovanni García Carrasco
 Protoboard 830 puntos + cables jumper       | Carlos Eduardo Ramírez Soto
 Kit Arduino Uno R3 compatible               | Fernanda Sofía Torres Cruz
 Cálculo de una Variable - Stewart 7a ed.    | Valeria Guadalupe Ortiz Vega
 Formulario impreso Ecuaciones Diferenciales | Antonio Giovanni García Carrasco
 Juego de escuadras profesionales sin bisel  | Diego Alejandro Mendoza Ruiz
 Block marquilla A4 30 hojas                 | Diego Alejandro Mendoza Ruiz
 Asesoría 1h Cálculo y Álgebra Lineal        | Valeria Guadalupe Ortiz Vega
 Asesoría 1h Programación en C y Estructuras | Antonio Giovanni García Carrasco
 Pin metálico Burrito Blanco IPN             | Jorge Luis Hernández Díaz
 Lanyard porta credencial guinda ESCOM       | Daniela Monserrat Flores Reyes
 Sándwich integral de atún y panela          | Ana Paola Castillo Morales
 Brownie casero de chocolate                 | Ricardo Iván Navarro Pérez
 Multímetro digital básico DT-830B           | Fernanda Sofía Torres Cruz
 Guía resuelta ETS Diseño Digital            | Daniela Monserrat Flores Reyes
 Portaminas metálico 0.5 mm                  | Diego Alejandro Mendoza Ruiz
 Sudadera universitaria guinda talla M       | Jorge Luis Hernández Díaz
(18 rows)
```

**Filas devueltas:** 18.


## Q12. Que clientes tienen o no compras?

**Tema:** LEFT JOIN

### Consulta SQL

```sql
SELECT c.nombre,
       co.id_compra,
       co.monto_total
FROM cliente c
LEFT JOIN compra co ON c.id_cliente = co.id_cliente
ORDER BY c.id_cliente, co.id_compra;
```

### Resultado real

```text
nombre              | id_compra | monto_total 
----------------------------------+-----------+-------------
 Antonio Giovanni García Carrasco |           |            
 Mariana López Hernández          |         1 |      115.00
 Mariana López Hernández          |        13 |      430.00
 Mariana López Hernández          |        14 |      235.00
 Carlos Eduardo Ramírez Soto      |         2 |      390.00
 Fernanda Sofía Torres Cruz       |         3 |      320.00
 Diego Alejandro Mendoza Ruiz     |         4 |      225.00
 Valeria Guadalupe Ortiz Vega     |         5 |      200.00
 Jorge Luis Hernández Díaz        |         6 |      135.00
 Ana Paola Castillo Morales       |         9 |      170.00
 Ricardo Iván Navarro Pérez       |        10 |       70.00
 Daniela Monserrat Flores Reyes   |        11 |       45.00
 Dr. Héctor Manuel Salinas Gómez  |         7 |      120.00
 M. en C. Laura Patricia Ríos Gil |         8 |      390.00
 Ing. Roberto Carlos Delgado Luna |        12 |       50.00
 Dra. Gabriela Jiménez Pacheco    |           |            
 Lic. Fernando Aguilar Vázquez    |           |            
 Mtro. Oscar Eduardo Campos Trejo |           |            
 Ing. Sofía Alejandra Bravo Núñez |           |            
 Lic. Claudia Verónica Mora Silva |           |            
 M. en C. Arturo Domínguez León   |           |            
 Dra. Beatriz Elena Acosta Ponce  |           |            
(22 rows)
```

**Filas devueltas:** 22.


## Q13. Que pares de clientes pertenecen a la misma escuela?

**Tema:** SELF JOIN

### Consulta SQL

```sql
SELECT a.nombre AS cliente_1,
       b.nombre AS cliente_2,
       a.id_escuela
FROM cliente a
JOIN cliente b ON a.id_escuela = b.id_escuela
AND a.id_cliente < b.id_cliente
ORDER BY a.id_escuela, a.id_cliente, b.id_cliente;
```

### Resultado real

```text
cliente_1             |            cliente_2             | id_escuela 
----------------------------------+----------------------------------+------------
 Fernanda Sofía Torres Cruz       | Ing. Roberto Carlos Delgado Luna |          1
 Antonio Giovanni García Carrasco | Mariana López Hernández          |          8
 Antonio Giovanni García Carrasco | Daniela Monserrat Flores Reyes   |          8
 Antonio Giovanni García Carrasco | Dr. Héctor Manuel Salinas Gómez  |          8
 Antonio Giovanni García Carrasco | M. en C. Arturo Domínguez León   |          8
 Mariana López Hernández          | Daniela Monserrat Flores Reyes   |          8
 Mariana López Hernández          | Dr. Héctor Manuel Salinas Gómez  |          8
 Mariana López Hernández          | M. en C. Arturo Domínguez León   |          8
 Daniela Monserrat Flores Reyes   | Dr. Héctor Manuel Salinas Gómez  |          8
 Daniela Monserrat Flores Reyes   | M. en C. Arturo Domínguez León   |          8
 Dr. Héctor Manuel Salinas Gómez  | M. en C. Arturo Domínguez León   |          8
 Carlos Eduardo Ramírez Soto      | M. en C. Laura Patricia Ríos Gil |         12
 Ana Paola Castillo Morales       | Dra. Gabriela Jiménez Pacheco    |         14
 Ricardo Iván Navarro Pérez       | Lic. Fernando Aguilar Vázquez    |         22
(14 rows)
```

**Filas devueltas:** 14.


## Q14. Que productos adquirio cada comprador?

**Tema:** JOIN de cuatro tablas

### Consulta SQL

```sql
SELECT co.id_compra,
       c.nombre AS comprador,
       p.nombre AS producto,
       d.cantidad,
       d.precio_unitario
FROM compra co
JOIN cliente c ON co.id_cliente = c.id_cliente
JOIN detalle_compra d ON co.id_compra = d.id_compra
JOIN producto p ON d.id_producto = p.id_producto
ORDER BY co.id_compra, d.num_renglon;
```

### Resultado real

```text
id_compra |            comprador             |                  producto                   | cantidad | precio_unitario 
-----------+----------------------------------+---------------------------------------------+----------+-----------------
         1 | Mariana López Hernández          | Chilaquiles verdes con pollo                |        2 |           45.00
         1 | Mariana López Hernández          | Café americano de olla 16 oz                |        1 |           25.00
         2 | Carlos Eduardo Ramírez Soto      | Protoboard 830 puntos + cables jumper       |        1 |          110.00
         2 | Carlos Eduardo Ramírez Soto      | Kit Arduino Uno R3 compatible               |        1 |          280.00
         3 | Fernanda Sofía Torres Cruz       | Cálculo de una Variable - Stewart 7a ed.    |        1 |          320.00
         4 | Diego Alejandro Mendoza Ruiz     | Juego de escuadras profesionales sin bisel  |        1 |           95.00
         4 | Diego Alejandro Mendoza Ruiz     | Block marquilla A4 30 hojas                 |        2 |           65.00
         5 | Valeria Guadalupe Ortiz Vega     | Asesoría 1h Cálculo y Álgebra Lineal        |        2 |          100.00
         6 | Jorge Luis Hernández Díaz        | Pin metálico Burrito Blanco IPN             |        2 |           40.00
         6 | Jorge Luis Hernández Díaz        | Lanyard porta credencial guinda ESCOM       |        1 |           55.00
         7 | Dr. Héctor Manuel Salinas Gómez  | Sándwich integral de atún y panela          |        2 |           38.00
         7 | Dr. Héctor Manuel Salinas Gómez  | Brownie casero de chocolate                 |        2 |           22.00
         8 | M. en C. Laura Patricia Ríos Gil | Sudadera universitaria guinda talla M       |        1 |          390.00
         9 | Ana Paola Castillo Morales       | Asesoría 1h Programación en C y Estructuras |        1 |          120.00
         9 | Ana Paola Castillo Morales       | Guía resuelta ETS Diseño Digital            |        1 |           50.00
        10 | Ricardo Iván Navarro Pérez       | Formulario impreso Ecuaciones Diferenciales |        2 |           35.00
        11 | Daniela Monserrat Flores Reyes   | Chilaquiles verdes con pollo                |        1 |           45.00
        12 | Ing. Roberto Carlos Delgado Luna | Café americano de olla 16 oz                |        2 |           25.00
        13 | Mariana López Hernández          | Protoboard 830 puntos + cables jumper       |        1 |          110.00
        13 | Mariana López Hernández          | Cálculo de una Variable - Stewart 7a ed.    |        1 |          320.00
        14 | Mariana López Hernández          | Juego de escuadras profesionales sin bisel  |        1 |           95.00
        14 | Mariana López Hernández          | Asesoría 1h Cálculo y Álgebra Lineal        |        1 |          100.00
        14 | Mariana López Hernández          | Pin metálico Burrito Blanco IPN             |        1 |           40.00
(23 rows)
```

**Filas devueltas:** 23.


## Q15. Que clientes compran o venden productos?

**Tema:** UNION

### Consulta SQL

```sql
SELECT id_cliente
FROM compra
UNION
SELECT id_vendedor
FROM producto
ORDER BY 1;
```

### Resultado real

```text
id_cliente 
------------
          1
          2
          3
          4
          5
          6
          7
          8
          9
         10
         11
         12
         13
(13 rows)
```

**Filas devueltas:** 13.


## Q16. Que clientes venden pero nunca han comprado?

**Tema:** EXCEPT

### Consulta SQL

```sql
SELECT id_vendedor
FROM producto
EXCEPT
SELECT id_cliente
FROM compra
ORDER BY 1;
```

### Resultado real

```text
id_vendedor 
-------------
           1
(1 row)
```

**Filas devueltas:** 1.


## Q17. Que clientes han realizado compras?

**Tema:** Subconsulta IN

### Consulta SQL

```sql
SELECT id_cliente, nombre
FROM cliente
WHERE id_cliente IN (
    SELECT id_cliente FROM compra
)
ORDER BY id_cliente;
```

### Resultado real

```text
id_cliente |              nombre              
------------+----------------------------------
          2 | Mariana López Hernández
          3 | Carlos Eduardo Ramírez Soto
          4 | Fernanda Sofía Torres Cruz
          5 | Diego Alejandro Mendoza Ruiz
          6 | Valeria Guadalupe Ortiz Vega
          7 | Jorge Luis Hernández Díaz
          8 | Ana Paola Castillo Morales
          9 | Ricardo Iván Navarro Pérez
         10 | Daniela Monserrat Flores Reyes
         11 | Dr. Héctor Manuel Salinas Gómez
         12 | M. en C. Laura Patricia Ríos Gil
         13 | Ing. Roberto Carlos Delgado Luna
(12 rows)
```

**Filas devueltas:** 12.


## Q18. Que productos cuestan mas que el promedio?

**Tema:** Subconsulta escalar

### Consulta SQL

```sql
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta > (
    SELECT AVG(precio_venta) FROM producto
)
ORDER BY precio_venta DESC;
```

### Resultado real

```text
nombre                    | precio_venta 
---------------------------------------------+--------------
 Sudadera universitaria guinda talla M       |       390.00
 Cálculo de una Variable - Stewart 7a ed.    |       320.00
 Kit Arduino Uno R3 compatible               |       280.00
 Multímetro digital básico DT-830B           |       145.00
 Asesoría 1h Programación en C y Estructuras |       120.00
(5 rows)
```

**Filas devueltas:** 5.


## Q19. Que productos cuestan al menos tanto como todos los productos de categoria 1?

**Tema:** Subconsulta ALL

### Consulta SQL

```sql
SELECT nombre, precio_venta
FROM producto
WHERE precio_venta >= ALL (
    SELECT precio_venta
    FROM producto
    WHERE id_categoria = 1
)
ORDER BY precio_venta DESC;
```

### Resultado real

```text
nombre                 | precio_venta 
---------------------------------------+--------------
 Sudadera universitaria guinda talla M |       390.00
(1 row)
```

**Filas devueltas:** 1.


## Q20. Cual es el promedio de ventas registradas por comprador?

**Tema:** Subconsulta FROM

### Consulta SQL

```sql
SELECT ROUND(AVG(total),2) AS promedio_por_comprador
FROM (
    SELECT id_cliente, SUM(monto_total) AS total
    FROM compra
    GROUP BY id_cliente
) AS resumen;
```

### Resultado real

```text
promedio_por_comprador 
------------------------
                 241.25
(1 row)
```

**Filas devueltas:** 1.


## Q21. Que vendedores tienen inventario superior a cinco unidades?

**Tema:** Subconsulta FROM

### Consulta SQL

```sql
SELECT c.nombre, resumen.unidades
FROM (
    SELECT id_vendedor,
           SUM(stock_disponible) AS unidades
    FROM producto
    GROUP BY id_vendedor
) AS resumen
JOIN cliente c ON c.id_cliente = resumen.id_vendedor
WHERE resumen.unidades > 5;
```

### Resultado real

```text
nombre              | unidades 
----------------------------------+----------
 Antonio Giovanni García Carrasco |       68
 Carlos Eduardo Ramírez Soto      |        8
 Fernanda Sofía Torres Cruz       |       11
 Diego Alejandro Mendoza Ruiz     |       31
 Valeria Guadalupe Ortiz Vega     |       13
 Jorge Luis Hernández Díaz        |       34
 Ana Paola Castillo Morales       |       12
 Ricardo Iván Navarro Pérez       |       20
 Daniela Monserrat Flores Reyes   |       32
(9 rows)
```

**Filas devueltas:** 9.


## Q22. Que clientes tienen productos publicados?

**Tema:** EXISTS correlacionado

### Consulta SQL

```sql
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE EXISTS (
    SELECT 1
    FROM producto p
    WHERE p.id_vendedor = c.id_cliente
);
```

### Resultado real

```text
id_cliente |              nombre              
------------+----------------------------------
          1 | Antonio Giovanni García Carrasco
          3 | Carlos Eduardo Ramírez Soto
          4 | Fernanda Sofía Torres Cruz
          5 | Diego Alejandro Mendoza Ruiz
          6 | Valeria Guadalupe Ortiz Vega
          7 | Jorge Luis Hernández Díaz
          8 | Ana Paola Castillo Morales
          9 | Ricardo Iván Navarro Pérez
         10 | Daniela Monserrat Flores Reyes
(9 rows)
```

**Filas devueltas:** 9.


## Q23. Que clientes nunca han comprado?

**Tema:** NOT EXISTS correlacionado

### Consulta SQL

```sql
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM compra co
    WHERE co.id_cliente = c.id_cliente
);
```

### Resultado real

```text
id_cliente |              nombre              
------------+----------------------------------
         20 | Dra. Beatriz Elena Acosta Ponce
         17 | Ing. Sofía Alejandra Bravo Núñez
         18 | Lic. Claudia Verónica Mora Silva
         15 | Lic. Fernando Aguilar Vázquez
         19 | M. en C. Arturo Domínguez León
         16 | Mtro. Oscar Eduardo Campos Trejo
          1 | Antonio Giovanni García Carrasco
         14 | Dra. Gabriela Jiménez Pacheco
(8 rows)
```

**Filas devueltas:** 8.


## Q24. Que vendedores tienen productos en todas las categorias?

**Tema:** Cuantificacion universal

### Consulta SQL

```sql
SELECT c.id_cliente, c.nombre
FROM cliente c
WHERE EXISTS (SELECT 1 FROM categoria)
AND NOT EXISTS (
    SELECT 1
    FROM categoria cat
    WHERE NOT EXISTS (
        SELECT 1
        FROM producto p
        WHERE p.id_vendedor = c.id_cliente
        AND p.id_categoria = cat.id_categoria
    )
);
```

### Resultado real

```text
id_cliente | nombre 
------------+--------
(0 rows)
```

**Filas devueltas:** 0.


## Q25. Cual es el valor de inventario por categoria?

**Tema:** CTE WITH

### Consulta SQL

```sql
WITH inventario AS (
    SELECT id_categoria,
           SUM(precio_venta * stock_disponible) AS valor
    FROM producto
    GROUP BY id_categoria
)
SELECT c.nombre, i.valor
FROM inventario i
JOIN categoria c ON c.id_categoria = i.id_categoria
ORDER BY i.valor DESC;
```

### Resultado real

```text
nombre           |  valor  
---------------------------+---------
 Accesorios y Merch IPN    | 3750.00
 Electrónica y Componentes | 3150.00
 Libros y Apuntes          | 2535.00
 Papelería y Dibujo        | 2405.00
 Comida y Bebidas          | 2071.00
 Asesorías Académicas      | 1960.00
(6 rows)
```

**Filas devueltas:** 6.


## Q26. Cual es la clasificacion de productos por precio dentro de cada categoria?

**Tema:** Ventana DENSE_RANK

### Consulta SQL

```sql
SELECT id_categoria, nombre, precio_venta,
       DENSE_RANK() OVER (
           PARTITION BY id_categoria
           ORDER BY precio_venta DESC
       ) AS posicion
FROM producto
ORDER BY id_categoria, posicion, nombre;
```

### Resultado real

```text
id_categoria |                   nombre                    | precio_venta | posicion 
--------------+---------------------------------------------+--------------+----------
            1 | Sudadera universitaria guinda talla M       |       390.00 |        1
            1 | Lanyard porta credencial guinda ESCOM       |        55.00 |        2
            1 | Pin metálico Burrito Blanco IPN             |        40.00 |        3
            2 | Asesoría 1h Programación en C y Estructuras |       120.00 |        1
            2 | Asesoría 1h Cálculo y Álgebra Lineal        |       100.00 |        2
            3 | Chilaquiles verdes con pollo                |        45.00 |        1
            3 | Sándwich integral de atún y panela          |        38.00 |        2
            3 | Café americano de olla 16 oz                |        25.00 |        3
            3 | Brownie casero de chocolate                 |        22.00 |        4
            4 | Kit Arduino Uno R3 compatible               |       280.00 |        1
            4 | Multímetro digital básico DT-830B           |       145.00 |        2
            4 | Protoboard 830 puntos + cables jumper       |       110.00 |        3
            5 | Cálculo de una Variable - Stewart 7a ed.    |       320.00 |        1
            5 | Guía resuelta ETS Diseño Digital            |        50.00 |        2
            5 | Formulario impreso Ecuaciones Diferenciales |        35.00 |        3
            6 | Juego de escuadras profesionales sin bisel  |        95.00 |        1
            6 | Portaminas metálico 0.5 mm                  |        75.00 |        2
            6 | Block marquilla A4 30 hojas                 |        65.00 |        3
(18 rows)
```

**Filas devueltas:** 18.


## Q27. Cual es el monto acumulado de compras registradas?

**Tema:** Ventana SUM

### Consulta SQL

```sql
SELECT id_compra, fecha_hora, monto_total,
       SUM(monto_total) OVER (
           ORDER BY fecha_hora, id_compra
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS acumulado
FROM compra
ORDER BY fecha_hora, id_compra;
```

### Resultado real

```text
id_compra |     fecha_hora      | monto_total | acumulado 
-----------+---------------------+-------------+-----------
         1 | 2026-10-05 09:15:00 |      115.00 |    115.00
         2 | 2026-10-06 11:30:00 |      390.00 |    505.00
         3 | 2026-10-08 13:45:00 |      320.00 |    825.00
         4 | 2026-10-10 10:20:00 |      225.00 |   1050.00
         5 | 2026-10-12 15:00:00 |      200.00 |   1250.00
         6 | 2026-10-14 12:10:00 |      135.00 |   1385.00
         7 | 2026-10-15 14:05:00 |      120.00 |   1505.00
         8 | 2026-10-18 16:40:00 |      390.00 |   1895.00
         9 | 2026-10-20 11:00:00 |      170.00 |   2065.00
        10 | 2026-10-22 09:50:00 |       70.00 |   2135.00
        11 | 2026-10-25 13:15:00 |       45.00 |   2180.00
        12 | 2026-10-27 08:45:00 |       50.00 |   2230.00
        13 | 2026-11-02 10:10:00 |      430.00 |   2660.00
        14 | 2026-11-04 14:30:00 |      235.00 |   2895.00
(14 rows)
```

**Filas devueltas:** 14.


## Verificacion

- Q06: 18 productos y 229 unidades.
- Q08: la suma de productos por categoria es 18.
- Q11: INNER JOIN devuelve productos con vendedor relacionado.
- Q12: LEFT JOIN conserva clientes sin compras.
- Q14: se obtienen los 23 detalles de compra.
- Q17 y Q23: 12 compradores y 8 clientes sin compras.
- Q22: existen 9 vendedores.
- Q24: ningun vendedor cubre todas las categorias.
- Q27: el importe acumulado final es 2895.00.

WHERE filtra filas antes de agrupar.
HAVING filtra los grupos despues de la agregacion.
