
/* ========================================
   TERRITORIO CENTRAL
   Funciones compartidas de departamentos
======================================== */

document.addEventListener("DOMContentLoaded", () => {

    // Identificar departamento

    const carpeta = window.location.pathname
        .split("/")
        .filter(Boolean)
        .find(nombre =>
            Object.values(DEPARTAMENTOS).some(
                d => d.carpeta === nombre
            )
        );

    const departamento = Object.values(DEPARTAMENTOS)
        .find(d => d.carpeta === carpeta);

    if (!departamento) {
        console.error("Departamento no encontrado");
        return;
    }

    // Aplicar colores personalizados

    const raiz = document.documentElement;

    raiz.setAttribute("data-theme", "departamento");

    raiz.style.setProperty(
        "--color-principal",
        departamento.color
    );

    raiz.style.setProperty(
        "--color-secundario",
        departamento.secundario
    );

    // Título de la pestaña

    document.title =
        departamento.nombre + " | Territorio Central";

    // Nombre del departamento

    document.querySelectorAll("[data-nombre]")
        .forEach(elemento => {
            elemento.textContent = departamento.nombre;
        });

    // Categoría del departamento

    document.querySelectorAll("[data-categoria]")
        .forEach(elemento => {
            elemento.textContent = departamento.categoria;
        });

    // Lema del departamento

    document.querySelectorAll("[data-lema]")
        .forEach(elemento => {
            elemento.textContent = departamento.lema;
        });

    // Mensaje principal

    document.querySelectorAll("[data-mensaje]")
        .forEach(elemento => {
            elemento.textContent = departamento.mensaje;
        });

    // Mensaje de bienvenida

    document.querySelectorAll("[data-bienvenida]")
        .forEach(elemento => {
            elemento.textContent =
                "Bienvenidos al portal del " +
                departamento.categoria + " " +
                departamento.nombre +
                ", Territorio Central «México».";
        });

    // Descripción de la página

    const descripcion = document.querySelector(
        'meta[name="description"]'
    );

    if (descripcion) {
        descripcion.content =
            "Portal de " + departamento.nombre +
            ", Territorio Central México.";
    }


    // Logotipo del departamento

    document.querySelectorAll("[data-logo]")
        .forEach(imagen => {

            if (departamento.logo) {

                imagen.alt = departamento.nombre;

                imagen.onerror = () => {
                    console.error(
                        "No se encontró el logotipo:",
                        departamento.logo
                    );

                    imagen.style.visibility = "hidden";
                };

                imagen.src =
                    "../../assets/logos/" +
                    encodeURIComponent(departamento.logo);

            } else {

                imagen.style.visibility = "hidden";

            }
        });

    // Logotipo territorial

    document.querySelectorAll("[data-logo-territorial]")
        .forEach(imagen => {

            imagen.alt = "Territorio Central México";

            imagen.src =
                "../los-valientes-de-david/images/LOGO_ESTRELLA.png";

        });

    // Año automático

    document.querySelectorAll("[data-year]")
        .forEach(elemento => {
            elemento.textContent = new Date().getFullYear();
        });

    // Animaciones al desplazarse

    const elementos = document.querySelectorAll(".revelar");

    if ("IntersectionObserver" in window) {

        const observador = new IntersectionObserver(
            (entradas) => {

                entradas.forEach(entrada => {

                    if (entrada.isIntersecting) {

                        entrada.target.classList.remove(
                            "pendiente"
                        );

                        entrada.target.classList.add(
                            "visible"
                        );

                        observador.unobserve(entrada.target);
                    }

                });

            },
            { threshold: 0.1 }
        );

        elementos.forEach(elemento => {

            elemento.classList.add("pendiente");

            observador.observe(elemento);

        });
    }

    // Regresar al portal territorial

    document.querySelectorAll("[data-portal]")
        .forEach(enlace => {

            enlace.href = "../../index.html";

        });

    console.log(
        "Departamento cargado:",
        departamento.nombre
    );

});
