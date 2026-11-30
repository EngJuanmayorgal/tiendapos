package com.tiendapos.api.repository;

import com.tiendapos.api.model.Promocion;
import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class PromocionRepository {

    private final JdbcTemplate jdbcTemplate;

    public PromocionRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper rowMapper = new RowMapper() {
        @Override
        public Object mapRow(ResultSet rs, int rowNum) throws SQLException {
            Promocion p = new Promocion();
            p.setIdPromocion(rs.getInt("id_promocion"));
            p.setCodigo(rs.getString("codigo"));
            p.setNombre(rs.getString("nombre"));
            p.setDescripcion(rs.getString("descripcion"));
            Date ini = rs.getDate("fecha_inicio");
            if (ini != null) {
                p.setFechaInicio(ini.toLocalDate());
            }
            Date fin = rs.getDate("fecha_fin");
            if (fin != null) {
                p.setFechaFin(fin.toLocalDate());
            }
            return p;
        }
    };

    public Object listarTodas() {
        String sql = "SELECT id_promocion, codigo, nombre, descripcion, fecha_inicio, fecha_fin "
                + "FROM promocion ORDER BY id_promocion";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Object buscarPorId(int id) {
        String sql = "SELECT id_promocion, codigo, nombre, descripcion, fecha_inicio, fecha_fin "
                + "FROM promocion WHERE id_promocion = ?";
        List lista = jdbcTemplate.query(sql, rowMapper, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public Object crear(Promocion p) {
        String sql = "INSERT INTO promocion (codigo, nombre, descripcion, fecha_inicio, fecha_fin) "
                + "VALUES (?, ?, ?, ?, ?) "
                + "RETURNING id_promocion, codigo, nombre, descripcion, fecha_inicio, fecha_fin";
        return jdbcTemplate.queryForObject(sql, rowMapper,
                p.getCodigo(), p.getNombre(), p.getDescripcion(),
                Date.valueOf(p.getFechaInicio()), Date.valueOf(p.getFechaFin()));
    }

    public Object actualizar(int id, Promocion p) {
        String sql = "UPDATE promocion SET codigo = ?, nombre = ?, descripcion = ?, "
                + "fecha_inicio = ?, fecha_fin = ? WHERE id_promocion = ? "
                + "RETURNING id_promocion, codigo, nombre, descripcion, fecha_inicio, fecha_fin";
        List lista = jdbcTemplate.query(sql, rowMapper,
                p.getCodigo(), p.getNombre(), p.getDescripcion(),
                Date.valueOf(p.getFechaInicio()), Date.valueOf(p.getFechaFin()), id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public boolean eliminar(int id) {
        return jdbcTemplate.update("DELETE FROM promocion WHERE id_promocion = ?", id) > 0;
    }
}