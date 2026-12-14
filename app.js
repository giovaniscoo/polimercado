/**
 * PoliMercado IPN — Lógica Completa del Modelo Relacional + Router SPA
 * Entidades: ESCUELA, CATEGORIA, CLIENTE, ESTUDIANTE, DOCENTE_ADMINISTRATIVO,
 *            PRODUCTO, COMPRA, DETALLE_COMPRA, FACTURA
 */

const SUPABASE_URL = 'https://samlcszygcynpljpqeyd.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNhbWxjc3p5Z2N5bnBsanBxZXlkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTE4MzMyMjUsImV4cCI6MjEwNzQwOTIyNX0.ew3LLakwlfwHEIfYTvMZohKPy0M7TTCb76CFsWAzoEU';

const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// ============================================================================
// CATÁLOGO CENTRALIZADO DE ESCUELAS IPN (SPA: un solo escuela.html para todas)
// Para agregar una nueva escuela en el futuro, solo añade una clave aquí.
// ============================================================================
export const logos = {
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
export const schools = Object.keys(logos);

// ============================================================================
// ESTADO GLOBAL DE LA APLICACIÓN SPA
// ============================================================================
let currentProducts = [];
let currentCategories = [];
let currentPurchases = [];
let currentPurchaseDetails = [];
let currentSchoolId = 0;
let currentSchoolName = "";
let selectedProductForPurchase = null;
let cart = []; // [{ id_producto, nombre, cantidad, precio_unitario, stock_disponible, vendedor_whatsapp }]

// ============================================================================
// UTILIDADES DE SEGURIDAD, FORMATO Y VALIDACIÓN
// ============================================================================
function escapeHtml(str) {
    if (str === null || str === undefined) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}

function formatMoney(value) {
    return new Intl.NumberFormat('es-MX', { style: 'currency', currency: 'MXN' }).format(Number(value || 0));
}

function formatDate(isoStr) {
    if (!isoStr) return '—';
    return new Date(isoStr).toLocaleString('es-MX', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
    });
}

function generateFolioFiscalUUID() {
    if (crypto?.randomUUID) {
        return crypto.randomUUID().toUpperCase();
    }
    return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
        const r = (Math.random() * 16) | 0;
        const v = c === 'x' ? r : (r & 0x3) | 0x8;
        return v.toString(16);
    }).toUpperCase();
}

function isValidRFC(rfc) {
    const clean = (rfc || '').trim().toUpperCase();
    return /^[A-ZÑ&]{3,4}[0-9]{6}[A-Z0-9]{3}$/.test(clean) && clean.length <= 15;
}

function showToast(message, type = 'info') {
    const container = document.getElementById('toast-container');
    if (!container) {
        alert(message);
        return;
    }
    const el = document.createElement('div');
    el.className = `toast toast-${type}`;
    el.textContent = message;
    container.appendChild(el);
    setTimeout(() => el.remove(), 4200);
}

// ============================================================================
// 1. RENDERIZADO DE INDEX.HTML (DIRECTORIO DE ESCUELAS IPN)
// ============================================================================
export function renderSchoolsGrid(filterText = '') {
    const grid = document.getElementById('schools-container');
    if (!grid) return;

    grid.innerHTML = '';
    const query = filterText.trim().toLowerCase();
    const filtered = schools.filter((s) => s.toLowerCase().includes(query));

    if (filtered.length === 0) {
        grid.innerHTML = '<p style="grid-column: 1/-1; text-align:center; color:#666;">No se encontró ninguna escuela con ese nombre.</p>';
        return;
    }

    filtered.forEach((school) => {
        const card = document.createElement('a');
        card.href = `escuela.html?escuela=${encodeURIComponent(school)}`;
        card.className = 'school-card';
        const imgSrc = logos[school] || "https://upload.wikimedia.org/wikipedia/commons/f/f8/Logo_Instituto_Polit%C3%A9cnico_Nacional.png";

        card.innerHTML = `
            <div class="school-img-placeholder">
                <img src="${imgSrc}" alt="Logo ${escapeHtml(school)}" loading="lazy">
            </div>
            <h3>${escapeHtml(school)}</h3>
        `;
        grid.appendChild(card);
    });
}

// ============================================================================
// 2. ENRUTADOR SPA DE ESCUELA.HTML (Cambia de escuela sin recargar página)
// ============================================================================
async function loadSchoolContext(schoolName, pushHistory = false) {
    const matched = schools.find((s) => s.toLowerCase() === schoolName.toLowerCase()) || schoolName;
    currentSchoolName = matched;

    document.title = `PoliMercado - ${currentSchoolName}`;
    const pageTitle = document.getElementById('page-title');
    const navSchool = document.getElementById('nav-school-name');
    const buyerTitle = document.getElementById('buyer-title');
    const switcher = document.getElementById('spa-school-switcher');

    if (pageTitle) pageTitle.textContent = `📍 ${currentSchoolName}`;
    if (navSchool) navSchool.textContent = currentSchoolName;
    if (buyerTitle) buyerTitle.textContent = `Mercado de ${currentSchoolName}`;
    if (switcher) switcher.value = currentSchoolName;

    if (pushHistory) {
        const newUrl = `escuela.html?escuela=${encodeURIComponent(currentSchoolName)}`;
        window.history.pushState({ escuela: currentSchoolName }, '', newUrl);
    }

    // Obtener ID de escuela en Supabase
    const { data, error } = await supabase
        .from('escuela')
        .select('id_escuela')
        .eq('nombre', currentSchoolName)
        .maybeSingle();

    if (error || !data) {
        showToast(`Aviso: "${currentSchoolName}" no se encontró en la tabla escuela (verifica polimercado.sql).`, 'error');
        currentSchoolId = 0;
        return;
    }

    currentSchoolId = data.id_escuela;
    cart = [];
    renderCart();

    await Promise.all([
        loadCategories(),
        window.triggerBuyerView(),
        loadPurchasesAndInvoices()
    ]);
}

export async function initSchoolPage() {
    const params = new URLSearchParams(window.location.search);
    const schoolParam = params.get('escuela');

    if (!schoolParam) {
        window.location.href = 'index.html';
        return;
    }

    // Poblar selector SPA rápido de escuelas en la barra superior
    const switcher = document.getElementById('spa-school-switcher');
    if (switcher) {
        switcher.innerHTML = schools
            .map((s) => `<option value="${escapeHtml(s)}">${escapeHtml(s)}</option>`)
            .join('');
        switcher.addEventListener('change', (e) => {
            loadSchoolContext(e.target.value, true);
        });
    }

    // Soportar botones Atrás / Adelante del navegador
    window.addEventListener('popstate', () => {
        const p = new URLSearchParams(window.location.search);
        const s = p.get('escuela');
        if (s) loadSchoolContext(s, false);
    });

    // Conectar formularios
    document.getElementById('seller-form')?.addEventListener('submit', handleProductSubmit);
    document.getElementById('purchase-form')?.addEventListener('submit', handlePurchaseSubmit);
    document.getElementById('cart-checkout-form')?.addEventListener('submit', handleCartCheckoutSubmit);
    document.getElementById('invoice-form')?.addEventListener('submit', handleInvoiceSubmit);

    // Prellenar Folio Fiscal UUID
    const folioInput = document.getElementById('fact-folio');
    if (folioInput) folioInput.value = generateFolioFiscalUUID();
    document.getElementById('btn-new-uuid')?.addEventListener('click', () => {
        if (folioInput) folioInput.value = generateFolioFiscalUUID();
    });

    // Vista inicial: Comprador activo por defecto para experiencia inmediata
    window.switchMainTab('buyer');
    await loadSchoolContext(schoolParam, false);
}

// ============================================================================
// NAVEGACIÓN ENTRE PESTAÑAS DEL SPA
// ============================================================================
window.switchMainTab = function(tabName) {
    const views = ['buyer', 'seller', 'purchases', 'invoices'];
    views.forEach((v) => {
        const panel = document.getElementById(`${v}-view`);
        const btn = document.getElementById(`tab-btn-${v}`);
        if (panel) panel.style.display = v === tabName ? 'block' : 'none';
        if (btn) btn.classList.toggle('active-tab', v === tabName);
    });

    if (tabName === 'buyer') window.triggerBuyerView();
    if (tabName === 'seller') renderSellerInventory();
    if (tabName === 'purchases' || tabName === 'invoices') loadPurchasesAndInvoices();
};

// ============================================================================
// ESPECIALIZACIÓN DISJUNTA (d) Y TOTAL (t) EN FORMULARIOS
// ============================================================================
function toggleRolePair(prefix) {
    const role = document.getElementById(`${prefix}-role`)?.value;
    const studentFields = document.getElementById(`${prefix}-student-fields`);
    const staffFields = document.getElementById(`${prefix}-staff-fields`);
    const boletaInput = document.getElementById(`${prefix}-boleta`);
    const carreraInput = document.getElementById(`${prefix}-carrera`);
    const empleadoInput = document.getElementById(`${prefix}-num-empleado`);

    if (!studentFields || !staffFields) return;

    if (role === 'estudiante') {
        studentFields.style.display = 'block';
        staffFields.style.display = 'none';
        if (boletaInput) boletaInput.required = true;
        if (carreraInput) carreraInput.required = true;
        if (empleadoInput) empleadoInput.required = false;
    } else {
        studentFields.style.display = 'none';
        staffFields.style.display = 'block';
        if (boletaInput) boletaInput.required = false;
        if (carreraInput) carreraInput.required = false;
        if (empleadoInput) empleadoInput.required = true;
    }
}

window.toggleSellerRoleFields = () => toggleRolePair('seller');
window.toggleBuyerRoleFields = () => toggleRolePair('buyer');
window.toggleCartRoleFields = () => toggleRolePair('cart');

async function upsertClienteConSubtipo({ nombre, telefono, idEscuela, role, boleta, carrera, numEmpleado, departamento }) {
    const { data, error } = await supabase.rpc('upsert_cliente_especializado', {
        p_nombre: nombre.trim(),
        p_telefono: telefono.trim(),
        p_id_escuela: idEscuela || null,
        p_role: role,
        p_boleta: role === 'estudiante' ? boleta.trim() : null,
        p_carrera: role === 'estudiante' ? carrera.trim() : null,
        p_num_empleado: role === 'docente_administrativo' ? numEmpleado.trim() : null,
        p_departamento: role === 'docente_administrativo' ? (departamento || '').trim() : null
    });

    if (error) {
        throw new Error(error.message);
    }
    return data; // Retorna id_cliente (INT)
}

// ============================================================================
// 3. CATÁLOGO DE CATEGORÍAS Y PRODUCTOS (VENDEDOR + INVENTARIO)
// ============================================================================
async function loadCategories() {
    const { data, error } = await supabase
        .from('categoria')
        .select('id_categoria, nombre')
        .order('id_categoria', { ascending: true });

    if (error) {
        console.error('Error cargando categorías:', error);
        return;
    }

    currentCategories = data || [];

    const prodCatSelect = document.getElementById('prod-category');
    if (prodCatSelect) {
        prodCatSelect.innerHTML =
            '<option value="">Selecciona una categoría</option>' +
            currentCategories.map((c) => `<option value="${c.id_categoria}">${escapeHtml(c.nombre)}</option>`).join('');
    }

    const filterCatSelect = document.getElementById('filter-category');
    if (filterCatSelect) {
        filterCatSelect.innerHTML =
            '<option value="All">Todas las categorías</option>' +
            currentCategories.map((c) => `<option value="${c.id_categoria}">${escapeHtml(c.nombre)}</option>`).join('');
    }
}

async function handleProductSubmit(e) {
    e.preventDefault();
    const submitBtn = e.target.querySelector('button[type="submit"]');
    const originalText = submitBtn.innerText;
    submitBtn.innerText = "Publicando... ⏳";
    submitBtn.disabled = true;

    try {
        const fileInput = document.getElementById('prod-img');
        const file = fileInput?.files?.[0];

        const sellerRole = document.getElementById('seller-role').value;
        const sellerName = document.getElementById('seller-name').value.trim();
        const sellerPhone = document.getElementById('seller-phone').value.trim();
        const sellerBoleta = document.getElementById('seller-boleta').value;
        const sellerCarrera = document.getElementById('seller-carrera').value;
        const sellerNumEmpleado = document.getElementById('seller-num-empleado').value;
        const sellerDepartamento = document.getElementById('seller-departamento').value;

        const name = document.getElementById('prod-name').value.trim();
        const idCategoria = parseInt(document.getElementById('prod-category').value, 10);
        const priceCost = parseFloat(document.getElementById('prod-cost').value || '0');
        const priceSale = parseFloat(document.getElementById('prod-price').value);
        const stock = parseInt(document.getElementById('prod-stock').value, 10);
        const global = document.getElementById('prod-global').checked;

        if (priceSale < priceCost) {
            throw new Error("El precio de venta no puede ser menor al precio de costo.");
        }

        // A) Registrar o actualizar CLIENTE + subtipo (ESTUDIANTE / DOCENTE_ADMINISTRATIVO)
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

        // B) Subir imagen a Supabase Storage (con respaldo si no se adjunta)
        let publicImageUrl = "img/burritovendedor.jpg";
        if (file) {
            const safeName = file.name.replace(/[^a-zA-Z0-9._-]/g, '_');
            const fileName = `${Date.now()}_${safeName}`;
            const { error: uploadError } = await supabase.storage.from('productos').upload(fileName, file);
            if (!uploadError) {
                const { data: urlData } = supabase.storage.from('productos').getPublicUrl(fileName);
                publicImageUrl = urlData.publicUrl;
            }
        }

        // C) Insertar PRODUCTO normalizado
        const { error: insertError } = await supabase.from('producto').insert([{
            nombre: name,
            id_categoria: idCategoria,
            precio_costo: priceCost,
            precio_venta: priceSale,
            stock_disponible: stock,
            es_global: global,
            imagen_url: publicImageUrl,
            id_escuela: currentSchoolId,
            id_vendedor: idCliente
        }]);

        if (insertError) throw insertError;

        showToast("¡Producto registrado correctamente en el catálogo!", "success");
        e.target.reset();
        window.toggleSellerRoleFields();
        await window.triggerBuyerView();
        renderSellerInventory();
    } catch (err) {
        console.error(err);
        showToast(err.message, "error");
    } finally {
        submitBtn.innerText = originalText;
        submitBtn.disabled = false;
    }
}

function renderSellerInventory() {
    const tbody = document.getElementById('seller-inventory-body');
    if (!tbody) return;

    const schoolProducts = currentProducts.filter((p) => p.id_escuela === currentSchoolId);
    if (schoolProducts.length === 0) {
        tbody.innerHTML = '<tr><td colspan="6" class="text-center">Aún no hay productos registrados en este plantel.</td></tr>';
        return;
    }

    tbody.innerHTML = schoolProducts.map((p) => {
        const margen = Number(p.precio_venta) - Number(p.precio_costo || 0);
        const catName = p.categoria?.nombre || 'General';
        return `
            <tr>
                <td><strong>#${p.id_producto}</strong></td>
                <td>${escapeHtml(p.nombre)}<br><small style="color:#666;">${escapeHtml(catName)}</small></td>
                <td>${formatMoney(p.precio_costo)}</td>
                <td><strong>${formatMoney(p.precio_venta)}</strong> <small style="color:#15803d;">(+${formatMoney(margen)})</small></td>
                <td>
                    <strong>${p.stock_disponible}</strong>
                    <button type="button" class="btn-mini" onclick="window.updateProductStock(${p.id_producto}, 1)">+1</button>
                    <button type="button" class="btn-mini" onclick="window.updateProductStock(${p.id_producto}, -1)">-1</button>
                </td>
                <td>
                    <button type="button" class="btn btn-sm btn-danger" onclick="window.deleteProduct(${p.id_producto})">Eliminar</button>
                </td>
            </tr>
        `;
    }).join('');
}

window.updateProductStock = async function(idProducto, delta) {
    const prod = currentProducts.find((p) => p.id_producto === idProducto);
    if (!prod) return;
    const nextStock = prod.stock_disponible + delta;
    if (nextStock < 0) {
        showToast("El stock no puede ser negativo.", "error");
        return;
    }
    const { error } = await supabase
        .from('producto')
        .update({ stock_disponible: nextStock })
        .eq('id_producto', idProducto);

    if (error) {
        showToast("Error actualizando stock: " + error.message, "error");
        return;
    }
    await window.triggerBuyerView();
    renderSellerInventory();
};

window.deleteProduct = async function(idProducto) {
    if (!confirm("¿Eliminar este producto del catálogo? (Solo es posible si no tiene compras asociadas)")) return;
    const { error } = await supabase
        .from('producto')
        .delete()
        .eq('id_producto', idProducto);

    if (error) {
        showToast("No se puede eliminar: el producto ya forma parte de historial de compras.", "error");
        return;
    }
    showToast("Producto eliminado.", "success");
    await window.triggerBuyerView();
    renderSellerInventory();
};

// ============================================================================
// 4. VISTA DE COMPRADOR + CARRITO MULTI-RENGLÓN (COMPRA + DETALLE_COMPRA)
// ============================================================================
window.triggerBuyerView = async function() {
    const grid = document.getElementById('products-container');
    if (grid) {
        grid.innerHTML = '<p style="grid-column: 1/-1; text-align:center;">Cargando productos del servidor... 🔄</p>';
    }

    if (!currentSchoolId) return;

    try {
        const { data: productosData, error } = await supabase
            .from('producto')
            .select(`
                *,
                escuela ( nombre ),
                categoria ( id_categoria, nombre ),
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

        currentProducts = productosData || [];
        window.filterProducts();
        renderSellerInventory();
    } catch (err) {
        console.error("Error al obtener productos:", err);
        if (grid) {
            grid.innerHTML = '<p style="text-align:center; color: red;">Error al cargar el catálogo.</p>';
        }
    }
};

function getSellerBadgeText(cliente) {
    if (!cliente) return 'Vendedor IPN';
    const est = Array.isArray(cliente.estudiante) ? cliente.estudiante[0] : cliente.estudiante;
    const doc = Array.isArray(cliente.docente_administrativo) ? cliente.docente_administrativo[0] : cliente.docente_administrativo;

    if (est?.boleta) {
        return `👤 ${escapeHtml(cliente.nombre)} · Boleta: ${escapeHtml(est.boleta)}`;
    }
    if (doc?.num_empleado) {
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

    products.forEach((p) => {
        const card = document.createElement('div');
        card.className = 'product-card';
        const schoolName = p.escuela ? p.escuela.nombre : 'IPN';
        const catName = p.categoria ? p.categoria.nombre : 'General';
        const isGlobalString = (p.es_global && schoolName !== currentSchoolName) ? '(Global IPN)' : '';
        const sellerBadge = getSellerBadgeText(p.cliente);
        const sinStock = p.stock_disponible <= 0;

        card.innerHTML = `
            <div class="product-img">
                <img src="${escapeHtml(p.imagen_url || 'img/burritovendedor.jpg')}" alt="${escapeHtml(p.nombre)}" style="width: 100%; height: 100%; object-fit: cover;">
            </div>
            <div class="product-info">
                <span class="badge">${escapeHtml(catName)}</span>
                <h3>${escapeHtml(p.nombre)}</h3>
                <p style="margin: 0 0 5px 0; font-weight: bold; color: var(--guinda); font-size: 1.15rem;">${formatMoney(p.precio_venta)} MXN</p>
                <p style="margin: 0 0 4px 0; font-size: 0.85rem; color: #444;">${sellerBadge}</p>
                <p style="margin: 0; font-size: 0.85rem; color: #666;">📍 ${escapeHtml(schoolName)} ${isGlobalString}</p>
                <div class="product-footer">
                    <span class="stock" style="color: ${sinStock ? '#b91c1c' : '#2e7d32'};">
                        ${sinStock ? 'Agotado (0 disp.)' : `${p.stock_disponible} disponibles`}
                    </span>
                    <div style="display:flex; gap:8px; margin-top:10px;">
                        <button type="button" class="btn btn-outline btn-sm add-cart-btn" style="flex:1;" ${sinStock ? 'disabled' : ''}>
                            + Carrito
                        </button>
                        <button type="button" class="btn btn-sm buy-btn" style="flex:1;" ${sinStock ? 'disabled' : ''}>
                            Comprar ya
                        </button>
                    </div>
                </div>
            </div>
        `;

        card.querySelector('.add-cart-btn')?.addEventListener('click', () => addToCart(p));
        card.querySelector('.buy-btn')?.addEventListener('click', () => window.openPurchaseModal(p));
        grid.appendChild(card);
    });
}

window.filterProducts = function() {
    const cat = document.getElementById('filter-category')?.value || 'All';
    const search = (document.getElementById('filter-search')?.value || '').trim().toLowerCase();

    let filtered = currentProducts;
    if (cat !== "All") {
        filtered = filtered.filter((p) => String(p.id_categoria) === String(cat));
    }
    if (search) {
        filtered = filtered.filter((p) => p.nombre.toLowerCase().includes(search));
    }
    renderProductGrid(filtered);
};

// --- Carrito Multi-Producto (num_renglon 1..N en DETALLE_COMPRA) ---
function addToCart(product) {
    if (product.stock_disponible <= 0) {
        showToast("Producto sin stock disponible.", "error");
        return;
    }

    const existing = cart.find((item) => item.id_producto === product.id_producto);
    if (existing) {
        if (existing.cantidad + 1 > product.stock_disponible) {
            showToast(`Stock máximo alcanzado (${product.stock_disponible} uds).`, "error");
            return;
        }
        existing.cantidad += 1;
    } else {
        cart.push({
            id_producto: product.id_producto,
            nombre: product.nombre,
            cantidad: 1,
            precio_unitario: Number(product.precio_venta),
            stock_disponible: product.stock_disponible,
            vendedor_whatsapp: product.cliente?.telefono_whatsapp || ''
        });
    }

    showToast(`"${product.nombre}" agregado al carrito.`, "success");
    renderCart();
}

window.changeCartQty = function(idProducto, delta) {
    const idx = cart.findIndex((i) => i.id_producto === idProducto);
    if (idx === -1) return;

    const item = cart[idx];
    const nextQty = item.cantidad + delta;
    if (nextQty <= 0) {
        cart.splice(idx, 1);
    } else if (nextQty > item.stock_disponible) {
        showToast(`Solo hay ${item.stock_disponible} unidades disponibles.`, "error");
        return;
    } else {
        item.cantidad = nextQty;
    }
    renderCart();
};

function renderCart() {
    const badge = document.getElementById('cart-count-badge');
    const tbody = document.getElementById('cart-table-body');
    const totalEl = document.getElementById('cart-total-amount');

    const totalItems = cart.reduce((acc, i) => acc + i.cantidad, 0);
    if (badge) badge.textContent = totalItems;

    if (!tbody || !totalEl) return;

    if (cart.length === 0) {
        tbody.innerHTML = '<tr><td colspan="5" class="text-center">Tu carrito está vacío.</td></tr>';
        totalEl.textContent = formatMoney(0);
        return;
    }

    let total = 0;
    tbody.innerHTML = cart.map((item, idx) => {
        const sub = item.cantidad * item.precio_unitario;
        total += sub;
        return `
            <tr>
                <td>${idx + 1}</td>
                <td>${escapeHtml(item.nombre)}</td>
                <td>
                    <button type="button" class="btn-mini" onclick="window.changeCartQty(${item.id_producto}, -1)">-</button>
                    <strong style="margin:0 6px;">${item.cantidad}</strong>
                    <button type="button" class="btn-mini" onclick="window.changeCartQty(${item.id_producto}, 1)">+</button>
                </td>
                <td>${formatMoney(item.precio_unitario)}</td>
                <td><strong>${formatMoney(sub)}</strong></td>
            </tr>
        `;
    }).join('');

    totalEl.textContent = formatMoney(total);
}

window.openCartModal = function() {
    const modal = document.getElementById('cart-modal');
    if (modal) {
        modal.style.display = 'flex';
        window.toggleCartRoleFields();
        renderCart();
    }
};

window.closeCartModal = function() {
    const modal = document.getElementById('cart-modal');
    if (modal) modal.style.display = 'none';
};

async function handleCartCheckoutSubmit(e) {
    e.preventDefault();
    if (cart.length === 0) {
        showToast("Agrega al menos un producto al carrito.", "error");
        return;
    }

    const btn = e.target.querySelector('button[type="submit"]');
    const originalText = btn.innerText;
    btn.innerText = "Registrando pedido... ⏳";
    btn.disabled = true;

    try {
        const role = document.getElementById('cart-role').value;
        const name = document.getElementById('cart-name').value.trim();
        const phone = document.getElementById('cart-phone').value.trim();
        const boleta = document.getElementById('cart-boleta').value;
        const carrera = document.getElementById('cart-carrera').value;
        const numEmpleado = document.getElementById('cart-num-empleado').value;
        const departamento = document.getElementById('cart-departamento').value;
        const metodoPago = document.getElementById('cart-metodo-pago').value;
        const estadoPago = document.getElementById('cart-estado-pago').value;

        const idComprador = await upsertClienteConSubtipo({
            nombre: name,
            telefono: phone,
            idEscuela: currentSchoolId,
            role,
            boleta,
            carrera,
            numEmpleado,
            departamento
        });

        const itemsPayload = cart.map((item) => ({
            id_producto: item.id_producto,
            cantidad: item.cantidad,
            precio_unitario: item.precio_unitario
        }));

        const { data: resCompra, error: rpcErr } = await supabase.rpc('registrar_compra_completa', {
            p_id_cliente: idComprador,
            p_metodo_pago: metodoPago,
            p_estado_pago: estadoPago,
            p_items: itemsPayload
        });

        if (rpcErr) throw rpcErr;

        cart = [];
        renderCart();
        e.target.reset();
        window.closeCartModal();

        showToast(`¡Compra #${resCompra.id_compra} registrada por ${formatMoney(resCompra.monto_total)}!`, "success");
        await Promise.all([window.triggerBuyerView(), loadPurchasesAndInvoices()]);
    } catch (err) {
        console.error(err);
        showToast("Error al registrar compra: " + err.message, "error");
    } finally {
        btn.innerText = originalText;
        btn.disabled = false;
    }
}

// --- Compra Rápida Individual (Modal original mejorado) ---
window.openPurchaseModal = function(product) {
    selectedProductForPurchase = product;
    const modal = document.getElementById('purchase-modal');
    const summary = document.getElementById('purchase-summary');
    const qtyInput = document.getElementById('buyer-qty');

    summary.textContent = `Artículo: ${product.nombre} (${formatMoney(product.precio_venta)} MXN c/u · ${product.stock_disponible} disp.)`;
    if (qtyInput) {
        qtyInput.max = product.stock_disponible;
        qtyInput.value = 1;
    }
    modal.style.display = 'flex';
    window.toggleBuyerRoleFields();
};

window.closePurchaseModal = function() {
    const modal = document.getElementById('purchase-modal');
    if (modal) modal.style.display = 'none';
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
        const qty = parseInt(document.getElementById('buyer-qty')?.value || '1', 10);
        const metodoPago = document.getElementById('buyer-metodo-pago')?.value || 'Efectivo';
        const estadoPago = document.getElementById('buyer-estado-pago')?.value || 'Pendiente';

        const id_producto = selectedProductForPurchase.id_producto;
        const nombre_prod = selectedProductForPurchase.nombre;
        const precio = selectedProductForPurchase.precio_venta;
        const vendedor_whatsapp = selectedProductForPurchase.cliente?.telefono_whatsapp || '';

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

        const { data: resCompra, error: rpcErr } = await supabase.rpc('registrar_compra_completa', {
            p_id_cliente: idComprador,
            p_metodo_pago: metodoPago,
            p_estado_pago: estadoPago,
            p_items: [{ id_producto, cantidad: qty, precio_unitario: precio }]
        });

        if (rpcErr) throw rpcErr;

        const identificador = buyerRole === 'estudiante'
            ? `Boleta ${buyerBoleta.trim()}`
            : `No. Empleado ${buyerNumEmpleado.trim()}`;

        showToast(`¡Compra #${resCompra.id_compra} registrada exitosamente!`, "success");
        e.target.reset();
        window.closePurchaseModal();
        await Promise.all([window.triggerBuyerView(), loadPurchasesAndInvoices()]);

        if (vendedor_whatsapp) {
            const mensaje = `Hola, vengo de PoliMercado (${identificador}). Me interesa tu producto: ${nombre_prod} (x${qty}). Mi folio de compra es el #${resCompra.id_compra}.`;
            window.open(`https://wa.me/${vendedor_whatsapp}?text=${encodeURIComponent(mensaje)}`, '_blank');
        }
    } catch (err) {
        console.error(err);
        showToast("Error al procesar la compra: " + err.message, "error");
    } finally {
        btn.innerText = originalText;
        btn.disabled = false;
    }
}

// ============================================================================
// 5. GESTIÓN DE COMPRAS (COMPRA + DETALLE_COMPRA) Y FACTURACIÓN (FACTURA)
// ============================================================================
async function loadPurchasesAndInvoices() {
    try {
        const [resComp, resDet] = await Promise.all([
            supabase
                .from('vw_compras_facturacion')
                .select('*')
                .order('id_compra', { ascending: false }),
            supabase
                .from('detalle_compra')
                .select('*, producto(nombre)')
                .order('num_renglon', { ascending: true })
        ]);

        if (resComp.error) throw resComp.error;
        if (resDet.error) throw resDet.error;

        currentPurchases = resComp.data || [];
        currentPurchaseDetails = resDet.data || [];

        renderPurchasesTable();
        renderInvoicesSection();
    } catch (err) {
        console.error('Error cargando compras y facturas:', err);
    }
}

function renderPurchasesTable() {
    const tbody = document.getElementById('purchases-table-body');
    if (!tbody) return;

    if (currentPurchases.length === 0) {
        tbody.innerHTML = '<tr><td colspan="7" class="text-center">No hay compras registradas todavía.</td></tr>';
        return;
    }

    tbody.innerHTML = currentPurchases.map((c) => {
        const statusClass =
            c.estado_pago === 'Pagado' ? 'status-paid' :
            c.estado_pago === 'Cancelado' ? 'status-cancelled' : 'status-pending';

        return `
            <tr>
                <td><strong>#${c.id_compra}</strong></td>
                <td>${formatDate(c.fecha_hora)}</td>
                <td>
                    ${escapeHtml(c.nombre_cliente)}<br>
                    <small style="color:#666;">${escapeHtml(c.tipo_cliente)} · ${escapeHtml(c.identificador_ipn)}</small>
                </td>
                <td>${escapeHtml(c.metodo_pago)}</td>
                <td><strong>${formatMoney(c.monto_total)}</strong></td>
                <td><span class="status-pill ${statusClass}">${escapeHtml(c.estado_pago)}</span></td>
                <td style="display:flex; gap:6px; flex-wrap:wrap;">
                    <button type="button" class="btn btn-sm btn-outline" onclick="window.openReceiptModal(${c.id_compra})">
                        ${c.facturada ? 'Ver Factura' : 'Ver Ticket'}
                    </button>
                    ${c.estado_pago === 'Pendiente'
                        ? `<button type="button" class="btn btn-sm btn-success" onclick="window.updatePurchaseStatus(${c.id_compra}, 'Pagado')">Marcar Pagado</button>`
                        : ''}
                    ${c.estado_pago !== 'Cancelado' && !c.facturada
                        ? `<button type="button" class="btn btn-sm btn-danger" onclick="window.updatePurchaseStatus(${c.id_compra}, 'Cancelado')">Cancelar</button>`
                        : ''}
                </td>
            </tr>
        `;
    }).join('');
}

window.updatePurchaseStatus = async function(idCompra, newStatus) {
    try {
        const { error } = await supabase
            .from('compra')
            .update({ estado_pago: newStatus })
            .eq('id_compra', idCompra);

        if (error) throw error;

        showToast(`Compra #${idCompra} actualizada a "${newStatus}".`, "success");
        await Promise.all([window.triggerBuyerView(), loadPurchasesAndInvoices()]);
    } catch (err) {
        showToast("Error actualizando estado de compra: " + err.message, "error");
    }
};

function renderInvoicesSection() {
    // 1. Selector de compras PAGADAS sin factura (relación 1:1)
    const selectCompra = document.getElementById('fact-id-compra');
    if (selectCompra) {
        const eligible = currentPurchases.filter((c) => c.estado_pago === 'Pagado' && !c.facturada);
        selectCompra.innerHTML = eligible.length === 0
            ? '<option value="">-- No hay compras pagadas pendientes de facturar --</option>'
            : '<option value="">-- Selecciona una compra pagada --</option>' +
              eligible.map((c) =>
                  `<option value="${c.id_compra}">Compra #${c.id_compra} · ${escapeHtml(c.nombre_cliente)} · ${formatMoney(c.monto_total)}</option>`
              ).join('');
    }

    // 2. Tabla de facturas emitidas
    const tbody = document.getElementById('invoices-table-body');
    if (!tbody) return;

    const invoiced = currentPurchases.filter((c) => c.facturada);
    if (invoiced.length === 0) {
        tbody.innerHTML = '<tr><td colspan="6" class="text-center">Aún no se han emitido facturas fiscales.</td></tr>';
        return;
    }

    tbody.innerHTML = invoiced.map((c) => `
        <tr>
            <td><code>${escapeHtml(c.folio_fiscal)}</code></td>
            <td><strong>${escapeHtml(c.rfc)}</strong></td>
            <td>#${c.id_compra}</td>
            <td>${escapeHtml(c.nombre_cliente)}</td>
            <td><strong>${formatMoney(c.monto_total)}</strong></td>
            <td>
                <button type="button" class="btn btn-sm" onclick="window.openReceiptModal(${c.id_compra})">
                    Imprimir Factura
                </button>
            </td>
        </tr>
    `).join('');
}

async function handleInvoiceSubmit(e) {
    e.preventDefault();
    const idCompra = parseInt(document.getElementById('fact-id-compra').value, 10);
    const rfc = document.getElementById('fact-rfc').value.trim().toUpperCase();
    const folioFiscal = document.getElementById('fact-folio').value.trim().toUpperCase();

    if (!idCompra) {
        showToast("Selecciona una compra pagada para facturar.", "error");
        return;
    }
    if (!isValidRFC(rfc)) {
        showToast("RFC inválido. Debe tener formato SAT (12 caracteres Moral o 13 Física).", "error");
        return;
    }
    if (folioFiscal.length < 8 || folioFiscal.length > 58) {
        showToast("El Folio Fiscal debe tener entre 8 y 58 caracteres.", "error");
        return;
    }

    try {
        const { error } = await supabase
            .from('factura')
            .insert([{ folio_fiscal: folioFiscal, rfc, id_compra: idCompra }]);

        if (error) throw error;

        showToast(`Factura ${folioFiscal} emitida para la Compra #${idCompra}.`, "success");
        e.target.reset();
        const folioInput = document.getElementById('fact-folio');
        if (folioInput) folioInput.value = generateFolioFiscalUUID();

        await loadPurchasesAndInvoices();
        window.openReceiptModal(idCompra);
    } catch (err) {
        showToast("Error al emitir factura: " + err.message, "error");
    }
}

// ============================================================================
// 6. MODAL IMPRIMIBLE DE TICKET / FACTURA FISCAL (DETALLE_COMPRA + FACTURA)
// ============================================================================
window.openReceiptModal = function(idCompra) {
    const comp = currentPurchases.find((c) => c.id_compra === idCompra);
    if (!comp) return;

    const lines = currentPurchaseDetails.filter((d) => d.id_compra === idCompra);
    const modal = document.getElementById('receipt-modal');
    const body = document.getElementById('receipt-content');
    if (!modal || !body) return;

    const rowsHtml = lines.map((line) => `
        <tr>
            <td>${line.num_renglon}</td>
            <td>${escapeHtml(line.producto?.nombre || `Producto #${line.id_producto}`)}</td>
            <td>${line.cantidad}</td>
            <td>${formatMoney(line.precio_unitario)}</td>
            <td><strong>${formatMoney(line.cantidad * line.precio_unitario)}</strong></td>
        </tr>
    `).join('');

    body.innerHTML = `
        <div class="receipt-header">
            <div>
                <h2 style="margin:0;">PoliMercado — IPN</h2>
                <p style="margin:2px 0; color:#555;">Plantel: <strong>${escapeHtml(comp.nombre_escuela || currentSchoolName)}</strong></p>
                <span class="badge">${comp.facturada ? 'COMPROBANTE FISCAL (FACTURA)' : 'NOTA DE VENTA / TICKET'}</span>
            </div>
            <div style="text-align:right;">
                <strong>Folio Compra #${comp.id_compra}</strong><br>
                <small>${formatDate(comp.fecha_hora)}</small>
            </div>
        </div>

        <div class="receipt-meta">
            <p><strong>Cliente:</strong> ${escapeHtml(comp.nombre_cliente)} (${escapeHtml(comp.tipo_cliente)})</p>
            <p><strong>Identificador IPN:</strong> ${escapeHtml(comp.identificador_ipn)} · <strong>Adscripción:</strong> ${escapeHtml(comp.adscripcion)}</p>
            <p><strong>Método de pago:</strong> ${escapeHtml(comp.metodo_pago)} · <strong>Estado:</strong> ${escapeHtml(comp.estado_pago)}</p>
            ${comp.facturada
                ? `<div class="fiscal-highlight">
                     <p style="margin:0;"><strong>Folio Fiscal:</strong> <code>${escapeHtml(comp.folio_fiscal)}</code></p>
                     <p style="margin:4px 0 0 0;"><strong>RFC Receptor:</strong> <code>${escapeHtml(comp.rfc)}</code></p>
                   </div>`
                : '<p style="color:#666; font-style:italic;">Compra sin factura fiscal asociada.</p>'}
        </div>

        <table class="data-table">
            <thead>
                <tr>
                    <th>Renglón</th>
                    <th>Producto</th>
                    <th>Cant.</th>
                    <th>P. Unitario</th>
                    <th>Importe</th>
                </tr>
            </thead>
            <tbody>${rowsHtml}</tbody>
        </table>

        <div style="text-align:right; font-size:1.2rem; margin-top:1rem; color:var(--guinda);">
            Total: <strong>${formatMoney(comp.monto_total)} MXN</strong>
        </div>
    `;

    modal.style.display = 'flex';
};

window.closeReceiptModal = function() {
    const modal = document.getElementById('receipt-modal');
    if (modal) modal.style.display = 'none';
};
