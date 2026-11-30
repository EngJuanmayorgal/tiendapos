package com.tiendapos.api.repository;

import com.tiendapos.api.model.Producto;
import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

@Repository
public class ProductoRepository {

    private final JdbcTemplate jdbcTemplate;

    public ProductoRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<Producto> rowMapper = new RowMapper<Producto>() {
        @Override
        public Producto mapRow(ResultSet rs, int rowNum) throws SQLException {
            Producto p = new Producto();
            p.setIdProducto(rs.getInt("id_producto"));
            p.setIdCategoria(rs.getInt("id_categoria"));
            p.setCodigo(rs.getString("codigo"));
            p.setNombre(rs.getString("nombre"));
            p.setDescripcion(rs.getString("descripcion"));
            p.setUnidadMedida(rs.getString("unidad_medida"));
            p.setPrecioVenta(rs.getBigDecimal("precio_venta"));
            p.setCantidadDisponible(rs.getBigDecimal("cantidad_disponible"));
            p.setStockMinimo(rs.getBigDecimal("stock_minimo"));
            p.setEstado(rs.getString("estado"));
            return p;
        }
    };

    public List<Producto> listarTodos() {
        String sql = "SELECT id_producto, id_categoria, codigo, nombre, descripcion, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, estado "
                + "FROM producto ORDER BY id_producto";
        return jdbcTemplate.query(sql, rowMapper);
    }

    public Optional<Producto> buscarPorId(int id) {
        String sql = "SELECT id_producto, id_categoria, codigo, nombre, descripcion, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, estado "
                + "FROM producto WHERE id_producto = ?";
        List<Producto> lista = jdbcTemplate.query(sql, rowMapper, id);
        return lista.stream().findFirst();
    }

    public Producto crear(Producto p) {
        String sql = "INSERT INTO producto (id_categoria, codigo, nombre, descripcion, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, estado) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) "
                + "RETURNING id_producto, id_categoria, codigo, nombre, descripcion, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, estado";
        BigDecimal cantidad = p.getCantidadDisponible() != null ? p.getCantidadDisponible() : BigDecimal.ZERO;
        BigDecimal minimo = p.getStockMinimo() != null ? p.getStockMinimo() : BigDecimal.ZERO;
        String estado = (p.getEstado() != null && !p.getEstado().isBlank()) ? p.getEstado() : "ACTIVO";
        return jdbcTemplate.queryForObject(sql, rowMapper,
                p.getIdCategoria(), p.getCodigo(), p.getNombre(), p.getDescripcion(),
                p.getUnidadMedida(), p.getPrecioVenta(), cantidad, minimo, estado);
    }

    public Optional<Producto> actualizar(int id, Producto p) {
        String sql = "UPDATE producto SET id_categoria = ?, codigo = ?, nombre = ?, descripcion = ?, "
                + "unidad_medida = ?, precio_venta = ?, cantidad_disponible = ?, stock_minimo = ?, estado = ? "
                + "WHERE id_producto = ? "
                + "RETURNING id_producto, id_categoria, codigo, nombre, descripcion, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, estado";
        List<Producto> lista = jdbcTemplate.query(sql, rowMapper,
                p.getIdCategoria(), p.getCodigo(), p.getNombre(), p.getDescripcion(),
                p.getUnidadMedida(), p.getPrecioVenta(), p.getCantidadDisponible(),
                p.getStockMinimo(), p.getEstado(), id);
        return lista.stream().findFirst();
    }

    public boolean eliminar(int id) {
        String sql = "DELETE FROM producto WHERE id_producto = ?";
        return jdbcTemplate.update(sql, id) > 0;
    }
}