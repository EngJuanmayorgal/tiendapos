const API_BASE = "http://localhost:8081/api";
let productosCatalogo = [];
let carrito = [];

const selectProducto = document.getElementById("selectProducto");
const idProductoManual = document.getElementById("idProductoManual");
const cantidadInput = document.getElementById("cantidad");
const carritoBody = document.getElementById("carritoBody");
const totalVentaEl = document.getElementById("totalVenta");
const ventasBody = document.getElementById("ventasBody");
const respuestaApi = document.getElementById("respuestaApi");

function mostrarRespuesta(titulo, data, esError = false) {
    respuestaApi.style.color = esError ? "#fca5a5" : "#86efac";
    respuestaApi.textContent = `[${new Date().toLocaleTimeString()}] ${titulo}\n` +
        JSON.stringify(data, null, 2);
}

async function cargarProductos() {
    try {
        const res = await fetch(`${API_BASE}/productos`);
        if (!res.ok) throw new Error("No se pudo cargar /api/productos");
        productosCatalogo = await res.json();

        selectProducto.innerHTML = `<option value="">-- Selecciona producto --</option>`;
        productosCatalogo.forEach(p => {
            const id = p.idProducto ?? p.id_producto;
            const nombre = p.nombre ?? `Producto #${id}`;
            const precio = p.precioVenta ?? p.precio_venta ?? 0;
            const stock = p.cantidadDisponible ?? p.cantidad_disponible ?? 0;
            const estado = p.estado ?? "activo";

            if (estado === "activo") {
                const opt = document.createElement("option");
                opt.value = id;
                opt.textContent = `${id} - ${nombre} ($${precio} | Stock: ${stock})`;
                selectProducto.appendChild(opt);
            }
        });
    } catch (err) {
        selectProducto.innerHTML = `<option value="">Usa el ID manual -></option>`;
    }
}

function renderCarrito() {
    if (carrito.length === 0) {
        carritoBody.innerHTML = `<tr><td colspan="6" class="empty">Sin productos en el carrito</td></tr>`;
        totalVentaEl.textContent = "$0.00";
        return;
    }

    let total = 0;
    carritoBody.innerHTML = carrito.map((item, idx) => {
        const sub = item.cantidad * item.precio;
        total += sub;
        return `
            <tr>
                <td>${item.idProducto}</td>
                <td>${item.nombre}</td>
                <td>${item.cantidad}</td>
                <td>$${item.precio.toFixed(2)}</td>
                <td>$${sub.toFixed(2)}</td>
                <td><button type="button" class="btn-outline" onclick="quitarItem(${idx})">X</button></td>
            </tr>
        `;
    }).join("");

    totalVentaEl.textContent = `$${total.toFixed(2)}`;
}

window.quitarItem = (idx) => {
    carrito.splice(idx, 1);
    renderCarrito();
};

document.getElementById("btnAgregar").addEventListener("click", () => {
    const idProd = parseInt(idProductoManual.value || selectProducto.value, 10);
    const cant = parseFloat(cantidadInput.value);

    if (!idProd || idProd <= 0 || !cant || cant <= 0) {
        mostrarRespuesta("Validación local", { error: "Selecciona un producto y una cantidad válida." }, true);
        return;
    }

    const prod = productosCatalogo.find(p => (p.idProducto ?? p.id_producto) === idProd);
    const nombre = prod ? (prod.nombre ?? `Producto #${idProd}`) : `Producto #${idProd}`;
    const precio = prod ? Number(prod.precioVenta ?? prod.precio_venta ?? 0) : 0;

    const existente = carrito.find(i => i.idProducto === idProd);
    if (existente) {
        existente.cantidad += cant;
    } else {
        carrito.push({ idProducto: idProd, nombre, cantidad: cant, precio });
    }

    idProductoManual.value = "";
    cantidadInput.value = "1";
    renderCarrito();
});

document.getElementById("btnLimpiar").addEventListener("click", () => {
    carrito = [];
    renderCarrito();
});

document.getElementById("btnRegistrarVenta").addEventListener("click", async () => {
    const idEmpleado = parseInt(document.getElementById("idEmpleado").value, 10);
    if (!idEmpleado || carrito.length === 0) {
        mostrarRespuesta("Validación local", { error: "Ingresa ID empleado y al menos un producto." }, true);
        return;
    }

    const payload = {
        idEmpleado,
        items: carrito.map(i => ({ idProducto: i.idProducto, cantidad: i.cantidad }))
    };

    try {
        const res = await fetch(`${API_BASE}/ventas`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        });
        const data = await res.json();
        mostrarRespuesta(`POST /api/ventas (${res.status})`, data, !res.ok);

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

async function cargarVentas() {
    try {
        const res = await fetch(`${API_BASE}/ventas`);
        if (!res.ok) throw new Error("Endpoint GET /api/ventas no disponible");
        const ventas = await res.json();

        if (!Array.isArray(ventas) || ventas.length === 0) {
            ventasBody.innerHTML = `<tr><td colspan="5" class="empty">No hay ventas registradas</td></tr>`;
            return;
        }

        ventasBody.innerHTML = ventas.map(v => {
            const id = v.id_venta ?? v.idVenta;
            const fecha = (v.fecha_hora ?? v.fechaHora ?? "").toString().replace("T", " ").slice(0, 16);
            const total = Number(v.total ?? 0).toFixed(2);
            const estado = v.estado ?? "";
            const btn = estado === "completada"
                ? `<button type="button" class="btn-outline" onclick="prepararAnulacion(${id})">Anular</button>`
                : "-";

            return `
                <tr>
                    <td>${id}</td>
                    <td>${fecha}</td>
                    <td>$${total}</td>
                    <td class="estado-${estado}">${estado}</td>
                    <td>${btn}</td>
                </tr>
            `;
        }).join("");
    } catch (err) {
        ventasBody.innerHTML = `<tr><td colspan="5" class="empty">Usa el formulario superior para anular por ID</td></tr>`;
    }
}

window.prepararAnulacion = (id) => {
    document.getElementById("anularIdVenta").value = id;
    document.getElementById("anularMotivo").focus();
};

document.getElementById("btnAnular").addEventListener("click", async () => {
    const idVenta = parseInt(document.getElementById("anularIdVenta").value, 10);
    const idEmpleadoAnulacion = parseInt(document.getElementById("anularIdEmpleado").value, 10);
    const motivo = document.getElementById("anularMotivo").value.trim();

    if (!idVenta || !idEmpleadoAnulacion || !motivo) {
        mostrarRespuesta("Validación local", { error: "Completa ID venta, ID empleado y motivo." }, true);
        return;
    }

    try {
        const res = await fetch(`${API_BASE}/ventas/${idVenta}/anular`, {
            method: "PUT",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ idEmpleadoAnulacion, motivo })
        });
        const data = await res.json();
        mostrarRespuesta(`PUT /api/ventas/${idVenta}/anular (${res.status})`, data, !res.ok);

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

document.getElementById("btnRefrescar").addEventListener("click", () => {
    cargarProductos();
    cargarVentas();
});

cargarProductos();
cargarVentas();