package com.tiendapos.api.repository;

import com.tiendapos.api.model.Empleado;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class EmpleadoRepository {

    private final JdbcTemplate jdbcTemplate;

    public EmpleadoRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper rowMapper = new RowMapper() {
        @Override
        public Object mapRow(ResultSet rs, int rowNum) throws SQLException {
            Empleado e = new Empleado();
            e.setIdEmpleado(rs.getInt("id_empleado"));
            e.setUsuario(rs.getString("usuario"));
            e.setNombre(rs.getString("nombre"));
            e.setContrasenaHash(rs.getString("contrasena_hash"));
            return e;
        }
    };

    public Object listarTodos() {
        String sql = "SELECT id_empleado, usuario, nombre, contrasena_hash "
                + "FROM empleado ORDER BY id_empleado";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Object buscarPorId(int id) {
        String sql = "SELECT id_empleado, usuario, nombre, contrasena_hash "
                + "FROM empleado WHERE id_empleado = ?";
        List lista = jdbcTemplate.query(sql, rowMapper, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public Object crear(Empleado e) {
        String sql = "INSERT INTO empleado (usuario, nombre, contrasena_hash) "
                + "VALUES (?, ?, ?) "
                + "RETURNING id_empleado, usuario, nombre, contrasena_hash";
        String pass = (e.getContrasenaHash() != null && !e.getContrasenaHash().isBlank())
                ? e.getContrasenaHash() : "hash_temporal";
        return jdbcTemplate.queryForObject(sql, rowMapper, e.getUsuario(), e.getNombre(), pass);
    }

    public Object actualizar(int id, Empleado e) {
        String sql = "UPDATE empleado SET usuario = ?, nombre = ?, contrasena_hash = ? "
                + "WHERE id_empleado = ? "
                + "RETURNING id_empleado, usuario, nombre, contrasena_hash";
        String pass = (e.getContrasenaHash() != null && !e.getContrasenaHash().isBlank())
                ? e.getContrasenaHash() : "hash_temporal";
        List lista = jdbcTemplate.query(sql, rowMapper, e.getUsuario(), e.getNombre(), pass, id);
        if (lista.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(lista.get(0));
    }

    public boolean eliminar(int id) {
        return jdbcTemplate.update("DELETE FROM empleado WHERE id_empleado = ?", id) > 0;
    }
}