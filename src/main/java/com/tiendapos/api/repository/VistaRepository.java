package com.tiendapos.api.repository;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class VistaRepository {

    private final JdbcTemplate jdbcTemplate;

    public VistaRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    // R4.1: Consultar vista de inventario por producto
    public Object consultarInventarioProductos() {
        String sql = "SELECT id_producto, codigo, producto, categoria, unidad_medida, "
                + "precio_venta, cantidad_disponible, stock_minimo, alerta_stock, estado "
                + "FROM vw_productos_inventario ORDER BY id_producto";
        return jdbcTemplate.queryForList(sql);
    }

    // R4.2: Consultar vista consolidada de ventas
    public Object consultarResumenVentas() {
        String sql = "SELECT id_venta, fecha_hora, estado, empleado, "
                + "items_distintos, unidades_totales, total, motivo_anulacion "
                + "FROM vw_resumen_ventas ORDER BY id_venta DESC";
        return jdbcTemplate.queryForList(sql);
    }

    // R4.3: Consultar vista de ranking de productos más vendidos
    public Object consultarRankingProductos() {
        String sql = "SELECT id_producto, codigo, producto, categoria, "
                + "unidades_vendidas, ingreso_generado "
                + "FROM vw_ranking_productos_vendidos ORDER BY unidades_vendidas DESC";
        return jdbcTemplate.queryForList(sql);
    }
}