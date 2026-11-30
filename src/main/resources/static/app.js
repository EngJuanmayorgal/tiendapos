const API_BASE = "http://localhost:8081/api";
const VISTAS_BASE = API_BASE + "/consultas/vistas";
const SUBCONSULTAS_BASE = API_BASE + "/consultas/subconsultas";

const MIEMBROS_RESPALDO = [
    { idMiembro: 1, nombre: "Laura Valentina Ruiz", documento: "1012345678", telefono: "3101234567" },
    { idMiembro: 2, nombre: "Pedro Antonio Salcedo", documento: "1023456789", telefono: "3112345678" },
    { idMiembro: 3, nombre: "Gloria Esperanza Mora", documento: "52345678", telefono: "3123456789" },
    { idMiembro: 4, nombre: "Hector Fabio Ortiz", documento: "80123456", telefono: "3134567890" },
    { idMiembro: 5, nombre: "Yesica Paola Torres", documento: "1098765432", telefono: "3145678901" },
    { idMiembro: 6, nombre: "Ramiro Alberto Diaz", documento: "79456123", telefono: "3156789012" }
];

let empleadoActual = null;
let categoriasCatalogo = [];
let productosCatalogo = [];
let categoriaIdSeleccionada = "TODAS";
let categoriaNombreSeleccionada = "Todas las categorías";
let vistaActual = "inventario-productos";
let subconsultaActual = "productos-sobre-promedio-categoria";
let carrito = [];

const loginModal = document.getElementById("loginModal");
const loginForm = document.getElementById("loginForm");
const loginError = document.getElementById("loginError");
const cajeroNombreEl = document.getElementById("cajeroNombre");
const btnLogout = document.getElementById("btnLogout");

const btnMiembros = document.getElementById("btnMiembros");
const btnCerrarMiembros = document.getElementById("btnCerrarMiembros");
const miembrosPanel = document.getElementById("miembrosPanel");
const listaMiembros = document.getElementById("listaMiembros");

const btnVistas = document.getElementById("btnVistas");
const btnCerrarVistas = document.getElementById("btnCerrarVistas");
const vistasPanel = document.getElementById("vistasPanel");
const tituloVistaActiva = document.getElementById("tituloVistaActiva");
const vistaResultado = document.getElementById("vistaResultado");

const btnSubconsultas = document.getElementById("btnSubconsultas");
const btnCerrarSubconsultas = document.getElementById("btnCerrarSubconsultas");
const subconsultasPanel = document.getElementById("subconsultasPanel");
const tituloSubconsultaActiva = document.getElementById("tituloSubconsultaActiva");
const subconsultaResultado = document.getElementById("subconsultaResultado");

const carritoBody = document.getElementById("carritoBody");
const totalVentaEl = document.getElementById("totalVenta");
const productosGrid = document.getElementById("productosGrid");
const tituloCategoriaEl = document.getElementById("tituloCategoria");
const categoriasLista = document.getElementById("categoriasLista");
const ventasBody = document.getElementById("ventasBody");
const respuestaApi = document.getElementById("respuestaApi");

function cerrarPanelesSuperiores(excepto) {
    if (excepto !== "miembros") miembrosPanel.classList.add("hidden");
    if (excepto !== "vistas") vistasPanel.classList.add("hidden");
    if (excepto !== "subconsultas") subconsultasPanel.classList.add("hidden");
}

function pintarListaMiembros(lista) {
    if (!Array.isArray(lista) || lista.length === 0) {
        listaMiembros.innerHTML = '<li class="miembro-item">Sin miembros registrados</li>';
        return;
    }

    listaMiembros.innerHTML = lista.map(function (m) {
        const id = (m.idMiembro !== undefined) ? m.idMiembro : m.id_miembro;
        const nombre = m.nombre || ("Miembro #" + id);
        const doc = m.documento ? " · Doc: " + m.documento : "";
        const tel = m.telefono ? " · Tel: " + m.telefono : "";
        return '<li class="miembro-item">#' + id + " - " + nombre + doc + tel + "</li>";
    }).join("");
}

async function cargarMiembros() {
    try {
        const res = await fetch(API_BASE + "/miembros");
        if (!res.ok) throw new Error("No se pudo cargar /api/miembros");
        const datos = await res.json();
        pintarListaMiembros(datos);
    } catch (err) {
        pintarListaMiembros(MIEMBROS_RESPALDO);
    }
}

btnMiembros.addEventListener("click", function () {
    cerrarPanelesSuperiores("miembros");
    miembrosPanel.classList.toggle("hidden");
    if (!miembrosPanel.classList.contains("hidden")) {
        cargarMiembros();
    }
});

btnCerrarMiembros.addEventListener("click", function () {
    miembrosPanel.classList.add("hidden");
});

function renderTablaDinamica(datos) {
    if (!Array.isArray(datos)) {
        return "<pre>" + JSON.stringify(datos, null, 2) + "</pre>";
    }
    if (datos.length === 0) {
        return '<p class="empty">No hay registros para mostrar.</p>';
    }

    const columnas = Object.keys(datos[0]);
    const thead = "<thead><tr>" + columnas.map(function (col) {
        return "<th>" + col + "</th>";
    }).join("") + "</tr></thead>";

    const tbody = "<tbody>" + datos.map(function (fila) {
        return "<tr>" + columnas.map(function (col) {
            const val = fila[col];
            const texto = (val === null || val === undefined)
                ? ""
                : (typeof val === "object" ? JSON.stringify(val) : String(val));
            return "<td>" + texto + "</td>";
        }).join("") + "</tr>";
    }).join("") + "</tbody>";

    return "<table>" + thead + tbody + "</table>";
}

async function consultarVista(slug) {
    vistaActual = slug;
    const tabs = vistasPanel.querySelectorAll(".vista-tab");
    tabs.forEach(function (t) {
        if (t.getAttribute("data-vista") === slug) {
            t.classList.add("activa");
            tituloVistaActiva.textContent = "Vista — " + t.textContent.trim();
        } else {
            t.classList.remove("activa");
        }
    });

    vistaResultado.innerHTML = '<p class="empty">Consultando ' + slug + "...</p>";

    try {
        const res = await fetch(VISTAS_BASE + "/" + slug);
        const data = await res.json();
        mostrarRespuesta("GET " + VISTAS_BASE + "/" + slug + " (" + res.status + ")", data, !res.ok);

        if (!res.ok) {
            vistaResultado.innerHTML = '<p class="empty">Error al consultar la vista (' + res.status + ")</p>";
            return;
        }
        vistaResultado.innerHTML = renderTablaDinamica(data);
    } catch (err) {
        vistaResultado.innerHTML = '<p class="empty">No se pudo conectar con ' + VISTAS_BASE + "/" + slug + "</p>";
        mostrarRespuesta("Error de red en vista", { detalle: err.message }, true);
    }
}

btnVistas.addEventListener("click", function () {
    cerrarPanelesSuperiores("vistas");
    vistasPanel.classList.toggle("hidden");
    if (!vistasPanel.classList.contains("hidden")) {
        consultarVista(vistaActual);
    }
});

btnCerrarVistas.addEventListener("click", function () {
    vistasPanel.classList.add("hidden");
});

vistasPanel.querySelectorAll(".vista-tab").forEach(function (tab) {
    tab.addEventListener("click", function () {
        consultarVista(tab.getAttribute("data-vista"));
    });
});

async function consultarSubconsulta(slug) {
    subconsultaActual = slug;
    const tabs = subconsultasPanel.querySelectorAll(".sub-tab");
    tabs.forEach(function (t) {
        if (t.getAttribute("data-sub") === slug) {
            t.classList.add("activa");
            tituloSubconsultaActiva.textContent = "Subconsulta — " + t.textContent.trim();
        } else {
            t.classList.remove("activa");
        }
    });

    subconsultaResultado.innerHTML = '<p class="empty">Consultando ' + slug + "...</p>";

    try {
        const res = await fetch(SUBCONSULTAS_BASE + "/" + slug);
        const data = await res.json();
        mostrarRespuesta("GET " + SUBCONSULTAS_BASE + "/" + slug + " (" + res.status + ")", data, !res.ok);

        if (!res.ok) {
            subconsultaResultado.innerHTML = '<p class="empty">Error al consultar la subconsulta (' + res.status + ")</p>";
            return;
        }
        subconsultaResultado.innerHTML = renderTablaDinamica(data);
    } catch (err) {
        subconsultaResultado.innerHTML = '<p class="empty">No se pudo conectar con ' + SUBCONSULTAS_BASE + "/" + slug + "</p>";
        mostrarRespuesta("Error de red en subconsulta", { detalle: err.message }, true);
    }
}

btnSubconsultas.addEventListener("click", function () {
    cerrarPanelesSuperiores("subconsultas");
    subconsultasPanel.classList.toggle("hidden");
    if (!subconsultasPanel.classList.contains("hidden")) {
        consultarSubconsulta(subconsultaActual);
    }
});

btnCerrarSubconsultas.addEventListener("click", function () {
    subconsultasPanel.classList.add("hidden");
});

subconsultasPanel.querySelectorAll(".sub-tab").forEach(function (tab) {
    tab.addEventListener("click", function () {
        consultarSubconsulta(tab.getAttribute("data-sub"));
    });
});

function mostrarRespuesta(titulo, data, esError) {
    respuestaApi.style.color = esError ? "#fca5a5" : "#86efac";
    respuestaApi.textContent = "[" + new Date().toLocaleTimeString() + "] " + titulo + "\n" +
        JSON.stringify(data, null, 2);
}

function aplicarSesion(emp) {
    empleadoActual = emp || null;
    if (!empleadoActual) {
        sessionStorage.removeItem("tiendapos_emp");
        cajeroNombreEl.textContent = "Sin iniciar sesión";
        btnLogout.style.display = "none";
        loginModal.classList.remove("hidden");
        return;
    }

    sessionStorage.setItem("tiendapos_emp", JSON.stringify(empleadoActual));
    const etiqueta = empleadoActual.nombre || empleadoActual.usuario || ("Empleado #" + empleadoActual.idEmpleado);
    cajeroNombreEl.textContent = etiqueta;
    btnLogout.style.display = "inline-block";
    loginModal.classList.add("hidden");
}

loginForm.addEventListener("submit", async function (e) {
    e.preventDefault();
    loginError.textContent = "";

    const usuario = document.getElementById("loginUsuario").value.trim();
    const password = document.getElementById("loginPassword").value;

    try {
        const res = await fetch(API_BASE + "/auth/login", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ usuario: usuario, password: password })
        });
        const data = await res.json();
        if (!res.ok) {
            loginError.textContent = data.error || "Credenciales inválidas";
            return;
        }
        document.getElementById("loginPassword").value = "";
        aplicarSesion(data);
        cargarMiembros();
        cargarCategorias();
        cargarProductos();
        cargarVentas();
    } catch (err) {
        loginError.textContent = "No se pudo conectar con el servidor";
    }
});

btnLogout.addEventListener("click", function () {
    carrito = [];
    renderCarrito();
    aplicarSesion(null);
});

async function cargarCategorias() {
    try {
        const res = await fetch(API_BASE + "/categorias");
        if (!res.ok) throw new Error("No se pudo cargar /api/categorias");
        categoriasCatalogo = await res.json();
        renderCategorias();
    } catch (err) {
        categoriasLista.innerHTML = '<div class="empty">No se cargaron categorías</div>';
    }
}

function renderCategorias() {
    let html = '<button type="button" class="cat-btn ' +
        (categoriaIdSeleccionada === "TODAS" ? "activa" : "") +
        '" data-cat-id="TODAS" data-cat-nombre="Todas las categorías">Todas</button>';

    categoriasCatalogo.forEach(function (c) {
        const idCat = (c.idCategoria !== undefined) ? c.idCategoria : c.id_categoria;
        const nombreCat = c.nombre || ("Categoría #" + idCat);
        const activa = String(categoriaIdSeleccionada) === String(idCat) ? "activa" : "";

        html += '<button type="button" class="cat-btn ' + activa +
            '" data-cat-id="' + idCat +
            '" data-cat-nombre="' + String(nombreCat).replace(/"/g, "&quot;") + '">' +
            nombreCat + "</button>";
    });

    categoriasLista.innerHTML = html;

    const botones = categoriasLista.querySelectorAll(".cat-btn");
    botones.forEach(function (btn) {
        btn.addEventListener("click", function () {
            categoriaIdSeleccionada = btn.getAttribute("data-cat-id");
            categoriaNombreSeleccionada = btn.getAttribute("data-cat-nombre") || "Productos";
            renderCategorias();
            renderProductos();
        });
    });
}

function obtenerCategoriaIdProducto(p) {
    if (p.idCategoria !== undefined && p.idCategoria !== null) return p.idCategoria;
    if (p.id_categoria !== undefined && p.id_categoria !== null) return p.id_categoria;
    if (p.categoria && p.categoria.idCategoria !== undefined) return p.categoria.idCategoria;
    if (p.categoria && p.categoria.id_categoria !== undefined) return p.categoria.id_categoria;
    return null;
}

function renderProductos() {
    tituloCategoriaEl.textContent = categoriaIdSeleccionada === "TODAS"
        ? "Productos — Todas las categorías"
        : "Productos — " + categoriaNombreSeleccionada;

    const filtrados = productosCatalogo.filter(function (p) {
        const estado = p.estado || "activo";
        if (estado !== "activo") return false;
        if (categoriaIdSeleccionada === "TODAS") return true;

        const prodCatId = obtenerCategoriaIdProducto(p);
        return prodCatId !== null && String(prodCatId) === String(categoriaIdSeleccionada);
    });

    if (filtrados.length === 0) {
        productosGrid.innerHTML = '<div class="empty">No hay productos en esta categoría</div>';
        return;
    }

    productosGrid.innerHTML = filtrados.map(function (p) {
        const id = (p.idProducto !== undefined) ? p.idProducto : p.id_producto;
        const nombre = p.nombre || ("Producto #" + id);
        const precio = Number((p.precioVenta !== undefined) ? p.precioVenta : (p.precio_venta || 0));
        const stock = (p.cantidadDisponible !== undefined) ? p.cantidadDisponible : (p.cantidad_disponible || 0);

        return (
            '<button type="button" class="prod-btn" onclick="agregarProducto(' + id + ')">' +
                '<span class="prod-nombre">' + nombre + "</span>" +
                '<span class="prod-meta">Stock: ' + stock + "</span>" +
                '<span class="prod-precio">$' + precio.toFixed(2) + "</span>" +
            "</button>"
        );
    }).join("");
}

window.agregarProducto = function (idProd) {
    const prod = productosCatalogo.find(function (p) {
        const pid = (p.idProducto !== undefined) ? p.idProducto : p.id_producto;
        return pid === idProd;
    });
    if (!prod) return;

    const nombre = prod.nombre || ("Producto #" + idProd);
    const precio = Number((prod.precioVenta !== undefined) ? prod.precioVenta : (prod.precio_venta || 0));
    const existente = carrito.find(function (i) {
        return i.idProducto === idProd;
    });

    if (existente) {
        existente.cantidad += 1;
    } else {
        carrito.push({ idProducto: idProd, nombre: nombre, cantidad: 1, precio: precio });
    }
    renderCarrito();
};

function renderCarrito() {
    if (carrito.length === 0) {
        carritoBody.innerHTML = '<tr><td colspan="4" class="empty">Aún no has agregado productos</td></tr>';
        totalVentaEl.textContent = "$0.00";
        return;
    }

    let total = 0;
    carritoBody.innerHTML = carrito.map(function (item, idx) {
        const sub = item.cantidad * item.precio;
        total += sub;
        return (
            "<tr>" +
                "<td>" + item.nombre + "</td>" +
                "<td>" + item.cantidad + "</td>" +
                "<td>$" + sub.toFixed(2) + "</td>" +
                '<td><button type="button" class="btn-outline" onclick="quitarItem(' + idx + ')">X</button></td>' +
            "</tr>"
        );
    }).join("");

    totalVentaEl.textContent = "$" + total.toFixed(2);
}

window.quitarItem = function (idx) {
    carrito.splice(idx, 1);
    renderCarrito();
};

document.getElementById("btnLimpiar").addEventListener("click", function () {
    carrito = [];
    renderCarrito();
});

document.getElementById("btnPagar").addEventListener("click", async function () {
    if (!empleadoActual || !empleadoActual.idEmpleado) {
        mostrarRespuesta("Sesión requerida", { error: "Debes iniciar sesión primero." }, true);
        aplicarSesion(null);
        return;
    }
    if (carrito.length === 0) {
        mostrarRespuesta("Venta vacía", { error: "Agrega al menos un producto antes de pagar." }, true);
        return;
    }

    const payload = {
        idEmpleado: empleadoActual.idEmpleado,
        items: carrito.map(function (i) {
            return { idProducto: i.idProducto, cantidad: i.cantidad };
        })
    };

    try {
        const res = await fetch(API_BASE + "/ventas", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        });
        const data = await res.json();
        mostrarRespuesta("POST /api/ventas (" + res.status + ")", data, !res.ok);

        if (res.ok) {
            carrito = [];
            renderCarrito();
            cargarProductos();
            cargarVentas();
        }
    } catch (err) {
        mostrarRespuesta("Error de red", { detalle: err.message }, true);
    }
});

async function cargarProductos() {
    try {
        const res = await fetch(API_BASE + "/productos");
        if (!res.ok) throw new Error("Error al cargar productos");
        productosCatalogo = await res.json();
        renderProductos();
    } catch (err) {
        productosGrid.innerHTML = '<div class="empty">No se pudieron cargar los productos</div>';
    }
}

async function cargarVentas() {
    try {
        const res = await fetch(API_BASE + "/ventas");
        if (!res.ok) throw new Error("Error al cargar ventas");
        const ventas = await res.json();

        if (!Array.isArray(ventas) || ventas.length === 0) {
            ventasBody.innerHTML = '<tr><td colspan="5" class="empty">No hay ventas registradas</td></tr>';
            return;
        }

        ventasBody.innerHTML = ventas.map(function (v) {
            const id = (v.id_venta !== undefined) ? v.id_venta : v.idVenta;
            const fechaRaw = (v.fecha_hora !== undefined) ? v.fecha_hora : (v.fechaHora || "");
            const fecha = String(fechaRaw).replace("T", " ").slice(0, 16);
            const total = Number(v.total || 0).toFixed(2);
            const estado = v.estado || "";
            const btn = estado === "completada"
                ? '<button type="button" class="btn-outline" onclick="prepararAnulacion(' + id + ')">Anular</button>'
                : "-";

            return (
                "<tr>" +
                    "<td>" + id + "</td>" +
                    "<td>" + fecha + "</td>" +
                    "<td>$" + total + "</td>" +
                    '<td class="estado-' + estado + '">' + estado + "</td>" +
                    "<td>" + btn + "</td>" +
                "</tr>"
            );
        }).join("");
    } catch (err) {
        ventasBody.innerHTML = '<tr><td colspan="5" class="empty">Sin ventas para mostrar</td></tr>';
    }
}

window.prepararAnulacion = function (id) {
    document.getElementById("anularIdVenta").value = id;
    document.getElementById("anularMotivo").focus();
};

document.getElementById("btnAnular").addEventListener("click", async function () {
    if (!empleadoActual || !empleadoActual.idEmpleado) {
        aplicarSesion(null);
        return;
    }

    const idVenta = parseInt(document.getElementById("anularIdVenta").value, 10);
    const motivo = document.getElementById("anularMotivo").value.trim();

    if (!idVenta || !motivo) {
        mostrarRespuesta("Validación local", { error: "Ingresa ID de venta y motivo." }, true);
        return;
    }

    try {
        const res = await fetch(API_BASE + "/ventas/" + idVenta + "/anular", {
            method: "PUT",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
                idEmpleadoAnulacion: empleadoActual.idEmpleado,
                motivoAnulacion: motivo
            })
        });
        const data = await res.json();
        mostrarRespuesta("PUT /api/ventas/" + idVenta + "/anular (" + res.status + ")", data, !res.ok);

        if (res.ok) {
            document.getElementById("anularIdVenta").value = "";
            document.getElementById("anularMotivo").value = "";
            cargarProductos();
            cargarVentas();
        }
    } catch (err) {
        mostrarRespuesta("Error de red", { detalle: err.message }, true);
    }
});

document.getElementById("btnRefrescar").addEventListener("click", function () {
    cargarMiembros();
    cargarCategorias();
    cargarProductos();
    cargarVentas();
});

cargarMiembros();
const sesionGuardada = sessionStorage.getItem("tiendapos_emp");
aplicarSesion(sesionGuardada ? JSON.parse(sesionGuardada) : null);
cargarCategorias();
cargarProductos();
cargarVentas();