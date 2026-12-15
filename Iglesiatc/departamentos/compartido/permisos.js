
"use strict";

(() => {

    const departamentos = {
        "los-valientes-de-david": 1,
        "damas-ruth": 2,
        "hijos-de-abraham": 3,
        "mahanaim": 4,
        "heme-aqui": 5,
        "keley-kodesh": 6
    };

    const carpeta = window.location.pathname
        .split("/")
        .find(nombre => departamentos[nombre]);

    const departamentoId = departamentos[carpeta];

    const estilo = document.createElement("style");

    estilo.textContent = `
        body:not(.edicion-autorizada) #edit-program,
        body:not(.edicion-autorizada) #program-editor,
        body:not(.edicion-autorizada) #visit-form,
        body:not(.edicion-autorizada) [data-move],
        body:not(.edicion-autorizada) [data-remove],
        body:not(.edicion-autorizada) [data-toggle],
        #new-cycle,
        #import-data,
        .file-label,
        body:not(.edicion-autorizada) #export-data {
            display: none !important;
        }

        .sesion-territorial {
            position: fixed;
            bottom: 25px;
            right: 25px;
            z-index: 9999;
            display: flex;
            flex-direction: column;
            gap: 8px;
            padding: 14px 18px;
            background: #ffffff;
            color: #142341;
            border: 1px solid #dce4ef;
            border-radius: 16px;
            box-shadow: 0 8px 30px #00000018;
            font-size: 12px;
        }

        .sesion-territorial button,
        .sesion-territorial a {
            background: #142341;
            color: white;
            border: none;
            border-radius: 20px;
            padding: 9px 16px;
            text-decoration: none;
            text-align: center;
            cursor: pointer;
        }

        .estado-consulta {
            font-size: 13px;
            font-weight: 600;
        }

        @media (max-width: 600px) {
            .sesion-territorial {
                right: 12px;
                bottom: 80px;
            }
        }
    `;

    document.head.appendChild(estilo);


    async function verificarSesion() {

        document.body.classList.remove(
            "edicion-autorizada"
        );

        const anterior = document.querySelector(
            ".sesion-territorial"
        );

        if (anterior) anterior.remove();

        const panel = document.createElement("div");

        panel.className = "sesion-territorial";

        const estado = document.createElement("strong");

        estado.className = "estado-consulta";

        estado.textContent = "Modo de consulta pública";

        panel.appendChild(estado);

        const acceso = document.createElement("a");

        acceso.href = "../../login.html";

        acceso.textContent = "Iniciar sesión";

        panel.appendChild(acceso);

        document.body.appendChild(panel);

        try {

            const { data, error } =
                await supabaseClient.auth.getUser();

            if (error || !data.user) return;

            const { data: perfil, error: errorPerfil } =
                await supabaseClient
                    .from("perfiles")
                    .select(
                        "nombre,rol,departamento_id,activo"
                    )
                    .eq("id", data.user.id)
                    .maybeSingle();

            acceso.remove();

            const salir = document.createElement("button");

            salir.type = "button";

            salir.textContent = "Cerrar sesión";

            salir.addEventListener("click", async () => {

                salir.disabled = true;

                const { error } =
                    await supabaseClient.auth.signOut({
                        scope: "local"
                    });

                if (error) {

                    alert("No se pudo cerrar la sesión.");

                    salir.disabled = false;

                    return;

                }

                window.location.reload();

            });

            panel.appendChild(salir);

            if (errorPerfil || !perfil?.activo) {

                estado.textContent =
                    "Sin permisos de edición";

                return;

            }

            const administrador =
                perfil.rol === "superadmin";

            const encargado =
                perfil.rol === "encargado" &&
                Number(perfil.departamento_id) ===
                departamentoId;

            if (administrador || encargado) {

                document.body.classList.add(
                    "edicion-autorizada"
                );

                estado.textContent = administrador
                    ? "Administrador general"
                    : "Encargado autorizado";

            } else {

                estado.textContent =
                    "Modo de consulta · Otro departamento";

            }

            const nombre = document.createElement("span");

            nombre.textContent = perfil.nombre;

            panel.insertBefore(nombre, salir);

        } catch (error) {

            console.error(
                "Error al verificar permisos:",
                error
            );

        }

    }

    document.addEventListener(
        "DOMContentLoaded",
        verificarSesion
    );

})();
