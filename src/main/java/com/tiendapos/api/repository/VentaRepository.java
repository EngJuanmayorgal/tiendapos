package com.tiendapos.api.repository;

import com.tiendapos.api.model.Venta;
import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class VentaRepository {

    private final JdbcTemplate jdbcTemplate;

    public VentaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper rowMapper = new RowMapper() {
        @Override
        public Object mapRow(ResultSet rs, int rowNum) throws SQLException {
            Venta v = new Venta();
            v.setIdVenta(rs.getInt("id_venta"));
            Timestamp fh = rs.getTimestamp("fecha_hora");
            if (fh != null) {
                v.setFechaHora(fh.toLocalDateTime());
            }
            v.setTotal(rs.getBigDecimal("total"));
            v.setEstado(rs.getString("estado"));
            v.setMotivoAnulacion(rs.getString("motivo_anulacion"));
            Timestamp fha = rs.getTimestamp("fecha_hora_anulacion");
            if (fha != null) {
                v.setFechaHoraAnulacion(fha.toLocalDateTime());
            }
            v.setIdEmpleado(rs.getInt("id_empleado"));
            int idEmpAnul = rs.getInt("id_empleado_anulacion");
            if (!rs.wasNull()) {
                v.setIdEmpleadoAnulacion(idEmpAnul);
            }
            return v;
        }
    };

    public Object listarTodas() {
        String sql = "SELECT id_venta, fecha_hora, total, estado, motivo_anulacion, "
                + "fecha_hora_anulacion, id_empleado, id_empleado_anulacion "
                + "FROM venta ORDER BY id_venta DESC";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Object buscarPorId(int id) {
        String sql = "SELECT id_venta, fecha_hora, total, estado, motivo_anulacion, "
                + "fecha_hora_anulacion, id_empleado, id_empleado_anulacion "
                + "FROM venta WHERE id_venta = ?";
        List lista = jdbcTemplate.query(sql, rowMapper, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public int insertarVenta(int idEmpleado, BigDecimal total) {
        String sql = "INSERT INTO venta (fecha_hora, total, estado, id_empleado) "
                + "VALUES (NOW(), ?, 'completada', ?) RETURNING id_venta";
        Integer id = jdbcTemplate.queryForObject(sql, Integer.class, total, idEmpleado);
        return id != null ? id : 0;
    }

    public int insertarDetalle(int idVenta, int idProducto, int cantidad, BigDecimal precioUnitario, BigDecimal subtotal) {
        String sql = "INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario, subtotal) "
                + "VALUES (?, ?, ?, ?, ?)";
        return jdbcTemplate.update(sql, idVenta, idProducto, cantidad, precioUnitario, subtotal);
    }

    public int descontarStock(int idProducto, int cantidad) {
        String sql = "UPDATE producto SET cantidad_disponible = cantidad_disponible - ? "
                + "WHERE id_producto = ? AND cantidad_disponible >= ?";
        return jdbcTemplate.update(sql, cantidad, idProducto, cantidad);
    }

    public int devolverStock(int idProducto, int cantidad) {
        String sql = "UPDATE producto SET cantidad_disponible = cantidad_disponible + ? "
                + "WHERE id_producto = ?";
        return jdbcTemplate.update(sql, cantidad, idProducto);
    }

    public int marcarAnulada(int idVenta, int idEmpleadoAnulacion, String motivo) {
        String sql = "UPDATE venta SET estado = 'anulada', motivo_anulacion = ?, "
                + "fecha_hora_anulacion = NOW(), id_empleado_anulacion = ? "
                + "WHERE id_venta = ? AND estado <> 'anulada'";
        return jdbcTemplate.update(sql, motivo, idEmpleadoAnulacion, idVenta);
    }
}