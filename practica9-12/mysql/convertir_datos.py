import csv
from pathlib import Path
from datetime import datetime, timezone

base = Path(__file__).resolve().parent

tablas = [
    "escuela",
    "categoria",
    "cliente",
    "estudiante",
    "docente_administrativo",
    "producto",
    "compra",
    "detalle_compra",
    "factura"
]

def convertir(valor, columna):
    if valor == r"\N":
        return "NULL"

    if columna == "es_global":
        return "1" if valor.lower() in ("t", "true", "1") else "0"

    if columna == "creado_en":
        fecha = datetime.fromisoformat(valor + ":00" if valor.endswith("+00") else valor)
        if fecha.tzinfo is not None:
            fecha = fecha.astimezone(timezone.utc)
        valor = fecha.strftime("%Y-%m-%d %H:%M:%S.%f")

    return "CONVERT(X'" + valor.encode("utf-8").hex() + "' USING utf8mb4)"

with open(base / "002_datos.sql", "w", encoding="utf-8") as salida:

    salida.write("USE polimercado_mysql;\n")
    salida.write("SET time_zone = '+00:00';\n")
    salida.write("START TRANSACTION;\n")

    for tabla in tablas:
        archivo = base / "datos" / f"{tabla}.csv"

        with open(archivo, encoding="utf-8", newline="") as entrada:
            lector = csv.DictReader(entrada)
            columnas = ", ".join(
                f"`{c}`" for c in lector.fieldnames
            )

            contador = 0

            for fila in lector:
                valores = ", ".join(
                    convertir(fila[c], c)
                    for c in lector.fieldnames
                )

                salida.write(
                    f"INSERT INTO `{tabla}` ({columnas}) "
                    f"VALUES ({valores});\n"
                )

                contador += 1

            print(f"{tabla}: {contador} registros")

    salida.write("COMMIT;\n")

print("Archivo 002_datos.sql generado correctamente.")
