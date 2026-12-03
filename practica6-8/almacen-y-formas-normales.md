# Análisis de Almacén de Datos y Formas Normales (Proyecto Asignado)

## 1. Identificación del Almacén Asignado
* **Proyecto:** Seismic Data Geosciences (`Seismic_Data_Geosciences`)
* **Motor:** SQLite embebido en WebAssembly (287,936 registros sísmicos consolidados de 4 catálogos).
* **Tablas principales:** `records` (tabla de hechos/eventos sísmicos), `catalogs` (dimensión de catálogos de origen) y `exact_membership` (tabla puente de duplicados exactos).

---

## 2. Evaluación de Formas Normales y Dependencias Transitivas

| Tabla / Dimensión | Forma Normal actual | Dependencia transitiva conservada | Ventaja analítica al conservarla |
| :--- | :--- | :--- | :--- |
| **`records`** | **2FN** (desnormalizada respecto a 3FN) | `record_key -> catalogue_id -> provider` e `identifier_kind` (replicados desde `catalogs`); además de `latitude, longitude -> country_id, admin1_id, place`. | Permite filtrar eventos por país (`country_id`), estado (`admin1_id`) o agencia distribuidora (`provider`) con una sola exploración secuencial sobre la tabla principal, evitando un `INNER JOIN` costoso contra `catalogs` o polígonos geográficos en cada consulta visual del mapa. |
| **`catalogs`** | **3FN / BCNF** | Ninguna dependencia transitiva interna (`catalogue_id` es clave primaria simple y determina a `label`, `provider`, `snapshot`, `source_hash` y `manifest_hash`). | Centraliza los metadatos de auditoría y hashes SHA-256 de cada paquete sin duplicar cadenas largas de texto en las casi 288,000 filas de `records`. |
| **`exact_membership`** | **2FN** | `member_key -> catalogue_id` (atributo ya determinado por la clave del registro miembro en `records`). | Agrupa directamente las pertenencias por catálogo sin tener que unir contra `records` cuando únicamente se desea contabilizar cuántos duplicados aportó cada agencia. |

---

## 3. Conclusión: Cuándo conviene desnormalizar y qué vigilar

En sistemas analíticos o de consulta histórica de solo lectura (*OLAP* / almacenes de datos científicos), **conviene desnormalizar** cuando las consultas de lectura masiva superan ampliamente a las operaciones de escritura y los `JOIN` entre tablas de cientos de miles de filas degradan el tiempo de respuesta interactivo. Sin embargo, al romper la Tercera Forma Normal se debe vigilar estrictamente la **integridad y consistencia de actualización** (anomalías de modificación): si cambia el nombre de una agencia o la delimitación política de una región, es obligatorio ejecutar un proceso controlado de recarga o actualización en lote sobre todas las filas redundantes para evitar datos contradictorios.
