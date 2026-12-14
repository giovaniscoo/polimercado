# PoliMercado IPN — Versión Final SPA Normalizada

Aplicación web tipo **SPA (Single Page Application)** para las 26 unidades académicas de Nivel Superior del Instituto Politécnico Nacional (IPN), respaldada por un esquema relacional normalizado en **3FN / FNBC**.

## Archivos incluidos

- `index.html`: Portada institucional con buscador y directorio dinámico de las 26 escuelas del IPN.
- `escuela.html`: Plantilla SPA única que carga dinámicamente cualquier plantel (`escuela.html?escuela=ESCOM`, `UPIITA`, etc.) e integra los 4 módulos del modelo relacional:
  1. **Comprar (Catálogo + Carrito Multi-Producto)**: Compra directa o carrito con múltiples renglones (`COMPRA` + `DETALLE_COMPRA`) y contacto directo por WhatsApp.
  2. **Vender e Inventario**: Registro de comerciante/cliente con especialización **Disjunta (`d`) y Total (`t`)** (`ESTUDIANTE` vs. `DOCENTE_ADMINISTRATIVO`), publicación de artículos con margen (`precio_costo` y `precio_venta`) y control de stock.
  3. **Compras y Pedidos**: Consulta de transacciones, detalle por renglón, cambio de estado de pago (`Pendiente` → `Pagado`) y cancelación con devolución automática de inventario.
  4. **Facturación Fiscal (`FACTURA`)**: Emisión de facturas (`folio_fiscal` `VARCHAR(58)` y `rfc` `VARCHAR(15)`) en relación **1:1** exclusivamente para compras pagadas, con comprobante imprimible en PDF.
- `app.js`: Controlador ES Module conectado a Supabase con router SPA (`URLSearchParams` + `history.pushState`).
- `styles.css`: Hoja de estilos institucional IPN con soporte responsivo y reglas `@media print`.
- `polimercado.sql`: Script SQL completo con tablas, restricciones `CHECK`/`UNIQUE`, triggers de especialización disjunta y total, triggers de inventario/facturación, vistas y funciones RPC atómicas.
- `img/burritovendedor.jpg`: Logotipo institucional utilizado en la barra de navegación.

## Despliegue rápido

1. Abre el **SQL Editor** en tu proyecto de Supabase y ejecuta `polimercado.sql`.
2. Sirve esta carpeta con un servidor local (`npx serve .` o `python -m http.server 8000`) o súbela directamente a GitHub Pages.
