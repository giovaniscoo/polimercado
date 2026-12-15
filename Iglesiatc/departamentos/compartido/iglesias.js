
"use strict";

(() => {

    const $ = id => document.getElementById(id);

    const estado = {
        departamento: null,
        iglesias: [],
        integrantes: [],
        ciclos: [],
        actividades: [],
        iglesiaId: null,
        cicloId: null,
        autorizado: false,
        ocupado: false,
        programaCargado: false
    };

    // FUNCIONES AUXILIARES

    function elemento(tipo, clase = "", texto = "") {

        const nodo = document.createElement(tipo);

        nodo.className = clase;
        nodo.textContent = texto;

        return nodo;

    }

    function comprobar(resultado) {

        if (resultado.error) {
            throw resultado.error;
        }

        return resultado.data;

    }

    function normalizar(texto) {

        return String(texto || "")
            .normalize("NFD")
            .replace(/[\u0300-\u036f]/g, "")
            .toLowerCase();

    }

    function mensaje(texto, error = false) {

        $("editor-status").textContent = texto;

        $("editor-status").style.color =
            error ? "#d70015" : "";

    }

    function nombreIglesia(iglesia) {

        return iglesia.ubicacion
            ? `${iglesia.nombre} «${iglesia.ubicacion}»`
            : iglesia.nombre;

    }

    function nombreIntegrante(id) {

        return estado.integrantes.find(
            integrante =>
                String(integrante.id) === String(id)
        )?.nombre || "Sin responsable";

    }

    function crearBoton(texto, accion, clase = "") {

        const boton = elemento(
            "button",
            "button button-small " + clase,
            texto
        );

        boton.type = "button";

        boton.addEventListener("click", accion);

        return boton;

    }

    // IDENTIFICAR DEPARTAMENTO

    async function cargarDepartamento() {

        const ruta = window.location.pathname
            .split("/")
            .filter(Boolean);

        const posicion = ruta.lastIndexOf(
            "departamentos"
        );

        if (posicion === -1 || !ruta[posicion + 1]) {

            throw new Error(
                "Departamento no identificado."
            );

        }

        const slug = ruta[posicion + 1];

        estado.departamento = comprobar(

            await supabaseClient
                .from("departamentos")
                .select("id,nombre,slug")
                .eq("slug", slug)
                .eq("activo", true)
                .single()

        );

    }

    // PERMISOS DE EDICIÓN

    async function verificarPermisos() {

        estado.autorizado = false;

        try {

            const { data, error } =
                await supabaseClient.auth.getUser();

            if (error || !data.user) return false;

            const resultado = await supabaseClient
                .rpc("puede_editar_departamento", {

                    p_departamento_id:
                        estado.departamento.id

                });

            estado.autorizado =
                !resultado.error &&
                resultado.data === true;

        } catch (error) {

            console.error(error);

        }

        return estado.autorizado;

    }

    function esCicloActual() {

        return estado.ciclos.length > 0 &&
            String(estado.cicloId) ===
            String(estado.ciclos[0].id);

    }

    function puedeEditar() {

        return estado.autorizado &&
            esCicloActual() &&
            Boolean(estado.iglesiaId) &&
            estado.programaCargado;

    }

    function aplicarPermisos() {

        const permitido = puedeEditar();

        $("edit-program").hidden = !permitido;

        $("edit-program").disabled =
            !permitido || estado.ocupado;

        $("print-program").disabled =
            !estado.programaCargado ||
            estado.ocupado;

        if (!permitido) {

            $("program-editor").hidden = true;

        }

        $("program-editor")
            .querySelectorAll("input,select,button")
            .forEach(control => {

                control.disabled =
                    !permitido || estado.ocupado;

            });

        $("cycle-select").disabled =
            estado.ocupado ||
            !estado.ciclos.length;

    }

    // CARGAR DATOS DE SUPABASE

    async function cargarDatos() {

        const id = estado.departamento.id;

        const resultados = await Promise.all([

            supabaseClient
                .from("iglesias")
                .select("id,nombre,ubicacion")
                .order("id"),

            supabaseClient
                .from("integrantes")
                .select("id,nombre")
                .eq("departamento_id", id)
                .order("nombre"),

            supabaseClient
                .from("ciclos")
                .select("id,nombre")
                .eq("departamento_id", id)
                .order("id", {
                    ascending: false
                })

        ]);

        estado.iglesias = comprobar(resultados[0]);

        estado.integrantes = comprobar(resultados[1]);

        estado.ciclos = comprobar(resultados[2]);

        estado.cicloId =
            estado.ciclos[0]?.id || null;

        mostrarCiclos();

    }

    // SELECTOR DE CICLOS

    function mostrarCiclos() {

        const selector = $("cycle-select");

        selector.replaceChildren();

        if (!estado.ciclos.length) {

            selector.append(
                elemento(
                    "option",
                    "",
                    "Sin ciclos registrados"
                )
            );

            selector.disabled = true;

            return;

        }

        estado.ciclos.forEach((ciclo, indice) => {

            const opcion = elemento(

                "option",

                "",

                ciclo.nombre +
                (indice === 0 ? " · Actual" : " · Historial")

            );

            opcion.value = ciclo.id;

            selector.append(opcion);

        });

        selector.value = estado.cicloId;

        selector.disabled = false;

    }

    // ICONO DE IGLESIA

    function crearIcono() {

        const icono = elemento("span", "church-icon");

        icono.setAttribute("aria-hidden", "true");

        icono.innerHTML = `
            <svg viewBox="0 0 24 24"
                stroke-linecap="round"
                stroke-linejoin="round">

                <path d="M12 2v5"/>
                <path d="M9.5 4.5h5"/>
                <path d="M3 21h18"/>
                <path d="M5 21V11l7-5 7 5v10"/>
                <path d="M10 21v-5h4v5"/>
                <path d="M12 10v2"/>

            </svg>
        `;

        return icono;

    }

    // DIRECTORIO DE IGLESIAS

    function mostrarDirectorio() {

        const busqueda = normalizar(
            $("buscar-iglesia").value
        );

        const contenedor = $("directory");

        contenedor.replaceChildren();

        const iglesias = estado.iglesias.filter(
            iglesia => normalizar(
                nombreIglesia(iglesia)
            ).includes(busqueda)
        );

        $("search-count").textContent =
            `${iglesias.length} de ` +
            `${estado.iglesias.length} congregaciones`;

        $("empty-result").hidden =
            iglesias.length > 0;

        iglesias.forEach(iglesia => {

            const tarjeta = elemento(
                "button",
                "church-card card"
            );

            tarjeta.type = "button";

            tarjeta.disabled = estado.ocupado;

            const seleccionada =
                String(iglesia.id) ===
                String(estado.iglesiaId);

            tarjeta.setAttribute(
                "aria-pressed",
                String(seleccionada)
            );

            if (seleccionada) {

                tarjeta.classList.add("selected");

            }

            const posicion =
                estado.iglesias.indexOf(iglesia) + 1;

            const numero = elemento(

                "span",

                "card-number",

                "CASA DE ORACIÓN " +
                String(posicion).padStart(2, "0")

            );

            const titulo = elemento(
                "h3",
                "",
                iglesia.nombre
            );

            const enlace = elemento(
                "span",
                "church-link"
            );

            enlace.append(

                elemento(
                    "span",
                    "",
                    "Ver orden de culto"
                ),

                elemento("span", "", "→")

            );

            tarjeta.append(
                crearIcono(),
                numero,
                titulo
            );

            if (iglesia.ubicacion) {

                tarjeta.append(

                    elemento(
                        "p",
                        "",
                        iglesia.ubicacion
                    )

                );

            }

            tarjeta.append(enlace);

            tarjeta.addEventListener("click", () => {

                seleccionarIglesia(iglesia.id);

            });

            contenedor.append(tarjeta);

        });

    }

    // CONSULTAR ORDEN DE CULTO

    async function cargarPrograma() {

        estado.programaCargado = false;

        estado.actividades = [];

        if (!estado.iglesiaId || !estado.cicloId) {

            return;

        }

        estado.actividades = comprobar(

            await supabaseClient
                .from("actividades_programa")
                .select(
                    "id,iglesia_id,nombre,orden,integrante_id"
                )
                .eq(
                    "departamento_id",
                    estado.departamento.id
                )
                .eq("ciclo_id", estado.cicloId)
                .eq("iglesia_id", estado.iglesiaId)
                .order("orden")

        );

        estado.programaCargado = true;

    }

    // SELECCIONAR IGLESIA

    async function seleccionarIglesia(id) {

        if (estado.ocupado) return;

        estado.iglesiaId = id;

        estado.ocupado = true;

        $("program-editor").hidden = true;

        mostrarDirectorio();

        aplicarPermisos();

        try {

            await cargarPrograma();

            mostrarPrograma();

            $("orden-culto").scrollIntoView({

                behavior: "smooth",

                block: "start"

            });

        } catch (error) {

            mostrarErrorPrograma(error);

        } finally {

            estado.ocupado = false;

            mostrarDirectorio();

            aplicarPermisos();

        }

    }

    function mostrarErrorPrograma(error) {

        console.error(error);

        estado.programaCargado = false;

        $("program-steps").replaceChildren(

            elemento(
                "li",
                "program-empty",
                "No se pudo cargar el orden de culto."
            )

        );

    }

    // MOSTRAR ACTIVIDADES

    function mostrarPrograma() {

        const iglesia = estado.iglesias.find(
            i => String(i.id) ===
                String(estado.iglesiaId)
        );

        const ciclo = estado.ciclos.find(
            c => String(c.id) ===
                String(estado.cicloId)
        );

        $("program-church").textContent =
            iglesia
                ? nombreIglesia(iglesia)
                : "Selecciona una iglesia";

        $("program-cycle").textContent =
            ciclo
                ? ciclo.nombre +
                    (esCicloActual()
                        ? " · Ciclo actual"
                        : " · Historial de consulta")
                : "Sin ciclo registrado";

        const contenedor = $("program-steps");

        contenedor.replaceChildren();

        if (!estado.actividades.length) {

            let texto = "No hay actividades programadas.";

            if (!iglesia) {

                texto = "Selecciona una congregación.";

            } else if (!ciclo) {

                texto = "Todavía no existe un ciclo.";

            } else if (puedeEditar()) {

                texto =
                    "Todavía no hay actividades. " +
                    "Pulsa Editar orden de culto.";

            }

            contenedor.append(

                elemento(
                    "li",
                    "program-empty",
                    texto
                )

            );

            return;

        }

        estado.actividades.forEach(
            (actividad, indice) => {

                const fila = elemento(
                    "li",
                    "program-step"
                );

                const numero = elemento(

                    "span",

                    "step-number",

                    String(indice + 1).padStart(2, "0")

                );

                const informacion = elemento(
                    "div",
                    "program-info"
                );

                informacion.append(

                    elemento(
                        "strong",
                        "",
                        actividad.nombre
                    ),

                    elemento(
                        "small",
                        "",
                        nombreIntegrante(
                            actividad.integrante_id
                        )
                    )

                );

                fila.append(numero, informacion);

                contenedor.append(fila);

            }
        );

    }

    // SELECTOR DE RESPONSABLES

    function llenarResponsables(selector, id = null) {

        selector.replaceChildren();

        const vacio = elemento(
            "option",
            "",
            "Sin responsable"
        );

        vacio.value = "";

        selector.append(vacio);

        estado.integrantes.forEach(integrante => {

            const opcion = elemento(

                "option",

                "",

                integrante.nombre

            );

            opcion.value = integrante.id;

            selector.append(opcion);

        });

        selector.value = id ?? "";

    }

    // EDITOR DE ACTIVIDADES

    function mostrarEditor() {

        if (!puedeEditar()) {

            $("program-editor").hidden = true;

            return;

        }

        const contenedor = $("editor-rows");

        contenedor.replaceChildren();

        estado.actividades.forEach(
            (actividad, indice) => {

                const fila = elemento(
                    "div",
                    "editor-item"
                );

                const titulo = elemento(

                    "strong",

                    "",

                    "Actividad " + (indice + 1)

                );

                const nombre = elemento(
                    "input",
                    "search-input"
                );

                nombre.type = "text";

                nombre.maxLength = 160;

                nombre.value = actividad.nombre;

                nombre.setAttribute(
                    "aria-label",
                    "Nombre de la actividad"
                );

                const responsable = elemento(
                    "select",
                    "search-input"
                );

                responsable.setAttribute(
                    "aria-label",
                    "Responsable de la actividad"
                );

                llenarResponsables(

                    responsable,

                    actividad.integrante_id

                );

                const acciones = elemento(
                    "div",
                    "editor-actions"
                );

                const guardar = crearBoton(

                    "Guardar actividad",

                    () => actualizarActividad(

                        actividad.id,

                        nombre.value.trim(),

                        responsable.value

                    )

                );

                const eliminar = crearBoton(

                    "Eliminar",

                    () => eliminarActividad(actividad),

                    "danger"

                );

                eliminar.dataset.remove = actividad.id;

                acciones.append(guardar, eliminar);

                fila.append(

                    titulo,

                    elemento("label", "", "Actividad"),

                    nombre,

                    elemento("label", "", "Responsable"),

                    responsable,

                    acciones

                );

                contenedor.append(fila);

            }
        );

        llenarResponsables(
            $("new-activity-person")
        );

        aplicarPermisos();

    }

    // VALIDAR OPERACIONES

    async function ejecutarCambio(operacion) {

        if (estado.ocupado || !puedeEditar()) return;

        estado.ocupado = true;

        aplicarPermisos();

        mostrarDirectorio();

        let guardado = false;

        try {

            if (!await verificarPermisos()) {

                throw new Error(
                    "No tienes permisos de edición."
                );

            }

            const ultimoCiclo = comprobar(

                await supabaseClient
                    .from("ciclos")
                    .select("id")
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .order("id", {
                        ascending: false
                    })
                    .limit(1)
                    .maybeSingle()

            );

            if (
                !ultimoCiclo ||
                String(ultimoCiclo.id) !==
                String(estado.cicloId)
            ) {

                throw new Error(
                    "El ciclo ya no está activo. " +
                    "Actualiza la página."
                );

            }

            await operacion();

            guardado = true;

            await cargarPrograma();

            mostrarPrograma();

            mostrarEditor();

            mensaje(
                "Cambios guardados correctamente."
            );

        } catch (error) {

            console.error(error);

            mensaje(

                guardado
                    ? "El cambio se guardó, pero no se " +
                      "pudo actualizar la vista. Recarga la página."
                    : "No se pudo completar la operación: " +
                      error.message,

                true

            );

        } finally {

            estado.ocupado = false;

            mostrarDirectorio();

            aplicarPermisos();

        }

    }

    // AGREGAR ACTIVIDAD

    async function agregarActividad() {

        const nombre =
            $("new-activity-name").value.trim();

        const responsable =
            $("new-activity-person").value || null;

        if (!nombre) {

            mensaje(
                "Escribe el nombre de la actividad.",
                true
            );

            return;

        }

        await ejecutarCambio(async () => {

            const registros = comprobar(

                await supabaseClient
                    .from("actividades_programa")
                    .select("orden")
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .eq("ciclo_id", estado.cicloId)
                    .eq("iglesia_id", estado.iglesiaId)
                    .order("orden", {
                        ascending: false
                    })
                    .limit(1)

            );

            const orden =
                Number(registros[0]?.orden || 0) + 1;

            comprobar(

                await supabaseClient
                    .from("actividades_programa")
                    .insert({

                        departamento_id:
                            estado.departamento.id,

                        ciclo_id: estado.cicloId,

                        iglesia_id: estado.iglesiaId,

                        nombre: nombre,

                        integrante_id: responsable,

                        orden: orden

                    })
                    .select("id")
                    .single()

            );

            $("new-activity-name").value = "";

            $("new-activity-person").value = "";

        });

    }

    // EDITAR ACTIVIDAD

    async function actualizarActividad(
        id,
        nombre,
        responsable
    ) {

        if (!nombre) {

            mensaje(
                "La actividad necesita un nombre.",
                true
            );

            return;

        }

        await ejecutarCambio(async () => {

            comprobar(

                await supabaseClient
                    .from("actividades_programa")
                    .update({

                        nombre: nombre,

                        integrante_id:
                            responsable || null

                    })
                    .eq("id", id)
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .eq("ciclo_id", estado.cicloId)
                    .eq("iglesia_id", estado.iglesiaId)
                    .select("id")
                    .single()

            );

        });

    }

    // ELIMINAR ACTIVIDAD

    async function eliminarActividad(actividad) {

        if (!puedeEditar() || estado.ocupado) return;

        const confirmar = window.confirm(

            `¿Deseas eliminar "${actividad.nombre}"?`

        );

        if (!confirmar) return;

        await ejecutarCambio(async () => {

            comprobar(

                await supabaseClient
                    .from("actividades_programa")
                    .delete()
                    .eq("id", actividad.id)
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .eq("ciclo_id", estado.cicloId)
                    .eq("iglesia_id", estado.iglesiaId)
                    .select("id")
                    .single()

            );

        });

    }

    // EVENTOS DE LA PÁGINA

    function conectarEventos() {

        $("buscar-iglesia").addEventListener(

            "input",

            mostrarDirectorio

        );

        $("cycle-select").addEventListener(

            "change",

            async evento => {

                if (estado.ocupado) {

                    evento.target.value = estado.cicloId;

                    return;

                }

                estado.cicloId = evento.target.value;

                estado.ocupado = true;

                $("program-editor").hidden = true;

                aplicarPermisos();

                mostrarDirectorio();

                try {

                    await cargarPrograma();

                    mostrarPrograma();

                } catch (error) {

                    mostrarErrorPrograma(error);

                } finally {

                    estado.ocupado = false;

                    mostrarDirectorio();

                    aplicarPermisos();

                }

            }

        );

        $("edit-program").addEventListener(

            "click",

            async () => {

                if (estado.ocupado) return;

                if (!await verificarPermisos()) {

                    aplicarPermisos();

                    return;

                }

                if (!puedeEditar()) return;

                const editor = $("program-editor");

                editor.hidden = !editor.hidden;

                if (!editor.hidden) {

                    mostrarEditor();

                    mensaje("");

                }

            }

        );

        $("add-activity").addEventListener(

            "click",

            agregarActividad

        );

        $("print-program").addEventListener(

            "click",

            () => {

                if (estado.programaCargado) {

                    window.print();

                }

            }

        );

    }

    // INICIAR PÁGINA

    async function iniciar() {

        aplicarPermisos();

        try {

            await cargarDepartamento();

            await verificarPermisos();

            await cargarDatos();

            conectarEventos();

            mostrarDirectorio();

            mostrarPrograma();

            aplicarPermisos();

            supabaseClient.auth.onAuthStateChange(

                evento => {

                    if (evento === "SIGNED_OUT") {

                        estado.autorizado = false;

                        aplicarPermisos();

                    }

                }

            );

        } catch (error) {

            console.error(error);

            estado.autorizado = false;

            aplicarPermisos();

            $("search-count").textContent =
                "Error al cargar el directorio: " +
                error.message;

        }

    }

    document.addEventListener(
        "DOMContentLoaded",
        iniciar
    );

})();
