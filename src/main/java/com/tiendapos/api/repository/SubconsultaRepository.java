package com.tiendapos.api.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class SubconsultaRepository {

    private final JdbcTemplate jdbcTemplate;

    public SubconsultaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // R3.1: Productos con precio superior al promedio de su categoría
    public Object productosSobrePromedioCategoria() {
        String sql = "SELECT p.id_producto, p.codigo, p.nombre, c.nombre AS categoria, "
                + "p.precio_venta, p.cantidad_disponible "
                + "FROM producto p "
                + "INNER JOIN categoria c ON c.id_categoria = p.id_categoria "
                + "WHERE p.precio_venta > ("
                + "    SELECT AVG(p2.precio_venta) "
                + "    FROM producto p2 "
                + "    WHERE p2.id_categoria = p.id_categoria"
                + ") "
                + "ORDER BY c.nombre, p.precio_venta DESC";
        return jdbcTemplate.queryForList(sql);
    }

    // R3.2: Productos sin ventas registradas
    public Object productosSinVentas() {
        String sql = "SELECT p.id_producto, p.codigo, p.nombre, p.precio_venta, "
                + "p.cantidad_disponible, p.estado "
                + "FROM producto p "
                + "WHERE NOT EXISTS ("
                + "    SELECT 1 "
                + "    FROM detalle_venta dv "
                + "    WHERE dv.id_producto = p.id_producto"
                + ") "
                + "ORDER BY p.nombre";
        return jdbcTemplate.queryForList(sql);
    }

    // R3.3: Miembros con compras superiores al promedio por miembro
    public Object miembrosSobrePromedioCompras() {
        String sql = "SELECT e.id_empleado, e.usuario, e.nombre, "
                + "COUNT(v.id_venta) AS total_ventas, "
                + "COALESCE(SUM(v.total), 0) AS monto_total "
                + "FROM empleado e "
                + "INNER JOIN venta v ON v.id_empleado = e.id_empleado "
                + "WHERE v.estado = 'completada' "
                + "GROUP BY e.id_empleado, e.usuario, e.nombre "
                + "HAVING SUM(v.total) > ("
                + "    SELECT AVG(sub.total_empleado) "
                + "    FROM ("
                + "        SELECT SUM(v2.total) AS total_empleado "
                + "        FROM venta v2 "
                + "        WHERE v2.estado = 'completada' "
                + "        GROUP BY v2.id_empleado"
                + "    ) sub"
                + ") "
                + "ORDER BY monto_total DESC";
        return jdbcTemplate.queryForList(sql);
    }
}