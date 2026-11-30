package com.tiendapos.api.repository;

import com.tiendapos.api.model.Miembro;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class MiembroRepository {

    private final JdbcTemplate jdbcTemplate;

    public MiembroRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper rowMapper = new RowMapper() {
        @Override
        public Object mapRow(ResultSet rs, int rowNum) throws SQLException {
            Miembro m = new Miembro();
            m.setIdMiembro(rs.getInt("id_miembro"));
            m.setDocumento(rs.getString("documento"));
            m.setNombre(rs.getString("nombre"));
            m.setTelefono(rs.getString("telefono"));
            Date fecha = rs.getDate("fecha_afiliacion");
            if (fecha != null) {
                m.setFechaAfiliacion(fecha.toLocalDate());
            }
            m.setAutorizaMensajes(rs.getBoolean("autoriza_mensajes"));
            m.setEstado(rs.getString("estado"));
            return m;
        }
    };

    public Object listarTodos() {
        String sql = "SELECT id_miembro, documento, nombre, telefono, fecha_afiliacion, "
                + "autoriza_mensajes, estado FROM miembro ORDER BY id_miembro";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Object buscarPorId(int id) {
        String sql = "SELECT id_miembro, documento, nombre, telefono, fecha_afiliacion, "
                + "autoriza_mensajes, estado FROM miembro WHERE id_miembro = ?";
        List lista = jdbcTemplate.query(sql, rowMapper, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public Object crear(Miembro m) {
        String sql = "INSERT INTO miembro (documento, nombre, telefono, fecha_afiliacion, "
                + "autoriza_mensajes, estado) VALUES (?, ?, ?, ?, ?, ?) "
                + "RETURNING id_miembro, documento, nombre, telefono, fecha_afiliacion, "
                + "autoriza_mensajes, estado";
        LocalDate fecha = m.getFechaAfiliacion() != null ? m.getFechaAfiliacion() : LocalDate.now();
        boolean autoriza = m.getAutorizaMensajes() != null ? m.getAutorizaMensajes() : false;
        String estado = (m.getEstado() != null && !m.getEstado().isBlank()) ? m.getEstado() : "activo";
        return jdbcTemplate.queryForObject(sql, rowMapper,
                m.getDocumento(), m.getNombre(), m.getTelefono(),
                Date.valueOf(fecha), autoriza, estado);
    }

    public Object actualizar(int id, Miembro m) {
        String sql = "UPDATE miembro SET documento = ?, nombre = ?, telefono = ?, "
                + "fecha_afiliacion = ?, autoriza_mensajes = ?, estado = ? "
                + "WHERE id_miembro = ? "
                + "RETURNING id_miembro, documento, nombre, telefono, fecha_afiliacion, "
                + "autoriza_mensajes, estado";
        LocalDate fecha = m.getFechaAfiliacion() != null ? m.getFechaAfiliacion() : LocalDate.now();
        boolean autoriza = m.getAutorizaMensajes() != null ? m.getAutorizaMensajes() : false;
        String estado = (m.getEstado() != null && !m.getEstado().isBlank()) ? m.getEstado() : "activo";
        List lista = jdbcTemplate.query(sql, rowMapper,
                m.getDocumento(), m.getNombre(), m.getTelefono(),
                Date.valueOf(fecha), autoriza, estado, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public boolean eliminar(int id) {
        return jdbcTemplate.update("DELETE FROM miembro WHERE id_miembro = ?", id) > 0;
    }
}