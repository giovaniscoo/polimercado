const SUPABASE_URL = 'https://samlcszygcynpljpqeyd.supabase.co'; 
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNhbWxjc3p5Z2N5bnBsanBxZXlkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTE4MzMyMjUsImV4cCI6MjEwNzQwOTIyNX0.ew3LLakwlfwHEIfYTvMZohKPy0M7TTCb76CFsWAzoEU'; 

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// Variables de estado
let currentProducts = [];
let currentSchoolId = 0;
let currentSchoolName = "";
let selectedProductForPurchase = null;

// Catálogo y configuración 
const logos = {
    "CICS Milpa Alta": "https://ipn.mx/assets/files/saes/img/ns/cics-ma.png",
    "CICS Santo Tomás": "https://cics-sto.ipn.mx/assets/files/cicssto/img/conocenos/logocicsstf.png",
    "ENBA": "https://ipn.mx/assets/files/saes/img/ns/enba.png",
    "ENCB Santo Tomás": "https://ipn.mx/assets/files/saes/img/ns/encb.png",
    "ENCB Zacatenco": "https://ipn.mx/assets/files/saes/img/ns/encb.png",
    "ENMH": "https://ipn.mx/assets/files/saes/img/ns/enmh.png",
    "ESCA Santo Tomás": "https://ipn.mx/assets/files/saes/img/ns/esca-sto.png",
    "ESCA Tepepan": "https://ipn.mx/assets/files/saes/img/ns/esca-tep.png",
    "ESCOM": "https://www.escom.ipn.mx/images/conocenos/escudoESCOM.png",
    "ESE": "https://ipn.mx/assets/files/saes/img/ns/ese.png",
    "ESEO": "https://ipn.mx/assets/files/saes/img/ns/eseo.png",
    "ESFM": "https://ipn.mx/assets/files/saes/img/ns/esfm.png",
    "ESIA Tecamachalco": "https://ipn.mx/assets/files/saes/img/ns/esia-tec.png",
    "ESIA Ticomán": "https://ipn.mx/assets/files/saes/img/ns/esia-tec.png",
    "ESIA Zacatenco": "https://ipn.mx/assets/files/saes/img/ns/esia-tec.png",
    "ESIME Azcapotzalco": "https://ipn.mx/assets/files/saes/img/ns/esime-azc.png",
    "ESIME Culhuacán": "https://ipn.mx/assets/files/saes/img/ns/esime-azc.png",
    "ESIME Ticomán": "https://ipn.mx/assets/files/saes/img/ns/esime-tic.png",
    "ESIME Zacatenco": "https://ipn.mx/assets/files/saes/img/ns/esime-azc.png",
    "ESIQUIE": "https://ipn.mx/assets/files/saes/img/ns/esiqie.png",
    "ESIT": "https://ipn.mx/assets/files/saes/img/ns/esit.png",
    "ESM": "https://ipn.mx/assets/files/saes/img/ns/esm.png",
    "EST": "https://ipn.mx/assets/files/saes/img/ns/est.png",
    "UPIBI": "https://ipn.mx/assets/files/saes/img/ns/upiibi.png",
    "UPIICSA": "https://ipn.mx/assets/files/saes/img/ns/upiicsa.png",
    "UPIITA": "https://ipn.mx/assets/files/saes/img/ns/upiita.png"
};
const schools = Object.keys(logos);

// Utilidad para escapar HTML
function escapeHtml(str) {
    if (str === null || str === undefined) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

// 1. RENDERIZADO INDEX.HTML
export function renderSchoolsGrid() {
    const grid = document.getElementById('schools-container');
    if (!grid) return;

    schools.forEach(school => {
        const card = document.createElement('a');
        card.href = `escuela.html?escuela=${encodeURIComponent(school)}`;
        card.className = 'school-card';
        const imgSrc = logos[school] || "https://upload.wikimedia.org/wikipedia/commons/f/f8/Logo_Instituto_Polit%C3%A9cnico_Nacional.png";

        card.innerHTML = `
            <div class="school-img-placeholder">
                <img src="${imgSrc}" alt="Logo ${escapeHtml(school)}">
            </div>
            <h3>${escapeHtml(school)}</h3>
        `;
        grid.appendChild(card);
    });
}

// 2. INICIALIZACIÓN ESCUELA.HTML
export async function initSchoolPage() {
    const params = new URLSearchParams(window.location.search);
    const schoolParam = params.get('escuela');

    if (!schoolParam) {
        window.location.href = 'index.html';
        return;
    }

    currentSchoolName = schoolParam;
    document.getElementById('page-title').textContent = `📍 ${currentSchoolName}`;
    document.getElementById('nav-school-name').textContent = currentSchoolName;
    document.getElementById('buyer-title').textContent = `Mercado de ${currentSchoolName}`;

    // Obtener el ID de la escuela desde la base de datos
    const { data, error } = await supabase
        .from('escuela')
        .select('id_escuela')
        .eq('nombre', currentSchoolName)
        .single();

    if (error || !data) {
        alert("Escuela no encontrada en la base de datos.");
        return;
    }
    currentSchoolId = data.id_escuela;

    // Conectar el formulario de vendedor
    const sellerForm = document.getElementById('seller-form');
    if (sellerForm) {
        sellerForm.addEventListener('submit', handleProductSubmit);
    }

    // Conectar el formulario de compra del modal
    const purchaseForm = document.getElementById('purchase-form');
    if (purchaseForm) {
        purchaseForm.addEventListener('submit', handlePurchaseSubmit);
    }
}

// Alternar campos Boleta vs Número de Empleado (Vendedor y Comprador)
window.toggleSellerRoleFields = function() {
    const role = document.getElementById('seller-role').value;
    const studentFields = document.getElementById('seller-student-fields');
    const staffFields = document.getElementById('seller-staff-fields');
    const boletaInput = document.getElementById('seller-boleta');
    const carreraInput = document.getElementById('seller-carrera');
    const empleadoInput = document.getElementById('seller-num-empleado');
    const deptoInput = document.getElementById('seller-departamento');

    if (role === 'estudiante') {
        studentFields.style.display = 'block';
        staffFields.style.display = 'none';
        boletaInput.required = true;
        carreraInput.required = true;
        empleadoInput.required = false;
        deptoInput.required = false;
    } else {
        studentFields.style.display = 'none';
        staffFields.style.display = 'block';
        boletaInput.required = false;
        carreraInput.required = false;
        empleadoInput.required = true;
        deptoInput.required = true;
    }
};

window.toggleBuyerRoleFields = function() {
    const role = document.getElementById('buyer-role').value;
    const studentFields = document.getElementById('buyer-student-fields');
    const staffFields = document.getElementById('buyer-staff-fields');
    const boletaInput = document.getElementById('buyer-boleta');
    const carreraInput = document.getElementById('buyer-carrera');
    const empleadoInput = document.getElementById('buyer-num-empleado');
    const deptoInput = document.getElementById('buyer-departamento');

    if (role === 'estudiante') {
        studentFields.style.display = 'block';
        staffFields.style.display = 'none';
        boletaInput.required = true;
        carreraInput.required = true;
        empleadoInput.required = false;
        deptoInput.required = false;
    } else {
        studentFields.style.display = 'none';
        staffFields.style.display = 'block';
        boletaInput.required = false;
        carreraInput.required = false;
        empleadoInput.required = true;
        deptoInput.required = true;
    }
};

// Helper relacional: Inserta/recupera CLIENTE y registra su subtipo (ESTUDIANTE o DOCENTE_ADMINISTRATIVO)
async function upsertClienteConSubtipo({ nombre, telefono, idEscuela, role, boleta, carrera, numEmpleado, departamento }) {
    let idCliente;
    const { data: existingClient } = await supabase
        .from('cliente')
        .select('id_cliente')
        .eq('telefono_whatsapp', telefono)
        .maybeSingle();

    if (existingClient) {
        idCliente = existingClient.id_cliente;
    } else {
        const { data: newClient, error: clientError } = await supabase
            .from('cliente')
            .insert([{
                nombre: nombre,
                telefono_whatsapp: telefono,
                id_escuela: idEscuela
            }])
            .select()
            .single();

        if (clientError) {
            throw new Error("Error al registrar cliente: " + clientError.message);
        }
        idCliente = newClient.id_cliente;
    }

    if (role === 'estudiante') {
        const { error: estError } = await supabase
            .from('estudiante')
            .upsert([{
                id_cliente: idCliente,
                boleta: boleta.trim(),
                carrera: carrera.trim()
            }], { onConflict: 'id_cliente' });

        if (estError) {
            throw new Error("Error al registrar datos de estudiante (boleta): " + estError.message);
        }
    } else {
        const { error: docError } = await supabase
            .from('docente_administrativo')
            .upsert([{
                id_cliente: idCliente,
                num_empleado: numEmpleado.trim(),
                departamento: departamento.trim()
            }], { onConflict: 'id_cliente' });

        if (docError) {
            throw new Error("Error al registrar datos de docente/administrativo: " + docError.message);
        }
    }

    return idCliente;
}

// 3. VISTA DE VENDEDOR
async function handleProductSubmit(e) {
    e.preventDefault();
    const submitBtn = e.target.querySelector('button[type="submit"]');
    const originalText = submitBtn.innerText;
    submitBtn.innerText = "Publicando... ⏳";
    submitBtn.disabled = true;

    try {
        const fileInput = document.getElementById('prod-img');
        const file = fileInput.files[0];

        const sellerRole = document.getElementById('seller-role').value;
        const sellerName = document.getElementById('seller-name').value.trim();
        const sellerPhone = document.getElementById('seller-phone').value.trim();
        const sellerBoleta = document.getElementById('seller-boleta').value;
        const sellerCarrera = document.getElementById('seller-carrera').value;
        const sellerNumEmpleado = document.getElementById('seller-num-empleado').value;
        const sellerDepartamento = document.getElementById('seller-departamento').value;

        const name = document.getElementById('prod-name').value.trim();
        const category = document.getElementById('prod-category').value;
        const price = parseFloat(document.getElementById('prod-price').value);
        const stock = parseInt(document.getElementById('prod-stock').value, 10);
        const global = document.getElementById('prod-global').checked;

        // A) Insertar o recuperar CLIENTE y su subtipo (ESTUDIANTE / DOCENTE_ADMINISTRATIVO)
        const idCliente = await upsertClienteConSubtipo({
            nombre: sellerName,
            telefono: sellerPhone,
            idEscuela: currentSchoolId,
            role: sellerRole,
            boleta: sellerBoleta,
            carrera: sellerCarrera,
            numEmpleado: sellerNumEmpleado,
            departamento: sellerDepartamento
        });

        // B) Subir imagen
        let publicImageUrl = "https://via.placeholder.com/180?text=Sin+Foto";
        if (file) {
            const fileName = `${Date.now()}_${file.name}`;
            const { error: uploadError } = await supabase.storage.from('productos').upload(fileName, file);
            if (uploadError) throw uploadError;

            const { data: urlData } = supabase.storage.from('productos').getPublicUrl(fileName);
            publicImageUrl = urlData.publicUrl;
        }

        // C) Insertar PRODUCTO (vinculado a Cliente y Escuela)
        const { error: insertError } = await supabase.from('producto').insert([{
            nombre: name,
            categoria: category,
            precio_venta: price,
            stock_disponible: stock,
            es_global: global,
            imagen_url: publicImageUrl,
            id_escuela: currentSchoolId,
            id_vendedor: idCliente
        }]);

        if (insertError) throw insertError;

        alert("¡Producto y datos de identificación IPN registrados exitosamente!");
        e.target.reset();
        window.toggleSellerRoleFields();

    } catch (err) {
        console.error(err);
        alert(err.message);
    } finally {
        submitBtn.innerText = originalText;
        submitBtn.disabled = false;
    }
}

// 4. VISTA DE COMPRADOR Y RENDERIZADO
window.triggerBuyerView = async function() {
    const grid = document.getElementById('products-container');
    grid.innerHTML = '<p style="grid-column: 1/-1; text-align:center;">Cargando productos del servidor... 🔄</p>';

    try {
        const { data: productosData, error } = await supabase
            .from('producto')
            .select(`
                *,
                escuela ( nombre ),
                cliente!id_vendedor (
                    telefono_whatsapp,
                    nombre,
                    estudiante ( boleta, carrera ),
                    docente_administrativo ( num_empleado, departamento )
                )
            `)
            .or(`id_escuela.eq.${currentSchoolId},es_global.eq.true`)
            .order('creado_en', { ascending: false });

        if (error) throw error;

        currentProducts = productosData;
        renderProductGrid(currentProducts);
    } catch (err) {
        console.error("Error al obtener productos:", err);
        grid.innerHTML = '<p style="text-align:center; color: red;">Error al cargar el catálogo.</p>';
    }
};

function getSellerBadgeText(cliente) {
    if (!cliente) return 'Vendedor IPN';
    const est = Array.isArray(cliente.estudiante) ? cliente.estudiante[0] : cliente.estudiante;
    const doc = Array.isArray(cliente.docente_administrativo) ? cliente.docente_administrativo[0] : cliente.docente_administrativo;

    if (est && est.boleta) {
        return `👤 ${escapeHtml(cliente.nombre)} · Boleta: ${escapeHtml(est.boleta)}`;
    }
    if (doc && doc.num_empleado) {
        return `👤 ${escapeHtml(cliente.nombre)} · Empleado: ${escapeHtml(doc.num_empleado)}`;
    }
    return `👤 ${escapeHtml(cliente.nombre)}`;
}

function renderProductGrid(products) {
    const grid = document.getElementById('products-container');
    if (!grid) return;
    grid.innerHTML = '';

    if (!products || products.length === 0) {
        grid.innerHTML = '<p style="grid-column: 1/-1; text-align:center;">No hay productos disponibles por el momento.</p>';
        return;
    }

    products.forEach(p => {
        const card = document.createElement('div');
        card.className = 'product-card';
        const schoolName = p.escuela ? p.escuela.nombre : 'Desconocida';
        const isGlobalString = (p.es_global && schoolName !== currentSchoolName) ? '(Envío Global)' : '';
        const sellerBadge = getSellerBadgeText(p.cliente);

        card.innerHTML = `
            <div class="product-img">
                <img src="${escapeHtml(p.imagen_url)}" alt="Producto" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div class="product-info">
                <span class="badge">${escapeHtml(p.categoria)}</span>
                <h3>${escapeHtml(p.nombre)}</h3>
                <p style="margin: 0 0 5px 0; font-weight: bold; color: var(--guinda);">$${p.precio_venta} MXN</p>
                <p style="margin: 0 0 4px 0; font-size: 0.85rem; color: #444;">
                    ${sellerBadge}
                </p>
                <p style="margin: 0; font-size: 0.85rem; color: #666;">
                    📍 ${escapeHtml(schoolName)} ${isGlobalString}
                </p>
                <div class="product-footer">
                    <span class="stock">${p.stock_disponible} disp.</span>
                    <button class="btn buy-btn" style="width: 100%; margin-top: 10px;">
                        Comprar / Contactar
                    </button>
                </div>
            </div>
        `;

        const buyBtn = card.querySelector('.buy-btn');
        buyBtn.addEventListener('click', () => window.openPurchaseModal(p));

        grid.appendChild(card);
    });
}

window.filterProducts = function() {
    const cat = document.getElementById('filter-category').value;
    let filtered = currentProducts;
    if (cat !== "All") {
        filtered = currentProducts.filter(p => p.categoria === cat);
    }
    renderProductGrid(filtered);
};

// 5. REGISTRO DE COMPRA (MODAL CON BOLETA / NÚMERO DE EMPLEADO)
window.openPurchaseModal = function(product) {
    selectedProductForPurchase = product;
    const modal = document.getElementById('purchase-modal');
    const summary = document.getElementById('purchase-summary');
    summary.textContent = `Artículo: ${product.nombre} ($${product.precio_venta} MXN)`;
    modal.style.display = 'flex';
    window.toggleBuyerRoleFields();
};

window.closePurchaseModal = function() {
    const modal = document.getElementById('purchase-modal');
    modal.style.display = 'none';
    selectedProductForPurchase = null;
};

async function handlePurchaseSubmit(e) {
    e.preventDefault();
    if (!selectedProductForPurchase) return;

    const btn = document.getElementById('confirm-purchase-btn');
    const originalText = btn.innerText;
    btn.innerText = "Procesando... ⏳";
    btn.disabled = true;

    try {
        const buyerRole = document.getElementById('buyer-role').value;
        const buyerName = document.getElementById('buyer-name').value.trim();
        const buyerPhone = document.getElementById('buyer-phone').value.trim();
        const buyerBoleta = document.getElementById('buyer-boleta').value;
        const buyerCarrera = document.getElementById('buyer-carrera').value;
        const buyerNumEmpleado = document.getElementById('buyer-num-empleado').value;
        const buyerDepartamento = document.getElementById('buyer-departamento').value;

        const id_producto = selectedProductForPurchase.id_producto;
        const nombre_prod = selectedProductForPurchase.nombre;
        const precio = selectedProductForPurchase.precio_venta;
        const vendedor_whatsapp = selectedProductForPurchase.cliente ? selectedProductForPurchase.cliente.telefono_whatsapp : '';

        // A) Insertar/Buscar Cliente Comprador + Subtipo (Estudiante o Docente/Administrativo)
        const idComprador = await upsertClienteConSubtipo({
            nombre: buyerName,
            telefono: buyerPhone,
            idEscuela: currentSchoolId,
            role: buyerRole,
            boleta: buyerBoleta,
            carrera: buyerCarrera,
            numEmpleado: buyerNumEmpleado,
            departamento: buyerDepartamento
        });

        // B) Insertar COMPRA
        const { data: nuevaCompra, error: compraErr } = await supabase.from('compra').insert([{
            monto_total: precio,
            estado_pago: 'Pendiente',
            metodo_pago: 'Acuerdo con vendedor',
            id_cliente: idComprador
        }]).select().single();
        if (compraErr) throw compraErr;

        // C) Insertar DETALLE_COMPRA
        const { error: detalleErr } = await supabase.from('detalle_compra').insert([{
            id_compra: nuevaCompra.id_compra,
            num_renglon: 1,
            id_producto: id_producto,
            cantidad: 1,
            precio_unitario: precio
        }]);
        if (detalleErr) throw detalleErr;

        const identificador = buyerRole === 'estudiante'
            ? `Boleta ${buyerBoleta.trim()}`
            : `No. Empleado ${buyerNumEmpleado.trim()}`;

        alert(`¡Compra registrada exitosamente bajo el folio #${nuevaCompra.id_compra}! Redirigiendo a WhatsApp...`);
        e.target.reset();
        window.closePurchaseModal();

        // D) Redirigir al WhatsApp del vendedor
        const mensaje = `Hola, vengo de PoliMercado (${identificador}). Me interesa tu producto: ${nombre_prod}. Mi folio de compra es el #${nuevaCompra.id_compra}.`;
        window.open(`https://wa.me/${vendedor_whatsapp}?text=${encodeURIComponent(mensaje)}`, '_blank');

    } catch (err) {
        console.error(err);
        alert("Ocurrió un error al procesar la compra: " + err.message);
    } finally {
        btn.innerText = originalText;
        btn.disabled = false;
    }
}
