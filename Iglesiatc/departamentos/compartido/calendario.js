
"use strict";

(() => {

    const $ = id => document.getElementById(id);

    const estado = {
        departamento: null,
        ciclos: [],
        iglesias: [],
        visitas: [],
        cicloId: null,
        autorizado: false,
        ocupado: false,
        mes: new Date(),
        fechaSeleccionada: fechaISO(new Date())
    };

    function fechaISO(fecha) {

        const anio = fecha.getFullYear();

        const mes = String(
            fecha.getMonth() + 1
        ).padStart(2, "0");

        const dia = String(
            fecha.getDate()
        ).padStart(2, "0");

        return `${anio}-${mes}-${dia}`;

    }

    function fechaLegible(fecha) {

        if (!fecha) return "Sin fecha asignada";

        return new Date(
            fecha + "T12:00:00"
        ).toLocaleDateString("es-MX", {
            weekday: "long",
            day: "numeric",
            month: "long",
            year: "numeric"
        });

    }

    function elemento(tipo, clase, texto) {

        const nodo = document.createElement(tipo);

        nodo.className = clase || "";

        if (texto !== undefined) {
            nodo.textContent = texto;
        }

        return nodo;

    }

    function comprobar(resultado) {

        if (resultado.error) {
            throw resultado.error;
        }

        return resultado.data;

    }

    function aviso(texto) {

        $("storage-notice").textContent = texto;

    }

    function nombreIglesia(id) {

        const iglesia = estado.iglesias.find(
            i => String(i.id) === String(id)
        );

        if (!iglesia) return "Congregación";

        return iglesia.ubicacion
            ? `${iglesia.nombre} «${iglesia.ubicacion}»`
            : iglesia.nombre;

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
            throw new Error("Departamento no identificado.");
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

    // VALIDAR PERMISOS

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

    function aplicarPermisos() {

        $("visit-form").hidden =
            !estado.autorizado || !estado.cicloId;

        $("export-data").hidden =
            !estado.autorizado;

        $("new-cycle").disabled = true;

        $("import-data").disabled = true;

        $("visit-form")
            .querySelectorAll("input,select,button")
            .forEach(control => {

                control.disabled =
                    !estado.autorizado ||
                    !estado.cicloId ||
                    estado.ocupado;

            });

    }

    // CARGAR INFORMACIÓN

    async function cargarDatos() {

        const resultados = await Promise.all([

            supabaseClient
                .from("iglesias")
                .select("id,nombre,ubicacion")
                .order("id"),

            supabaseClient
                .from("ciclos")
                .select("id,nombre")
                .eq(
                    "departamento_id",
                    estado.departamento.id
                )
                .order("id", { ascending: false })

        ]);

        estado.iglesias = comprobar(resultados[0]);

        estado.ciclos = comprobar(resultados[1]);

        const selector = $("cycle-select");

        selector.replaceChildren();

        estado.ciclos.forEach(ciclo => {

            const opcion = elemento(
                "option",
                "",
                ciclo.nombre
            );

            opcion.value = ciclo.id;

            selector.append(opcion);

        });

        if (!estado.ciclos.length) {

            selector.append(
                elemento(
                    "option",
                    "",
                    "Sin ciclos registrados"
                )
            );

            selector.disabled = true;

            estado.cicloId = null;

            estado.visitas = [];

            return;

        }

        selector.disabled = false;

        estado.cicloId = estado.ciclos[0].id;

        selector.value = estado.cicloId;

        await cargarVisitas();

    }

    async function cargarVisitas() {

        if (!estado.cicloId) {

            estado.visitas = [];

            return;

        }

        estado.visitas = comprobar(
            await supabaseClient
                .from("visitas_ciclo")
                .select(
                    "id,ciclo_id,iglesia_id,orden,estado,fecha,hora"
                )
                .eq(
                    "departamento_id",
                    estado.departamento.id
                )
                .eq("ciclo_id", estado.cicloId)
                .order("orden")
        );

    }

    // ESTADÍSTICAS

    function mostrarEstadisticas() {

        const completadas = estado.visitas.filter(
            v => v.estado === "completed"
        ).length;

        const pendientes = estado.visitas.filter(
            v => v.estado === "pending"
        ).length;

        const datos = [

            ["Congregaciones", estado.visitas.length],

            ["Completadas", completadas],

            ["Pendientes", pendientes]

        ];

        const contenedor = $("stats");

        contenedor.replaceChildren();

        datos.forEach(([nombre, cantidad]) => {

            const tarjeta = elemento("div", "stat");

            tarjeta.append(

                elemento("strong", "", cantidad),

                elemento("span", "", nombre)

            );

            contenedor.append(tarjeta);

        });

    }

    // CALENDARIO MENSUAL

    function mostrarCalendario() {

        const anio = estado.mes.getFullYear();

        const mes = estado.mes.getMonth();

        const primero = new Date(anio, mes, 1);

        const desplazamiento =
            (primero.getDay() + 6) % 7;

        const totalDias =
            new Date(anio, mes + 1, 0).getDate();

        $("month-title").textContent =
            primero.toLocaleDateString("es-MX", {
                month: "long",
                year: "numeric"
            });

        const grid = $("calendar-grid");

        grid.replaceChildren();

        const semana = [
            "Lun", "Mar", "Mié", "Jue",
            "Vie", "Sáb", "Dom"
        ];

        semana.forEach(dia => {

            grid.append(
                elemento("div", "weekday", dia)
            );

        });

        for (let i = 0; i < desplazamiento; i++) {

            grid.append(
                elemento("div", "calendar-blank")
            );

        }

        for (let dia = 1; dia <= totalDias; dia++) {

            const fecha = fechaISO(
                new Date(anio, mes, dia)
            );

            const boton = elemento(
                "button",
                "calendar-day"
            );

            boton.type = "button";

            boton.setAttribute(
                "aria-label",
                fechaLegible(fecha)
            );

            boton.setAttribute(
                "aria-pressed",
                String(
                    fecha === estado.fechaSeleccionada
                )
            );

            boton.append(
                elemento("span", "day-number", dia)
            );

            if (fecha === fechaISO(new Date())) {

                boton.classList.add("today");

            }

            if (fecha === estado.fechaSeleccionada) {

                boton.classList.add("selected");

            }

            const visitas = estado.visitas.filter(
                v => v.fecha === fecha
            );

            if (visitas.length) {

                boton.append(
                    elemento("span", "day-dot")
                );

                boton.title = visitas.map(
                    v => nombreIglesia(v.iglesia_id)
                ).join(", ");

            }

            boton.addEventListener("click", () => {

                estado.fechaSeleccionada = fecha;

                $("date-input").value = fecha;

                mostrarCalendario();

                mostrarDia();

            });

            grid.append(boton);

        }

        const restantes =
            (7 - (desplazamiento + totalDias) % 7) % 7;

        for (let i = 0; i < restantes; i++) {

            grid.append(
                elemento("div", "calendar-blank")
            );

        }

    }

    // PANEL DEL DÍA

    function mostrarDia() {

        $("day-title").textContent =
            fechaLegible(estado.fechaSeleccionada);

        const contenedor = $("day-events");

        contenedor.replaceChildren();

        const visitas = estado.visitas.filter(
            v => v.fecha === estado.fechaSeleccionada
        );

        if (!visitas.length) {

            contenedor.append(
                elemento(
                    "p",
                    "note",
                    "No hay visitas programadas."
                )
            );

            return;

        }

        visitas.forEach(visita => {

            const tarjeta = elemento(
                "div",
                "day-event"
            );

            tarjeta.append(

                elemento(
                    "strong",
                    "",
                    nombreIglesia(visita.iglesia_id)
                ),

                elemento(
                    "p",
                    "",
                    visita.hora
                        ? visita.hora.slice(0, 5)
                        : "Horario por confirmar"
                ),

                elemento(
                    "small",
                    "",
                    visita.estado === "completed"
                        ? "Completada"
                        : "Pendiente"
                )

            );

            contenedor.append(tarjeta);

        });

    }

    // FORMULARIO

    function cargarSelectorIglesias() {

        const selector = $("church-input");

        selector.replaceChildren();

        estado.visitas.forEach(visita => {

            const opcion = elemento(
                "option",
                "",
                nombreIglesia(visita.iglesia_id)
            );

            opcion.value = visita.id;

            selector.append(opcion);

        });

        $("date-input").value =
            estado.fechaSeleccionada;

        $("time-input").value = "";

    }

    // RECORRIDO DE VISITAS

    function mostrarRecorrido() {

        const contenedor = $("cycle-visits");

        contenedor.replaceChildren();

        if (!estado.visitas.length) {

            contenedor.append(
                elemento(
                    "p",
                    "note",
                    "No hay visitas registradas."
                )
            );

            return;

        }

        estado.visitas.forEach(visita => {

            const fila = elemento(
                "article",
                "cycle-row"
            );

            const numero = elemento(
                "span",
                "visit-index",
                String(visita.orden).padStart(2, "0")
            );

            const informacion = elemento(
                "div",
                "row-title"
            );

            informacion.append(

                elemento(
                    "strong",
                    "",
                    nombreIglesia(visita.iglesia_id)
                ),

                elemento(
                    "small",
                    "",
                    fechaLegible(visita.fecha) +
                    (
                        visita.hora
                            ? " · " + visita.hora.slice(0, 5)
                            : ""
                    )
                )

            );

            const acciones = elemento(
                "div",
                "cycle-actions"
            );

            const completada =
                visita.estado === "completed";

            const etiqueta = elemento(
                "span",
                completada ? "done" : "pending",
                completada ? "Completada" : "Pendiente"
            );

            acciones.append(etiqueta);

            if (estado.autorizado) {

                const cambiar = elemento(
                    "button",
                    "button-small",
                    completada
                        ? "Marcar pendiente"
                        : "Completar"
                );

                cambiar.type = "button";

                cambiar.dataset.toggle = visita.id;

                cambiar.disabled = estado.ocupado;

                cambiar.addEventListener(
                    "click",
                    () => actualizarVisita(
                        visita.id,
                        {
                            estado: completada
                                ? "pending"
                                : "completed"
                        }
                    )
                );

                const editar = elemento(
                    "button",
                    "button-small",
                    "Editar fecha"
                );

                editar.type = "button";

                editar.dataset.toggle = visita.id;

                editar.disabled = estado.ocupado;

                editar.addEventListener("click", () => {

                    $("church-input").value = visita.id;

                    $("date-input").value =
                        visita.fecha ||
                        estado.fechaSeleccionada;

                    $("time-input").value =
                        visita.hora
                            ? visita.hora.slice(0, 5)
                            : "";

                    $("visit-form").scrollIntoView({
                        behavior: "smooth",
                        block: "center"
                    });

                });

                acciones.append(cambiar, editar);

            }

            fila.append(numero, informacion, acciones);

            contenedor.append(fila);

        });

    }

    // GUARDAR CAMBIOS EN SUPABASE

    async function actualizarVisita(id, cambios) {

        if (estado.ocupado) return;

        estado.ocupado = true;

        aplicarPermisos();

        mostrarRecorrido();

        try {

            const autorizado =
                await verificarPermisos();

            if (!autorizado) {

                throw new Error(
                    "No tienes permisos de edición."
                );

            }

            const visita = estado.visitas.find(
                v => String(v.id) === String(id)
            );

            if (!visita) {

                throw new Error(
                    "Visita no encontrada."
                );

            }

            comprobar(
                await supabaseClient
                    .from("visitas_ciclo")
                    .update({

                        ...cambios,

                        fecha_actualizacion:
                            new Date().toISOString()

                    })
                    .eq("id", visita.id)
                    .eq("ciclo_id", estado.cicloId)
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .select("id")
                    .single()
            );

            await cargarVisitas();

            aviso(
                "Cambios guardados correctamente."
            );

        } catch (error) {

            console.error(error);

            aviso(
                "No se pudo completar la operación: " +
                error.message
            );

        } finally {

            estado.ocupado = false;

            mostrarTodo();

        }

    }

    // EXPORTAR RESPALDO

    async function exportarDatos() {

        if (!await verificarPermisos()) {

            mostrarTodo();

            aviso("No tienes permisos para exportar.");

            return;

        }

        try {

            const visitas = comprobar(
                await supabaseClient
                    .from("visitas_ciclo")
                    .select(
                        "ciclo_id,iglesia_id,orden,estado,fecha,hora"
                    )
                    .eq(
                        "departamento_id",
                        estado.departamento.id
                    )
                    .order("orden")
            );

            const respaldo = {

                departamento: estado.departamento,

                fecha_exportacion:
                    new Date().toISOString(),

                ciclos: estado.ciclos,

                visitas: visitas

            };

            const archivo = new Blob(
                [JSON.stringify(respaldo, null, 2)],
                { type: "application/json" }
            );

            const url = URL.createObjectURL(archivo);

            const enlace = document.createElement("a");

            enlace.href = url;

            enlace.download =
                estado.departamento.slug +
                "-respaldo-" +
                fechaISO(new Date()) +
                ".json";

            enlace.click();

            setTimeout(
                () => URL.revokeObjectURL(url),
                1000
            );

        } catch (error) {

            console.error(error);

            aviso("No se pudo exportar el respaldo.");

        }

    }

    // ACTUALIZAR INTERFAZ

    function mostrarTodo() {

        mostrarEstadisticas();

        mostrarCalendario();

        mostrarDia();

        cargarSelectorIglesias();

        mostrarRecorrido();

        aplicarPermisos();

    }

    function cambiarMes(cantidad) {

        estado.mes = new Date(

            estado.mes.getFullYear(),

            estado.mes.getMonth() + cantidad,

            1

        );

        estado.fechaSeleccionada =
            fechaISO(estado.mes);

        $("date-input").value =
            estado.fechaSeleccionada;

        mostrarCalendario();

        mostrarDia();

    }

    // EVENTOS

    function conectarEventos() {

        $("prev-month").addEventListener(
            "click",
            () => cambiarMes(-1)
        );

        $("next-month").addEventListener(
            "click",
            () => cambiarMes(1)
        );

        $("cycle-select").addEventListener(
            "change",
            async evento => {

                if (estado.ocupado) {

                    evento.target.value = estado.cicloId;

                    return;

                }

                estado.ocupado = true;

                estado.cicloId = evento.target.value;

                estado.visitas = [];

                evento.target.disabled = true;

                mostrarTodo();

                try {

                    await cargarVisitas();

                } catch (error) {

                    console.error(error);

                    aviso("No se pudo cargar el ciclo.");

                } finally {

                    estado.ocupado = false;

                    evento.target.disabled = false;

                    mostrarTodo();

                }

            }
        );

        $("visit-form").addEventListener(
            "submit",
            async evento => {

                evento.preventDefault();

                const id = $("church-input").value;

                const fecha = $("date-input").value;

                const hora =
                    $("time-input").value || null;

                if (!id || !fecha) return;

                await actualizarVisita(id, {
                    fecha: fecha,
                    hora: hora
                });

            }
        );

        $("export-data").addEventListener(
            "click",
            exportarDatos
        );

    }

    // INICIALIZACIÓN

    async function iniciar() {

        aplicarPermisos();

        try {

            await cargarDepartamento();

            await verificarPermisos();

            await cargarDatos();

            conectarEventos();

            mostrarTodo();

            aviso(
                "Calendario de " +
                estado.departamento.nombre +
                " · " +
                (
                    estado.autorizado
                        ? "Edición autorizada"
                        : "Consulta pública"
                )
            );

            supabaseClient.auth.onAuthStateChange(
                evento => {

                    if (evento === "SIGNED_OUT") {

                        estado.autorizado = false;

                        mostrarRecorrido();

                        aplicarPermisos();

                    }

                }
            );

        } catch (error) {

            console.error(error);

            estado.autorizado = false;

            aplicarPermisos();

            aviso(
                "Error al cargar el calendario: " +
                error.message
            );

        }

    }

    document.addEventListener(
        "DOMContentLoaded",
        iniciar
    );

})();
