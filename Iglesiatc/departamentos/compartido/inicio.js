
"use strict";

(() => {

    async function cargarInicio() {

        const churchList =
            document.querySelector("#church-list");

        const visitList =
            document.querySelector("#visit-list");

        const memberList =
            document.querySelector("#member-list");

        churchList.textContent = "Cargando iglesias...";
        visitList.textContent = "Cargando visitas...";
        memberList.textContent = "Cargando integrantes...";

        function crearElemento(tipo, clase, texto) {

            const elemento = document.createElement(tipo);

            elemento.className = clase;
            elemento.textContent = texto;

            return elemento;

        }

        function comprobar(resultado) {

            if (resultado.error) {
                throw resultado.error;
            }

            return resultado.data;

        }

        try {

            // Identificar el departamento por su carpeta.

            const ruta = window.location.pathname
                .split("/")
                .filter(Boolean);

            const posicion = ruta.lastIndexOf("departamentos");

            if (posicion === -1 || !ruta[posicion + 1]) {
                throw new Error("Departamento no identificado.");
            }

            const slug = ruta[posicion + 1];

            // Consultar el departamento en Supabase.

            const departamento = comprobar(
                await supabaseClient
                    .from("departamentos")
                    .select("id,nombre,slug")
                    .eq("slug", slug)
                    .eq("activo", true)
                    .single()
            );

            const departamentoId = departamento.id;

            // Cargar información independiente.

            const resultados = await Promise.all([

                supabaseClient
                    .from("iglesias")
                    .select("id,nombre,ubicacion")
                    .order("id"),

                supabaseClient
                    .from("integrantes")
                    .select("id,nombre,cargo")
                    .eq("departamento_id", departamentoId)
                    .order("id"),

                supabaseClient
                    .from("ciclos")
                    .select("id,nombre")
                    .eq("departamento_id", departamentoId)
                    .order("id", { ascending: false })
                    .limit(1)

            ]);

            const iglesias = comprobar(resultados[0]);
            const integrantes = comprobar(resultados[1]);
            const ciclos = comprobar(resultados[2]);

            // MOSTRAR IGLESIAS

            churchList.replaceChildren();

            iglesias.forEach((iglesia, index) => {

                const tarjeta = document.createElement("article");

                tarjeta.className = "card";

                const numero = crearElemento(
                    "span",
                    "card-number",
                    `CONGREGACIÓN ${String(index + 1).padStart(2, "0")}`
                );

                const titulo = crearElemento(
                    "h3",
                    "",
                    iglesia.ubicacion
                        ? `${iglesia.nombre} «${iglesia.ubicacion}»`
                        : iglesia.nombre
                );

                tarjeta.append(numero, titulo);

                churchList.append(tarjeta);

            });

            if (!iglesias.length) {
                churchList.textContent =
                    "No hay iglesias registradas.";
            }

            // MOSTRAR INTEGRANTES

            memberList.replaceChildren();

            integrantes.forEach(integrante => {

                const tarjeta = document.createElement("article");

                tarjeta.className = "card";

                const cargo = crearElemento(
                    "span",
                    "card-number",
                    (integrante.cargo || "Integrante").toUpperCase()
                );

                const nombre = crearElemento(
                    "h3",
                    "",
                    integrante.nombre
                );

                tarjeta.append(cargo, nombre);

                memberList.append(tarjeta);

            });

            if (!integrantes.length) {

                memberList.textContent =
                    "Todavía no hay integrantes registrados.";

            }

            // MOSTRAR VISITAS

            visitList.replaceChildren();

            if (!ciclos.length) {

                visitList.textContent =
                    "Todavía no hay un ciclo registrado.";

                return;

            }

            const ciclo = ciclos[0];

            const visitas = comprobar(
                await supabaseClient
                    .from("visitas_ciclo")
                    .select("iglesia_id,orden,estado,fecha,hora")
                    .eq("departamento_id", departamentoId)
                    .eq("ciclo_id", ciclo.id)
                    .eq("estado", "pending")
                    .order("orden")
            );

            visitas.forEach((visita, index) => {

                const iglesia = iglesias.find(
                    item => item.id === visita.iglesia_id
                );

                if (!iglesia) return;

                const fila = document.createElement("div");

                fila.className = "visit";

                const numero = crearElemento(
                    "span",
                    "visit-index",
                    String(index + 1).padStart(2, "0")
                );

                const nombre = crearElemento(
                    "strong",
                    "",
                    iglesia.ubicacion
                        ? `${iglesia.nombre} «${iglesia.ubicacion}»`
                        : iglesia.nombre
                );

                const estado = crearElemento(
                    "span",
                    "status",
                    "Pendiente"
                );

                fila.append(numero, nombre, estado);

                visitList.append(fila);

            });

            if (!visitas.length) {

                visitList.textContent =
                    "No hay visitas pendientes en este ciclo.";

            }

        } catch (error) {

            console.error(
                "Error al cargar el departamento:",
                error
            );

            const mensaje =
                "No se pudo cargar la información.";

            churchList.textContent = mensaje;
            memberList.textContent = mensaje;
            visitList.textContent = mensaje;

        }

    }

    document.addEventListener(
        "DOMContentLoaded",
        cargarInicio
    );

})();
