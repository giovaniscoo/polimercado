import os
from datetime import date, datetime
from decimal import Decimal
import psycopg2


def formatear_valor(val):
    if val is None:
        return "null"
    if isinstance(val, bool):
        return "1" if val else "0"
    if isinstance(val, (int, float, Decimal)):
        return str(val)
    if isinstance(val, (datetime, date)):
        return f"'{val.isoformat()}'"
    texto = str(val).replace("'", "''").replace("\n", " ").replace("\r", " ")
    return f"'{texto}'"


def escribir_tabla(archivo, nombre_tabla, columnas_tipos, filas):
    encabezado = ", ".join(f"{col}:{tipo}" for col, tipo in columnas_tipos)
    archivo.write(f"{nombre_tabla} = {{\n")
    archivo.write(f"  {encabezado}\n")
    for fila in filas:
        valores = ", ".join(formatear_valor(v) for v in fila)
        archivo.write(f"  {valores}\n")
    archivo.write("}\n\n")


def main():
    conn = psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("POSTGRES_DB", "polimercado_db"),
        user=os.getenv("POSTGRES_USER", "polimercado_user"),
        password=os.getenv("POSTGRES_PASSWORD", "polimercado_test_pass"),
    )
    cur = conn.cursor()
    limite = 25

    # 1. Escuela
    cur.execute(
        "SELECT id_escuela, nombre FROM escuela ORDER BY id_escuela LIMIT %s;",
        (limite,),
    )
    escuelas = cur.fetchall()
    ids_escuela = [r[0] for r in escuelas] or [-1]

    # 2. Categoria (tabla extraida en normalizacion)
    cur.execute(
        "SELECT id_categoria, nombre FROM categoria ORDER BY id_categoria LIMIT %s;",
        (limite,),
    )
    categorias = cur.fetchall()
    ids_categoria = [r[0] for r in categorias] or [-1]

    # 3. Cliente (respetando id_escuela)
    cur.execute(
        """
        SELECT id_cliente, nombre, telefono_whatsapp, id_escuela
        FROM cliente
        WHERE id_escuela IS NULL OR id_escuela = ANY(%s)
        ORDER BY id_cliente LIMIT %s;
        """,
        (ids_escuela, limite),
    )
    clientes = cur.fetchall()
    ids_cliente = [r[0] for r in clientes] or [-1]

    # 4. Estudiante (subtipo de cliente)
    cur.execute(
        """
        SELECT id_cliente, boleta, carrera
        FROM estudiante
        WHERE id_cliente = ANY(%s)
        ORDER BY id_cliente LIMIT %s;
        """,
        (ids_cliente, limite),
    )
    estudiantes = cur.fetchall()

    # 5. Docente / Administrativo (subtipo de cliente)
    cur.execute(
        """
        SELECT id_cliente, num_empleado, departamento
        FROM docente_administrativo
        WHERE id_cliente = ANY(%s)
        ORDER BY id_cliente LIMIT %s;
        """,
        (ids_cliente, limite),
    )
    docentes = cur.fetchall()

    # 6. Producto (respetando vendedor, escuela y categoria)
    cur.execute(
        """
        SELECT id_producto, id_vendedor, id_escuela, id_categoria, nombre,
               precio_costo, precio_venta, stock_disponible, es_global,
               imagen_url, creado_en
        FROM producto
        WHERE id_vendedor = ANY(%s)
          AND id_escuela = ANY(%s)
          AND id_categoria = ANY(%s)
        ORDER BY id_producto LIMIT %s;
        """,
        (ids_cliente, ids_escuela, ids_categoria, limite),
    )
    productos = cur.fetchall()
    ids_producto = [r[0] for r in productos] or [-1]

    # 7. Compra (respetando id_cliente)
    cur.execute(
        """
        SELECT id_compra, fecha_hora, monto_total, estado_pago, metodo_pago, id_cliente
        FROM compra
        WHERE id_cliente = ANY(%s)
        ORDER BY id_compra LIMIT %s;
        """,
        (ids_cliente, limite),
    )
    compras = cur.fetchall()
    ids_compra = [r[0] for r in compras] or [-1]

    # 8. Detalle de compra (respetando id_compra e id_producto)
    cur.execute(
        """
        SELECT id_compra, num_renglon, id_producto, cantidad, precio_unitario
        FROM detalle_compra
        WHERE id_compra = ANY(%s) AND id_producto = ANY(%s)
        ORDER BY id_compra, num_renglon LIMIT %s;
        """,
        (ids_compra, ids_producto, limite),
    )
    detalles = cur.fetchall()

    # 9. Factura (respetando id_compra)
    cur.execute(
        """
        SELECT folio_fiscal, rfc, id_compra
        FROM factura
        WHERE id_compra = ANY(%s)
        ORDER BY folio_fiscal LIMIT %s;
        """,
        (ids_compra, limite),
    )
    facturas = cur.fetchall()

    ruta_salida = os.path.join(os.path.dirname(__file__), "grupo.txt")
    with open(ruta_salida, "w", encoding="utf-8") as f:
        f.write("group: PoliMercado_Normalizado\n\n")
        escribir_tabla(f, "escuela", [("id_escuela", "number"), ("nombre", "string")], escuelas)
        escribir_tabla(f, "categoria", [("id_categoria", "number"), ("nombre", "string")], categorias)
        escribir_tabla(
            f,
            "cliente",
            [
                ("id_cliente", "number"),
                ("nombre", "string"),
                ("telefono_whatsapp", "string"),
                ("id_escuela", "number"),
            ],
            clientes,
        )
        escribir_tabla(
            f,
            "estudiante",
            [("id_cliente", "number"), ("boleta", "string"), ("carrera", "string")],
            estudiantes,
        )
        escribir_tabla(
            f,
            "docente_administrativo",
            [("id_cliente", "number"), ("num_empleado", "string"), ("departamento", "string")],
            docentes,
        )
        escribir_tabla(
            f,
            "producto",
            [
                ("id_producto", "number"),
                ("id_vendedor", "number"),
                ("id_escuela", "number"),
                ("id_categoria", "number"),
                ("nombre", "string"),
                ("precio_costo", "number"),
                ("precio_venta", "number"),
                ("stock_disponible", "number"),
                ("es_global", "number"),
                ("imagen_url", "string"),
                ("creado_en", "string"),
            ],
            productos,
        )
        escribir_tabla(
            f,
            "compra",
            [
                ("id_compra", "number"),
                ("fecha_hora", "string"),
                ("monto_total", "number"),
                ("estado_pago", "string"),
                ("metodo_pago", "string"),
                ("id_cliente", "number"),
            ],
            compras,
        )
        escribir_tabla(
            f,
            "detalle_compra",
            [
                ("id_compra", "number"),
                ("num_renglon", "number"),
                ("id_producto", "number"),
                ("cantidad", "number"),
                ("precio_unitario", "number"),
            ],
            detalles,
        )
        escribir_tabla(
            f,
            "factura",
            [("folio_fiscal", "string"), ("rfc", "string"), ("id_compra", "number")],
            facturas,
        )

    cur.close()
    conn.close()
    print(f"Archivo generado correctamente en: {ruta_salida}")


if __name__ == "__main__":
    main()