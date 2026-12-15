
"use strict";

// CONFIGURACIÓN DEL DEPARTAMENTO

const DEPARTAMENTO_ID = 1;

const db = typeof supabaseClient !== "undefined"
  ? supabaseClient
  : null;


// ELEMENTOS DE LA PÁGINA

const directory = document.querySelector("#directory");
const search = document.querySelector("#buscar-iglesia");
const programTitle = document.querySelector("#program-church");
const steps = document.querySelector("#program-steps");
const count = document.querySelector("#search-count");
const empty = document.querySelector("#empty-result");
const editor = document.querySelector("#program-editor");
const editorRows = document.querySelector("#editor-rows");
const status = document.querySelector("#editor-status");
const editButton = document.querySelector("#edit-program");


// VARIABLES

let churches = [];
let members = [];
let current = null;
let cycleId = null;
let entries = [];
let busy = false;
let puedeEditar = false;

editButton.hidden = true;
editor.hidden = true;


// VERIFICAR PERMISOS

async function cargarPermisos() {

  const { data, error } = await db.auth.getUser();

  if (error || !data.user) return;

  const perfil = requireSuccess(
    await db.from("perfiles")
      .select("rol,departamento_id,activo")
      .eq("id", data.user.id)
      .maybeSingle()
  );

  puedeEditar = Boolean(

    perfil?.activo && (

      perfil.rol === "superadmin" ||

      (
        perfil.rol === "encargado" &&
        Number(perfil.departamento_id) === DEPARTAMENTO_ID
      )

    )

  );

}


// FUNCIONES AUXILIARES

const friendly = church => church.ubicacion

  ? `${church.nombre} «${church.ubicacion}»`

  : church.nombre;


function message(value, isError = false) {

  status.textContent = value;

  status.style.color = isError ? "#b42318" : "";

}


function requireSuccess(result) {

  if (result.error) throw result.error;

  return result.data;

}


function setBusy(value) {

  busy = value;

  editor.querySelectorAll(
    "button, input, select"
  ).forEach(el => {

    el.disabled = value || !puedeEditar;

  });

  editButton.disabled =
    value || !puedeEditar || !cycleId;

  if (!value && puedeEditar) {

    renderEditor();

  }

}


// CONSULTAR ACTIVIDADES

async function loadEntries() {

  if (!current || !cycleId) {

    entries = [];

    return;

  }

  entries = requireSuccess(

    await db.from("actividades_programa")
      .select("id,iglesia_id,nombre,orden,integrante_id")
      .eq("departamento_id", DEPARTAMENTO_ID)
      .eq("ciclo_id", cycleId)
      .eq("iglesia_id", current.id)
      .order("orden")

  );

}


// NOMBRE DEL RESPONSABLE

function memberName(id) {

  return members.find(
    m => m.id === id
  )?.nombre || "Sin responsable";

}


// MOSTRAR ORDEN DE CULTO

function renderProgram() {

  programTitle.textContent = friendly(current);

  steps.replaceChildren();

  if (!entries.length) {

    const li = document.createElement("li");

    li.textContent = !cycleId

      ? "Todavía no hay un ciclo registrado."

      : puedeEditar

        ? "Todavía no hay actividades. Pulsa «Editar orden de culto» para agregar una."

        : "Todavía no hay actividades programadas.";

    steps.append(li);

  }

  entries.forEach((entry, i) => {

    const li = document.createElement("li");

    li.className = "program-step";

    const number = document.createElement("span");

    number.className = "step-number";

    number.textContent =
      String(i + 1).padStart(2, "0");

    const details = document.createElement("div");

    details.className = "step-details";

    const activity = document.createElement("strong");

    activity.textContent = entry.nombre;

    const person = document.createElement("span");

    person.textContent =
      memberName(entry.integrante_id);

    details.append(activity, person);

    li.append(number, details);

    steps.append(li);

  });

}


// CREAR BOTONES

function makeButton(
  text,
  handler,
  className = "button button-small"
) {

  const button = document.createElement("button");

  button.type = "button";

  button.className = className;

  button.textContent = text;

  button.addEventListener("click", handler);

  return button;

}


// EJECUTAR CAMBIOS

async function execute(action, successText) {

  if (busy || !puedeEditar || !cycleId || !current) {

    return;

  }

  setBusy(true);

  message("Guardando cambios en Supabase…");

  try {

    await action();

    await loadEntries();

    renderProgram();

    message(successText);

  } catch (error) {

    console.error(error);

    message(

      `No se pudo guardar: ${error.message || "Error desconocido"}`,

      true

    );

    try {

      await loadEntries();

      renderProgram();

    } catch (_) {}

  } finally {

    setBusy(false);

  }

}


// ACTUALIZAR ACTIVIDAD

async function actualizarActividad(id, valores) {

  return requireSuccess(

    await db.from("actividades_programa")
      .update(valores)
      .eq("id", id)
      .eq("departamento_id", DEPARTAMENTO_ID)
      .eq("ciclo_id", cycleId)
      .eq("iglesia_id", current.id)
      .select("id")
      .single()

  );

}


// MOSTRAR EDITOR

function renderEditor() {

  editorRows.replaceChildren();

  if (!puedeEditar || !cycleId) return;

  entries.forEach((entry, index) => {

    const row = document.createElement("div");

    row.className = "editor-item";

    const heading = document.createElement("strong");

    heading.textContent = `Actividad ${index + 1}`;

    const name = document.createElement("input");

    name.type = "text";

    name.value = entry.nombre;

    name.maxLength = 160;

    name.className = "search-input";

    name.setAttribute(
      "aria-label",
      `Nombre de actividad ${index + 1}`
    );


    // SELECCIONAR RESPONSABLE

    const person = document.createElement("select");

    person.className = "search-input";

    person.setAttribute(
      "aria-label",
      `Responsable de actividad ${index + 1}`
    );

    person.add(
      new Option("Sin responsable", "")
    );

    members.forEach(member => {

      person.add(
        new Option(member.nombre, String(member.id))
      );

    });

    person.value = entry.integrante_id == null

      ? ""

      : String(entry.integrante_id);


    // BOTONES DE EDICIÓN

    const actions = document.createElement("div");

    actions.className = "editor-actions";


    // GUARDAR ACTIVIDAD

    const save = makeButton(
      "Guardar actividad",
      () => {

        const value = name.value.trim();

        if (!value) {

          message(
            "Escribe un nombre para la actividad.",
            true
          );

          return;

        }

        execute(async () => {

          await actualizarActividad(entry.id, {

            nombre: value,

            integrante_id: person.value

              ? Number(person.value)

              : null

          });

        }, "Actividad actualizada para todos.");

      }
    );


    // CAMBIAR POSICIÓN

    const up = makeButton(
      "↑",
      () => move(entry, -1)
    );

    const down = makeButton(
      "↓",
      () => move(entry, 1)
    );

    up.title = "Subir actividad";

    down.title = "Bajar actividad";

    up.disabled = index === 0 || busy;

    down.disabled =
      index === entries.length - 1 || busy;


    // ELIMINAR ACTIVIDAD

    const remove = makeButton(
      "Quitar",
      () => {

        if (!puedeEditar || busy) return;

        if (!window.confirm(

          `¿Quitar «${entry.nombre}» de ${friendly(current)}?`

        )) return;

        execute(async () => {

          requireSuccess(

            await db.from("actividades_programa")
              .delete()
              .eq("id", entry.id)
              .eq("departamento_id", DEPARTAMENTO_ID)
              .eq("ciclo_id", cycleId)
              .eq("iglesia_id", current.id)
              .select("id")
              .single()

          );

        }, "Actividad eliminada del programa.");

      }
    );

    actions.append(save, up, down, remove);

    row.append(heading, name, person, actions);

    editorRows.append(row);

  });

}


// CAMBIAR ORDEN DE ACTIVIDADES

async function move(entry, direction) {

  if (!puedeEditar || busy) return;

  const index = entries.findIndex(
    e => e.id === entry.id
  );

  const other = entries[index + direction];

  if (!other) return;

  // Pendiente: implementar intercambio atómico
  // de posiciones mediante una función SQL.

  message(

    "El cambio de orden se habilitará cuando terminemos la configuración de seguridad.",

    true

  );

}


// SELECCIONAR CONGREGACIÓN

async function selectChurch(church, scroll = true) {

  if (busy) return;

  current = church;

  editor.hidden = true;

  editButton.textContent = "Editar orden de culto";

  message("");

  programTitle.textContent = friendly(church);

  steps.replaceChildren();

  const loading = document.createElement("li");

  loading.textContent = "Cargando programa…";

  steps.append(loading);

  setBusy(true);

  try {

    await loadEntries();

    renderProgram();

    editButton.hidden = !puedeEditar || !cycleId;

  } catch (error) {

    console.error(error);

    entries = [];

    editButton.hidden = true;

    steps.replaceChildren();

    const li = document.createElement("li");

    li.textContent =
      "No se pudo cargar el programa. Revisa los permisos de Supabase.";

    steps.append(li);

  } finally {

    setBusy(false);

  }


  // MARCAR IGLESIA SELECCIONADA

  document.querySelectorAll(".church-card")
    .forEach(card => {

      const selected =
        String(card.dataset.id) === String(church.id);

      card.classList.toggle("is-selected", selected);

      card.querySelector("button")
        .setAttribute("aria-pressed", String(selected));

    });


  // ACTUALIZAR DIRECCIÓN

  const slug = church.ubicacion || church.nombre;

  history.replaceState(

    null,

    "",

    `${location.pathname}?iglesia=${encodeURIComponent(slug)}${scroll ? "#orden-culto" : ""}`

  );

  if (scroll) {

    document.querySelector("#orden-culto")
      .scrollIntoView({

        behavior: "smooth",

        block: "start"

      });

  }

}


// MOSTRAR DIRECTORIO DE IGLESIAS

function renderDirectory() {

  directory.replaceChildren();

  const query =
    search.value.trim().toLocaleLowerCase("es");

  const found = churches.filter(c =>

    friendly(c)
      .toLocaleLowerCase("es")
      .includes(query)

  );

  found.forEach(church => {

    const card = document.createElement("article");

    card.className = "card church-card";

    card.dataset.id = church.id;

    const number = document.createElement("span");

    number.className = "card-number";

    number.textContent =

      `CONGREGACIÓN ${String(church.position).padStart(2, "0")}`;

    const title = document.createElement("h3");

    title.textContent = friendly(church);

    const button = makeButton(

      "Ver orden de culto →",

      () => selectChurch(church),

      "card-link card-button"

    );

    button.setAttribute("aria-pressed", "false");

    card.append(number, title, button);

    directory.append(card);

  });

  count.textContent =

    `${found.length} ${found.length === 1 ? "iglesia encontrada" : "iglesias encontradas"}`;

  empty.hidden = found.length !== 0;

  document.querySelectorAll(".church-card")
    .forEach(card => {

      const selected = current &&

        String(card.dataset.id) === String(current.id);

      card.classList.toggle(
        "is-selected",
        Boolean(selected)
      );

      card.querySelector("button").setAttribute(

        "aria-pressed",

        String(Boolean(selected))

      );

    });

}


// ABRIR Y CERRAR EDITOR

editButton.addEventListener("click", () => {

  if (!puedeEditar || busy || !cycleId) return;

  editor.hidden = !editor.hidden;

  editButton.textContent = editor.hidden

    ? "Editar orden de culto"

    : "Cerrar editor";

  if (!editor.hidden) {

    renderEditor();

  }

});


// AGREGAR ACTIVIDAD

document.querySelector("#add-activity")
  .addEventListener("click", () => {

    if (!puedeEditar || busy || !cycleId || !current) {

      return;

    }

    const nameInput =
      document.querySelector("#new-activity-name");

    const memberSelect =
      document.querySelector("#new-activity-person");

    const name = nameInput.value.trim();

    if (!name) {

      message(
        "Escribe el nombre de la nueva actividad.",
        true
      );

      return;

    }

    execute(async () => {

      const nextOrder =

        Math.max(0, ...entries.map(e => e.orden)) + 1;

      requireSuccess(

        await db.from("actividades_programa")
          .insert({

            departamento_id: DEPARTAMENTO_ID,

            ciclo_id: cycleId,

            iglesia_id: current.id,

            nombre: name,

            orden: nextOrder,

            integrante_id: memberSelect.value

              ? Number(memberSelect.value)

              : null

          })
          .select("id")
          .single()

      );

      nameInput.value = "";

    }, "Nueva actividad agregada y guardada.");

  });


// BUSCADOR

search.addEventListener("input", renderDirectory);


// IMPRIMIR PROGRAMA

document.querySelector("#print-program")
  .addEventListener("click", () => window.print());


// AÑO DEL PIE DE PÁGINA

document.querySelector("#year").textContent =

  new Date().getFullYear();


// INICIALIZAR PÁGINA

async function init() {

  count.textContent = "Cargando congregaciones…";

  try {

    if (!db) {

      throw new Error(
        "No se cargó la configuración de Supabase."
      );

    }

    await cargarPermisos();

    const [
      churchResult,
      cycleResult,
      memberResult
    ] = await Promise.all([


      // IGLESIAS COMPARTIDAS

      db.from("iglesias")
        .select("id,nombre,ubicacion")
        .order("id"),


      // ÚLTIMO CICLO DEL DEPARTAMENTO

      db.from("ciclos")
        .select("id,nombre")
        .eq("departamento_id", DEPARTAMENTO_ID)
        .order("id", { ascending: false })
        .limit(1),


      // INTEGRANTES DEL DEPARTAMENTO

      db.from("integrantes")
        .select("id,nombre,cargo")
        .eq("departamento_id", DEPARTAMENTO_ID)
        .order("id")

    ]);

    requireSuccess(churchResult);

    requireSuccess(cycleResult);

    requireSuccess(memberResult);

    cycleId = cycleResult.data[0]?.id ?? null;

    members = memberResult.data;

    churches = churchResult.data.map((c, i) => ({

      ...c,

      position: i + 1

    }));

    renderDirectory();

    if (!churches.length) {

      throw new Error(
        "No hay iglesias registradas."
      );

    }


    // CONGREGACIÓN INICIAL

    const param =

      new URLSearchParams(location.search)
        .get("iglesia");

    const initial = churches.find(c =>

      (c.ubicacion || c.nombre)
        .toLocaleLowerCase("es") ===

      param?.toLocaleLowerCase("es")

    ) || churches[0];


    // CARGAR RESPONSABLES

    const addPerson =

      document.querySelector("#new-activity-person");

    addPerson.replaceChildren();

    addPerson.add(
      new Option("Sin responsable", "")
    );

    members.forEach(member => {

      addPerson.add(

        new Option(member.nombre, String(member.id))

      );

    });

    await selectChurch(initial, false);

  } catch (error) {

    console.error(error);

    editButton.hidden = true;

    editor.hidden = true;

    count.textContent =

      `No se pudieron cargar los datos: ${error.message}`;

    programTitle.textContent = "Datos no disponibles";

  }

}

init();
