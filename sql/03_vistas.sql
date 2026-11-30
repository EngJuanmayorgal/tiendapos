-- =====================================================================
-- TiendaPOS - Script 03: vistas (R4)
-- =====================================================================

-- VISTA: vw_productos_inventario
-- Combina las tablas producto y categoria.
-- Muestra el inventario por producto con su categoría y una alerta
-- 'STOCK_BAJO' cuando cantidad_disponible <= stock_minimo (RF-07).
-- Usada en el endpoint GET /api/consultas/vistas/inventario-productos.
CREATE OR REPLACE VIEW vw_productos_inventario AS
SELECT p.id_producto,
       p.codigo,
       p.nombre AS producto,
       c.nombre AS categoria,
       p.unidad_medida,
       p.precio_venta,
       p.cantidad_disponible,
       p.stock_minimo,
       CASE WHEN p.cantidad_disponible <= p.stock_minimo
            THEN 'STOCK_BAJO' ELSE 'NORMAL' END AS alerta_stock,
       p.estado
  FROM producto p
  JOIN categoria c ON c.id_categoria = p.id_categoria;

-- VISTA: vw_ranking_productos_vendidos
-- Combina las tablas producto, categoria y detalle_venta (LEFT JOIN).
-- Muestra las unidades vendidas y el ingreso generado por cada producto;
-- los productos que nunca se han vendido aparecen con 0.
-- Usada en el endpoint GET /api/consultas/vistas/ranking-productos.
CREATE OR REPLACE VIEW vw_ranking_productos_vendidos AS
SELECT p.id_producto,
       p.codigo,
       p.nombre AS producto,
       c.nombre AS categoria,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(dv.subtotal), 0) AS ingreso_generado
  FROM producto p
  JOIN categoria c ON c.id_categoria = p.id_categoria
  LEFT JOIN detalle_venta dv ON dv.id_producto = p.id_producto
 GROUP BY p.id_producto, p.codigo, p.nombre, c.nombre;

-- VISTA: vw_resumen_ventas
-- Combina las tablas venta, empleado y detalle_venta (LEFT JOIN).
-- Muestra por venta: cajero, número de ítems distintos, unidades totales,
-- total, estado y motivo de anulación (RF-15, RF-22).
-- Usada en el endpoint GET /api/consultas/vistas/resumen-ventas.
CREATE OR REPLACE VIEW vw_resumen_ventas AS
SELECT v.id_venta,
       v.fecha_hora,
       v.estado,
       e.nombre AS empleado,
       COUNT(dv.id_producto) AS items_distintos,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_totales,
       v.total,
       v.motivo_anulacion
  FROM venta v
  JOIN empleado e ON e.id_empleado = v.id_empleado
  LEFT JOIN detalle_venta dv ON dv.id_venta = v.id_venta
 GROUP BY v.id_venta, v.fecha_hora, v.estado, e.nombre, v.total, v.motivo_anulacion;
