-- =====================================================================
-- TiendaPOS - Script 05: pruebas de integridad (cada sentencia DEBE fallar)
-- Ejecutar sentencia por sentencia (o con psql sin ON_ERROR_STOP) para ver
-- el error de cada restricción. No modifica datos si todas fallan.
-- =====================================================================
-- 1) CHECK: unidad de medida no permitida (RN-07)
INSERT INTO producto (codigo,nombre,id_categoria,unidad_medida,precio_venta,cantidad_disponible,stock_minimo)
VALUES ('P-900','Prueba',1,'caja',1000,1,1);
-- 2) CHECK: precio de venta en cero (RN-05)
INSERT INTO producto (codigo,nombre,id_categoria,unidad_medida,precio_venta,cantidad_disponible,stock_minimo)
VALUES ('P-901','Prueba',1,'unidad',0,1,1);
-- 3) FK RESTRICT: borrar una categoría que tiene productos (RN-04)
DELETE FROM categoria WHERE id_categoria = 1;
-- 4) NOT NULL: categoría sin nombre
INSERT INTO categoria (descripcion) VALUES ('sin nombre');
-- 5) UNIQUE: segundo pago para la misma venta (RN-15)
INSERT INTO pago (id_venta,metodo,monto,valor_recibido,cambio) VALUES (8,'efectivo',21000,21000,0);
-- 6) Trigger: vender más de lo disponible (RN-11)
BEGIN; INSERT INTO venta (id_empleado) VALUES (1);
INSERT INTO detalle_venta (id_venta,id_producto,cantidad,precio_unitario)
VALUES (currval('venta_id_venta_seq'),3,9999,12000); ROLLBACK;
-- 7) Trigger: volver 'completada' una venta anulada (RN-20)
UPDATE venta SET estado='completada', motivo_anulacion=NULL, fecha_hora_anulacion=NULL,
       id_empleado_anulacion=NULL WHERE id_venta = 9;
