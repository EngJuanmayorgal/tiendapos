package com.tiendapos.api.service;

import com.tiendapos.api.config.RecursoNoEncontradoException;
import com.tiendapos.api.model.AnulacionVentaRequest;
import com.tiendapos.api.model.ItemVentaRequest;
import com.tiendapos.api.model.VentaRequest;
import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class VentaService {

    private final JdbcTemplate jdbcTemplate;

    public VentaService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Transactional(rollbackFor = Exception.class)
    public Object registrarVenta(VentaRequest request) {
        if (request == null || request.getIdEmpleado() == null) {
            throw new IllegalArgumentException("El idEmpleado es obligatorio");
        }
        if (request.getItems() == null || request.getItems().isEmpty()) {
            throw new IllegalArgumentException("La venta debe incluir al menos un producto");
        }

        Integer existeEmpleado = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM empleado WHERE id_empleado = ?",
                Integer.class,
                request.getIdEmpleado()
        );
        if (existeEmpleado == null || existeEmpleado == 0) {
            throw new RecursoNoEncontradoException("No existe el empleado con id " + request.getIdEmpleado());
        }

        BigDecimal totalVenta = BigDecimal.ZERO;
        List items = request.getItems();

        for (int i = 0; i < items.size(); i++) {
            ItemVentaRequest item = (ItemVentaRequest) items.get(i);
            if (item.getIdProducto() == null || item.getCantidad() == null
                    || item.getCantidad().compareTo(BigDecimal.ZERO) <= 0) {
                throw new IllegalArgumentException("Cada item requiere idProducto y cantidad mayor a cero");
            }

            List filasProd = jdbcTemplate.queryForList(
                    "SELECT id_producto, nombre, precio_venta, cantidad_disponible "
                    + "FROM producto WHERE id_producto = ?",
                    item.getIdProducto()
            );
            if (filasProd.isEmpty()) {
                throw new RecursoNoEncontradoException("No existe el producto con id " + item.getIdProducto());
            }

            Map prod = (Map) filasProd.get(0);
            BigDecimal precioUnitario = new BigDecimal(prod.get("precio_venta").toString());
            BigDecimal stockActual = new BigDecimal(prod.get("cantidad_disponible").toString());

            if (stockActual.compareTo(item.getCantidad()) < 0) {
                throw new IllegalArgumentException(
                        "Stock insuficiente para el producto " + prod.get("nombre")
                        + " (disponible: " + stockActual + ", solicitado: " + item.getCantidad() + ")"
                );
            }

            BigDecimal subtotalLinea = precioUnitario.multiply(item.getCantidad());
            totalVenta = totalVenta.add(subtotalLinea);
        }

        Integer idVenta = jdbcTemplate.queryForObject(
                "INSERT INTO venta (fecha_hora, total, estado, id_empleado) "
                + "VALUES (?, ?, 'completada', ?) RETURNING id_venta",
                Integer.class,
                Timestamp.valueOf(LocalDateTime.now()),
                totalVenta,
                request.getIdEmpleado()
        );

        for (int i = 0; i < items.size(); i++) {
            ItemVentaRequest item = (ItemVentaRequest) items.get(i);
            List filasProd = jdbcTemplate.queryForList(
                    "SELECT precio_venta FROM producto WHERE id_producto = ?",
                    item.getIdProducto()
            );
            Map prod = (Map) filasProd.get(0);
            BigDecimal precioUnitario = new BigDecimal(prod.get("precio_venta").toString());
            BigDecimal subtotalLinea = precioUnitario.multiply(item.getCantidad());

            jdbcTemplate.update(
                    "INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario) "
                    + "VALUES (?, ?, ?, ?)",
                    idVenta,
                    item.getIdProducto(),
                    item.getCantidad(),
                    precioUnitario
            );

        }

        Map respuesta = new HashMap();
        respuesta.put("idVenta", idVenta);
        respuesta.put("estado", "completada");
        respuesta.put("total", totalVenta);
        respuesta.put("mensaje", "Venta registrada correctamente");
        return respuesta;
    }

    @Transactional(rollbackFor = Exception.class)
    public Object anularVenta(int idVenta, AnulacionVentaRequest request) {
        if (request == null || request.getIdEmpleadoAnulacion() == null) {
            throw new IllegalArgumentException("El idEmpleadoAnulacion es obligatorio");
        }
        if (request.getMotivoAnulacion() == null || request.getMotivoAnulacion().isBlank()) {
            throw new IllegalArgumentException("El motivoAnulacion es obligatorio");
        }

        Integer existeEmpAnul = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM empleado WHERE id_empleado = ?",
                Integer.class,
                request.getIdEmpleadoAnulacion()
        );
        if (existeEmpAnul == null || existeEmpAnul == 0) {
            throw new RecursoNoEncontradoException("No existe el empleado anulador con id " + request.getIdEmpleadoAnulacion());
        }

        List ventas = jdbcTemplate.queryForList(
                "SELECT id_venta, estado FROM venta WHERE id_venta = ?",
                idVenta
        );
        if (ventas.isEmpty()) {
            throw new RecursoNoEncontradoException("No existe la venta con id " + idVenta);
        }

        Map filaVenta = (Map) ventas.get(0);
        String estadoActual = String.valueOf(filaVenta.get("estado"));
        if ("anulada".equalsIgnoreCase(estadoActual)) {
            throw new IllegalArgumentException("La venta " + idVenta + " ya se encuentra anulada");
        }

        List detalles = jdbcTemplate.queryForList(
                "SELECT id_producto, cantidad FROM detalle_venta WHERE id_venta = ?",
                idVenta
        );
        for (int i = 0; i < detalles.size(); i++) {
            Map det = (Map) detalles.get(i);
            Integer idProducto = Integer.valueOf(det.get("id_producto").toString());
            BigDecimal cantidad = new BigDecimal(det.get("cantidad").toString());

            jdbcTemplate.update(
                    "UPDATE producto SET cantidad_disponible = cantidad_disponible + ? "
                    + "WHERE id_producto = ?",
                    cantidad,
                    idProducto
            );
        }

        jdbcTemplate.update(
                "UPDATE venta SET estado = 'anulada', motivo_anulacion = ?, "
                + "fecha_hora_anulacion = ?, id_empleado_anulacion = ? "
                + "WHERE id_venta = ?",
                request.getMotivoAnulacion(),
                Timestamp.valueOf(LocalDateTime.now()),
                request.getIdEmpleadoAnulacion(),
                idVenta
        );

        Map respuesta = new HashMap();
        respuesta.put("idVenta", idVenta);
        respuesta.put("estado", "anulada");
        respuesta.put("mensaje", "Venta anulada y stock restaurado");
        return respuesta;
    }
    public List listarVentas() {
    return jdbcTemplate.queryForList(
            "SELECT id_venta, fecha_hora, total, estado "
            + "FROM venta ORDER BY id_venta DESC LIMIT 20"
    );

}
}
