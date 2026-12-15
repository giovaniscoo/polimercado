
// ELEMENTOS PRINCIPALES

const loadingScreen = document.getElementById("loading-screen");
const adminApp = document.getElementById("admin-app");
const sidebar = document.getElementById("sidebar");


// CONFIGURACIÓN DE DEPARTAMENTOS

const logos = {
    "los-valientes-de-david": "LOGO_LVD.png",
    "damas-ruth": "LOGO_DAMAS_RUTH.png",
    "hijos-de-abraham": "LOGO_HIJOS_ABR.png",
    "heme-aqui": "LOGO_HEME_AQUI.png"
};


// INICIALIZAR PANEL

document.addEventListener("DOMContentLoaded", async () => {

    try {

        const autorizado = await verificarAcceso();

        if (!autorizado) return;

        configurarNavegacion();
        configurarFecha();
        configurarCerrarSesion();

        loadingScreen.hidden = true;
        adminApp.hidden = false;

        await Promise.all([
            cargarEstadisticas(),
            cargarDepartamentos()
        ]);

        actualizarIconos();

    } catch (error) {

        console.error(error);

        loadingScreen.textContent =
            "No fue posible cargar el panel administrativo.";

    }

});


// VERIFICAR ACCESO

async function verificarAcceso() {

    const { data, error } =
        await supabaseClient.auth.getUser();

    if (error || !data.user) {

        window.location.replace("../login.html");
        return false;

    }

    const { data: perfil, error: perfilError } =
        await supabaseClient
            .from("perfiles")
            .select("nombre, rol, activo")
            .eq("id", data.user.id)
            .single();

    if (
        perfilError ||
        !perfil ||
        !perfil.activo ||
        perfil.rol !== "superadmin"
    ) {

        window.location.replace("../login.html");
        return false;

    }

    document.getElementById("admin-name").textContent =
        perfil.nombre;

    return true;

}


// ESTADÍSTICAS

async function cargarEstadisticas() {

    const consultas = [
        {
            tabla: "departamentos",
            elemento: "total-departamentos",
            activos: true
        },
        {
            tabla: "iglesias",
            elemento: "total-iglesias"
        },
        {
            tabla: "perfiles",
            elemento: "total-usuarios"
        },
        {
            tabla: "ciclos",
            elemento: "total-ciclos"
        }
    ];

    await Promise.all(
        consultas.map(async (consulta) => {

            let query = supabaseClient
                .from(consulta.tabla)
                .select("*", {
                    count: "exact",
                    head: true
                });

            if (consulta.activos) {
                query = query.eq("activo", true);
            }

            const { count, error } = await query;

            const elemento =
                document.getElementById(consulta.elemento);

            if (error) {

                console.error(consulta.tabla, error);
                elemento.textContent = "—";

            } else {

                elemento.textContent = count ?? 0;

            }

        })
    );

}


// CARGAR DEPARTAMENTOS

async function cargarDepartamentos() {

    const { data, error } = await supabaseClient
        .from("departamentos")
        .select("id, nombre, slug, categoria, activo")
        .eq("activo", true)
        .order("id");

    const grid =
        document.getElementById("departamentos-grid");

    const lista =
        document.getElementById("departamentos-list");

    grid.replaceChildren();
    lista.replaceChildren();

    if (error) {

        console.error(error);

        grid.textContent =
            "No fue posible cargar los departamentos.";

        lista.textContent = grid.textContent;

        return;

    }

    if (!data.length) {

        grid.textContent =
            "No hay departamentos registrados.";

        lista.textContent = grid.textContent;

        return;

    }

    lista.classList.add("departamentos-grid");

    data.forEach(departamento => {

        grid.appendChild(
            crearTarjeta(departamento)
        );

        lista.appendChild(
            crearTarjeta(departamento)
        );

    });

    actualizarIconos();

}


// CREAR TARJETAS

function crearTarjeta(departamento) {

    const tarjeta = document.createElement("article");

    tarjeta.className = "department-card";

    const logo = logos[departamento.slug];

    if (logo) {

        const imagen = document.createElement("img");

        imagen.src = "../assets/logos/" + logo;
        imagen.alt = departamento.nombre;
        imagen.className = "department-logo";

        tarjeta.appendChild(imagen);

    } else {

        const icono = document.createElement("div");

        icono.className = "department-icon";
        icono.innerHTML = '<i data-lucide="users"></i>';

        tarjeta.appendChild(icono);

    }

    const estado = document.createElement("span");

    estado.className = "department-status";
    estado.textContent = "Activo";

    const nombre = document.createElement("h3");

    nombre.textContent = departamento.nombre;

    const categoria = document.createElement("p");

    categoria.textContent =
        "Departamento de " + departamento.categoria;

    const enlace = document.createElement("a");

    enlace.className = "secondary-button";
    enlace.textContent = "Ver departamento";

    enlace.href =
        "../departamentos/" +
        encodeURIComponent(departamento.slug) +
        "/index.html";

    tarjeta.append(
        estado,
        nombre,
        categoria,
        enlace
    );

    return tarjeta;

}


// NAVEGACIÓN ENTRE MÓDULOS

function configurarNavegacion() {

    document
        .querySelectorAll("[data-section]")
        .forEach(boton => {

            boton.addEventListener("click", () => {

                mostrarSeccion(boton.dataset.section);

            });

        });

    document
        .getElementById("menu-toggle")
        .addEventListener("click", () => {

            sidebar.classList.toggle("open");

        });

}


function mostrarSeccion(nombre) {

    const destino = document.getElementById(nombre);

    if (!destino) return;

    document
        .querySelectorAll(".admin-section")
        .forEach(seccion => {

            seccion.hidden = true;

        });

    destino.hidden = false;

    document
        .querySelectorAll(".sidebar-nav .nav-item")
        .forEach(boton => {

            boton.classList.toggle(
                "active",
                boton.dataset.section === nombre
            );

        });

    const titulo =
        nombre.charAt(0).toUpperCase() + nombre.slice(1);

    document.getElementById("breadcrumb").textContent =
        "Administración / " + titulo;

    sidebar.classList.remove("open");

    window.scrollTo({
        top: 0,
        behavior: "smooth"
    });

}


// FECHA ACTUAL

function configurarFecha() {

    const fecha = new Date();

    document.getElementById("current-date").textContent =
        fecha.toLocaleDateString("es-MX", {
            weekday: "long",
            day: "numeric",
            month: "long",
            year: "numeric"
        });

}


// CERRAR SESIÓN

function configurarCerrarSesion() {

    document
        .getElementById("logout-button")
        .addEventListener("click", async () => {

            const { error } =
                await supabaseClient.auth.signOut();

            if (error) {

                alert("No se pudo cerrar la sesión.");
                return;

            }

            window.location.replace("../login.html");

        });

}


// ICONOS

function actualizarIconos() {

    if (window.lucide) {

        window.lucide.createIcons();

    }

}
