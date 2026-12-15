
"use strict";

const form = document.getElementById("login-form");
const emailInput = document.getElementById("email");
const passwordInput = document.getElementById("password");
const loginButton = document.getElementById("login-button");
const loginMessage = document.getElementById("login-message");
const togglePassword = document.getElementById("toggle-password");


// MOSTRAR Y OCULTAR CONTRASEÑA

togglePassword.addEventListener("click", () => {

    const mostrar = passwordInput.type === "password";

    passwordInput.type = mostrar ? "text" : "password";

    togglePassword.textContent = mostrar
        ? "Ocultar"
        : "Mostrar";

    togglePassword.setAttribute("aria-pressed", mostrar);

});


// MOSTRAR MENSAJES

function mostrarMensaje(texto, correcto = false) {

    loginMessage.textContent = texto;

    loginMessage.classList.toggle("success", correcto);

}


// PREPARAR FORMULARIO SIN INICIO AUTOMÁTICO

async function prepararLogin() {

    loginButton.disabled = true;

    try {

        const { error } = await supabaseClient.auth.signOut({
            scope: "local"
        });

        if (error) throw error;

        form.reset();

        passwordInput.type = "password";

        togglePassword.textContent = "Mostrar";

        togglePassword.setAttribute("aria-pressed", "false");

        mostrarMensaje("");

    } catch (error) {

        console.error(error);

        mostrarMensaje(
            "No se pudo cerrar la sesión anterior."
        );

        return;

    }

    loginButton.disabled = false;

}

prepararLogin();


// IDENTIFICAR PERFIL Y REDIRIGIR

async function redirigirUsuario(usuario) {

    const { data: perfil, error } =
        await supabaseClient
            .from("perfiles")
            .select("id,nombre,rol,departamento_id,activo")
            .eq("id", usuario.id)
            .single();

    if (error || !perfil || !perfil.activo) {

        await supabaseClient.auth.signOut({
            scope: "local"
        });

        mostrarMensaje(
            "Tu cuenta no tiene acceso autorizado."
        );

        return;

    }


    // ADMINISTRADOR GENERAL

    if (perfil.rol === "superadmin") {

        mostrarMensaje(
            "Bienvenido, Administrador General.",
            true
        );

        window.location.replace("admin/index.html");

        return;

    }


    // ENCARGADO DE DEPARTAMENTO

    if (perfil.rol === "encargado") {

        const { data: departamento, error: deptError } =
            await supabaseClient
                .from("departamentos")
                .select("nombre,slug")
                .eq("id", perfil.departamento_id)
                .eq("activo", true)
                .single();

        if (deptError || !departamento) {

            await supabaseClient.auth.signOut({
                scope: "local"
            });

            mostrarMensaje(
                "No se encontró un departamento activo."
            );

            return;

        }

        mostrarMensaje(
            "Bienvenido a " + departamento.nombre,
            true
        );

        window.location.replace(
            "departamentos/" +
            encodeURIComponent(departamento.slug) +
            "/index.html"
        );

        return;

    }


    // ROL NO AUTORIZADO

    await supabaseClient.auth.signOut({
        scope: "local"
    });

    mostrarMensaje("Rol de usuario no autorizado.");

}


// INICIAR SESIÓN MANUALMENTE

form.addEventListener("submit", async (event) => {

    event.preventDefault();

    if (loginButton.disabled) return;

    loginButton.disabled = true;

    loginButton.textContent = "Verificando acceso...";

    mostrarMensaje("");

    try {

        const { data, error } =
            await supabaseClient.auth.signInWithPassword({

                email: emailInput.value.trim(),

                password: passwordInput.value

            });

        if (error) {

            mostrarMensaje(
                "Correo electrónico o contraseña incorrectos."
            );

            return;

        }

        await redirigirUsuario(data.user);

    } catch (error) {

        console.error(error);

        await supabaseClient.auth.signOut({
            scope: "local"
        });

        mostrarMensaje(
            "Ocurrió un error de conexión."
        );

    } finally {

        loginButton.disabled = false;

        loginButton.textContent = "Iniciar sesión";

    }

});
