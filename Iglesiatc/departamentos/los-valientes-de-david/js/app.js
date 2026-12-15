
"use strict";

// CONFIGURACIÓN DEL DEPARTAMENTO

const DEPARTAMENTO_ID = 1;

const db = typeof supabaseClient !== "undefined"
  ? supabaseClient
  : null;


// ELEMENTOS DE LA PÁGINA

const churchList = document.querySelector("#church-list");
const visitList = document.querySelector("#visit-list");
const memberList = document.querySelector("#member-list");


// NOMBRE DE LA CONGREGACIÓN

function churchName(church) {

  return church.ubicacion
    ? `${church.nombre} «${church.ubicacion}»`
    : church.nombre;

}


// MOSTRAR IGLESIAS

function renderChurches(churches) {

  churchList.replaceChildren();

  churches.forEach((church, index) => {

    const card = document.createElement("article");
    card.className = "card";

    const number = document.createElement("span");
    number.className = "card-number";

    number.textContent =
      `CONGREGACIÓN ${String(index + 1).padStart(2, "0")}`;

    const heading = document.createElement("h3");
    heading.textContent = churchName(church);

    const link = document.createElement("a");
    link.className = "card-link";

    const identifier =
      church.ubicacion || church.nombre;

    link.href =
      `iglesias.html?iglesia=${encodeURIComponent(identifier)}`;

    link.textContent = "Ver orden de culto →";

    card.append(number, heading, link);

    churchList.append(card);

  });

}


// MOSTRAR INTEGRANTES

function renderMembers(members) {

  memberList.replaceChildren();

  if (!members.length) {

    memberList.textContent =
      "Todavía no hay integrantes registrados.";

    return;

  }

  members.forEach(member => {

    const card = document.createElement("article");
    card.className = "card";

    const label = document.createElement("span");
    label.className = "card-number";

    label.textContent =
      (member.cargo || "Integrante").toUpperCase();

    const heading = document.createElement("h3");
    heading.textContent = member.nombre;

    card.append(label, heading);

    memberList.append(card);

  });

}


// MOSTRAR VISITAS PENDIENTES

function renderVisits(visits, churches) {

  visitList.replaceChildren();

  const pendingVisits = visits
    .filter(visit => visit.estado === "pending")
    .sort((a, b) => a.orden - b.orden);

  if (!pendingVisits.length) {

    const message = document.createElement("p");

    message.className = "note";

    message.textContent = visits.length
      ? "¡Todas las visitas de este ciclo están completadas!"
      : "Todavía no hay visitas programadas.";

    visitList.append(message);

    return;

  }

  pendingVisits.forEach((visit, index) => {

    const church = churches.find(
      item => item.id === visit.iglesia_id
    );

    if (!church) return;

    const row = document.createElement("div");
    row.className = "visit";

    const number = document.createElement("span");
    number.className = "visit-index";

    number.textContent =
      String(index + 1).padStart(2, "0");

    const title = document.createElement("strong");
    title.textContent = churchName(church);

    const status = document.createElement("span");
    status.className = "status";
    status.textContent = "Pendiente";

    row.append(number, title, status);

    visitList.append(row);

  });

}


// VERIFICAR RESULTADOS DE SUPABASE

function checkResult(result) {

  if (result.error) {
    throw result.error;
  }

  return result.data;

}


// CARGAR INFORMACIÓN DEL DEPARTAMENTO

async function loadHome() {

  churchList.textContent = "Cargando iglesias...";
  memberList.textContent = "Cargando integrantes...";
  visitList.textContent = "Cargando visitas...";

  try {

    if (!db) {

      throw new Error(
        "No se pudo conectar con Supabase."
      );

    }

    const [
      churchesResult,
      membersResult,
      cyclesResult
    ] = await Promise.all([

      // Iglesias compartidas por todo el territorio

      db.from("iglesias")
        .select("id,nombre,ubicacion")
        .order("id"),


      // Integrantes exclusivos del departamento

      db.from("integrantes")
        .select("id,nombre,cargo")
        .eq("departamento_id", DEPARTAMENTO_ID)
        .order("id"),


      // Obtener el último ciclo registrado

      db.from("ciclos")
        .select("id,nombre")
        .eq("departamento_id", DEPARTAMENTO_ID)
        .order("id", { ascending: false })
        .limit(1)

    ]);

    const churches = checkResult(churchesResult);
    const members = checkResult(membersResult);
    const cycles = checkResult(cyclesResult);

    renderChurches(churches);
    renderMembers(members);


    // Comprobar si existe un ciclo

    if (!cycles.length) {

      visitList.textContent =
        "Todavía no hay un ciclo registrado.";

      return;

    }

    const cicloActual = cycles[0];


    // Consultar visitas del departamento

    const visitsResult = await db
      .from("visitas_ciclo")
      .select("iglesia_id,orden,estado,fecha,hora")
      .eq("departamento_id", DEPARTAMENTO_ID)
      .eq("ciclo_id", cicloActual.id)
      .order("orden");

    const visits = checkResult(visitsResult);

    renderVisits(visits, churches);

  } catch (error) {

    console.error("Error al cargar Inicio:", error);

    const message =
      "No se pudieron cargar los datos: " +
      (error.message || "Error desconocido");

    if (churchList.textContent === "Cargando iglesias...") {
      churchList.textContent = message;
    }

    if (memberList.textContent === "Cargando integrantes...") {
      memberList.textContent = message;
    }

    visitList.textContent = message;

  }

}


// AÑO DEL PIE DE PÁGINA

const year = document.querySelector("#year");

if (year) {

  year.textContent = new Date().getFullYear();

}


// INICIAR

loadHome();
