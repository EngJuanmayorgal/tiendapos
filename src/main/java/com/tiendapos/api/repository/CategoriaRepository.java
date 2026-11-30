package com.tiendapos.api.repository;

import com.tiendapos.api.model.Categoria;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class CategoriaRepository {

    private final JdbcTemplate jdbcTemplate;

    public CategoriaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper rowMapper = new RowMapper() {
        @Override
        public Object mapRow(ResultSet rs, int rowNum) throws SQLException {
            Categoria c = new Categoria();
            c.setIdCategoria(rs.getInt("id_categoria"));
            c.setNombre(rs.getString("nombre"));
            c.setDescripcion(rs.getString("descripcion"));
            return c;
        }
    };

    public Object listarTodas() {
        String sql = "SELECT id_categoria, nombre, descripcion FROM categoria ORDER BY id_categoria";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Object buscarPorId(int id) {
        String sql = "SELECT id_categoria, nombre, descripcion FROM categoria WHERE id_categoria = ?";
        List lista = jdbcTemplate.query(sql, rowMapper, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public Object crear(Categoria c) {
        String sql = "INSERT INTO categoria (nombre, descripcion) VALUES (?, ?) "
                + "RETURNING id_categoria, nombre, descripcion";
        return jdbcTemplate.queryForObject(sql, rowMapper, c.getNombre(), c.getDescripcion());
    }

    public Object actualizar(int id, Categoria c) {
        String sql = "UPDATE categoria SET nombre = ?, descripcion = ? WHERE id_categoria = ? "
                + "RETURNING id_categoria, nombre, descripcion";
        List lista = jdbcTemplate.query(sql, rowMapper, c.getNombre(), c.getDescripcion(), id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public boolean eliminar(int id) {
        return jdbcTemplate.update("DELETE FROM categoria WHERE id_categoria = ?", id) > 0;
    }
}