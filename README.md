# PoliMercado — Proyecto Integrado de Bases de Datos (Segundo Parcial)

Aplicación web para la publicación y consulta de productos y servicios dentro de la comunidad estudiantil y laboral del Instituto Politécnico Nacional (IPN).

---

## 1. Proyecto Propio (`PoliMercado`)

* **Aplicación web publicada (GitHub Pages):** [https://giovaniscoo.github.io/polimercado/](https://giovaniscoo.github.io/polimercado/)
* **Esquema y scripts de base de datos:** [`polimercado.sql`](./polimercado.sql)
* **Evidencia de registro web y verificación en BD:** [`evidencia_registro.md`](./evidencia_registro.md)
* **Práctica integrada 6, 7 y 8:**
  * Normalización hasta 3FN y comprobación de FNBC: [`normalizacion.md`](./normalizacion.md)
  * Ejercicios de Álgebra Relacional y comparativa RelaX vs. SQL: [`algebra.md`](./algebra.md)
  * Definición de grupo y dataset para RelaX: [`relax_polimercado.txt`](./relax_polimercado.txt)

### Instrucciones para ejecutar localmente

1. Clonar este repositorio:
   ```bash
   git clone https://github.com/giovaniscoo/polimercado.git
   cd polimercado
   ```
2. Ejecutar el script [`polimercado.sql`](./polimercado.sql) en el gestor de base de datos (PostgreSQL / Supabase) para crear las tablas, restricciones de integridad y datos iniciales.
3. Verificar que las credenciales públicas de conexión en `app.js` apunten a la instancia activa de la API/backend (las claves privadas y políticas RLS se administran del lado del servidor).
4. Abrir `index.html` mediante un servidor local (por ejemplo, extensión *Live Server* en VS Code o `python -m http.server 8000`) y navegar a `http://localhost:8000`.

---

## 2. Proyecto Asignado (`Seismic_Data_Geosciences` — Sismos)

* **Repositorio Fork:** [https://github.com/emoctezumap/Seismic_Data_Geosciences](https://github.com/emoctezumap/Seismic_Data_Geosciences)
* **Versión estática publicada (GitHub Pages):** [https://emoctezumap.github.io/Seismic_Data_Geosciences/system/dist/](https://emoctezumap.github.io/Seismic_Data_Geosciences/system/dist/)
* **Carpeta de evidencias del Segundo Parcial:** [https://github.com/emoctezumap/Seismic_Data_Geosciences/tree/main/segundo_parcial](https://github.com/emoctezumap/Seismic_Data_Geosciences/tree/main/segundo_parcial)
* **Consultas en Álgebra Relacional, árboles de operadores y SQL:** [`consultas_sismos.md`](https://github.com/emoctezumap/Seismic_Data_Geosciences/blob/main/segundo_parcial/consultas_sismos.md)

### Instrucciones de montaje local (Proyecto Asignado)

1. Clonar el fork del equipo:
   ```bash
   git clone https://github.com/emoctezumap/Seismic_Data_Geosciences.git
   cd Seismic_Data_Geosciences
   ```
2. Servir el directorio `system/dist/` con un servidor estático local (`npx serve system/dist` o `python -m http.server 8080` dentro de `system/dist`).
3. Abrir el navegador en `http://localhost:8080` para interactuar con el visor y la consola SQLite integrada en el cliente.

---

## 3. Artículo Científico y Exposición

* **Referencia en formato APA 7:**
  Hurtado-Avilés, G., et al. (2026). *Seismic Data Geosciences: Relational and analytical modeling of seismic activity records* (Manuscrito R3). Repositorio institucional GitHub. [https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf)
* **Resumen del manuscrito y propuestas de mejora:** Disponibles en [`segundo_parcial/README.md`](https://github.com/emoctezumap/Seismic_Data_Geosciences/tree/main/segundo_parcial).
* **Presentación utilizada en clase:** [Enlace a presentación en Canva](https://canva.link/4jzutdh50q3t3wl)

### Aportaciones por integrante

| Integrante | Aportaciones principales |
| :--- | :--- |
| **Giovanni García** | Desarrollo frontend y despliegue en GitHub Pages de `PoliMercado`, conexión y persistencia multi-dispositivo con la base de datos, prueba de registro web + verificación `SELECT`, documentación de normalización (`normalizacion.md`), ejercicios de álgebra relacional y RelaX (`algebra.md`, `relax_polimercado.txt`), y formulación de las 3 consultas en álgebra relacional y árboles de operadores del proyecto asignado (`consultas_sismos.md`). |
| **Emiliano Moctezuma** | Creación y despliegue del fork `Seismic_Data_Geosciences` en GitHub Pages, montaje local y documentación de incidencias, ejecución SQL de las 3 consultas del proyecto asignado y explicación de arquitectura de envío de datos web-BD de `PoliMercado`. |
| **Yair** | Actualización del modelo relacional e integridad referencial de `PoliMercado`, incorporación del identificador institucional (`numero_boleta_empleado`), lectura y síntesis del manuscrito R3 de sismos en APA 7 y redacción de las dos propuestas de mejora. |