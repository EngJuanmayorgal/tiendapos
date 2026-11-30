-- =====================================================================
-- TiendaPOS - Script 04: datos de prueba
-- Incluye registros "sin relación" a propósito (categoría Aseo sin productos,
-- producto P-010 nunca vendido, P-011 inactivo, miembros sin mensajes,
-- promoción futura PRM-005, venta 9 anulada, cierre con diferencia).
-- Usuarios de prueba: cajero1..cajero3, relevo1, relevo2 con contraseñas
-- '1','2','3','4','5' (se guarda su hash SHA-256, nunca el texto plano).
-- =====================================================================

INSERT INTO categoria (nombre, descripcion) VALUES
('Panes',    'Pan tajado, pan de bono y productos de panaderia'),
('Carnes',   'Carnes de res, pollo y cerdo que se venden por peso'),
('Bebidas',  'Gaseosas, aguas y jugos'),
('Lacteos',  'Leche, quesos y derivados'),
('Despensa', 'Granos, aceites y productos de cocina'),
('Aseo',     'Productos de aseo del hogar (aun sin productos registrados)');

INSERT INTO empleado (usuario, nombre, contrasena_hash) VALUES
('cajero1', 'Marta Lucia Rodriguez', '6b86b273ff34fce19d6b804eff5a3f5747ada4eaa22f1d49c01e52ddb7875b4b'),
('cajero2', 'Carlos Andres Pineda',  'd4735e3a265e16eee03f59718b9b5d03019c07d8b6c51f90da3a666eec13ab35'),
('cajero3', 'Diana Patricia Gomez',  '4e07408562bedb8b60ce05c1decfe3ad16b72230967de01f640b7e4729b49fce'),
('relevo1', 'Jorge Eliecer Beltran', '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a'),
('relevo2', 'Sandra Milena Castro',  'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d');

INSERT INTO producto (codigo, nombre, descripcion, id_categoria, unidad_medida,
                      precio_venta, cantidad_disponible, stock_minimo, estado) VALUES
('P-001','Pan tajado 500 g','Pan tajado blanco bolsa de 500 g',1,'unidad',6500,30,10,'activo'),
('P-002','Pan de bono','Pan de bono horneado del dia',1,'unidad',1500,60,20,'activo'),
('P-003','Carne molida de res','Carne molida de res, se vende por libra',2,'libra',12000,9,8,'activo'),
('P-004','Pechuga de pollo','Pechuga de pollo sin hueso, por libra',2,'libra',9500,20,8,'activo'),
('P-005','Gaseosa 1.5 L','Gaseosa cola botella de 1.5 litros',3,'unidad',6000,24,10,'activo'),
('P-006','Agua 600 ml','Agua sin gas botella de 600 ml',3,'unidad',2000,48,12,'activo'),
('P-007','Leche entera 1 L','Leche entera larga vida bolsa de 1 litro',4,'litro',3800,30,10,'activo'),
('P-008','Queso campesino','Queso campesino fresco, por libra',4,'libra',11000,5,4,'activo'),
('P-009','Arroz 1 kg','Arroz blanco de 1 kilogramo',5,'kilogramo',4800,40,10,'activo'),
('P-010','Aceite de girasol 1 L','Aceite vegetal de girasol botella de 1 L',5,'litro',12900,6,6,'activo'),
('P-011','Jugo de frutas 1 L','Jugo de frutas (producto descontinuado)',3,'litro',5200,0,5,'inactivo');

-- Las entradas suman stock por trigger (RF-06)
INSERT INTO entrada_mercancia (id_producto, id_empleado, cantidad, fecha_hora) VALUES
(1,1,24,'2026-10-17 07:30'),(2,2,48,'2026-10-17 07:40'),(3,1,15,'2026-10-19 07:45'),
(5,3,24,'2026-10-20 14:00'),(6,2,48,'2026-10-21 08:00'),(10,1,12,'2026-10-22 08:10');

INSERT INTO cambio_precio (id_producto, id_empleado, precio_anterior, precio_nuevo, fecha_hora) VALUES
(1,1,6200,6500,'2026-10-10 08:00'),(5,1,5800,6000,'2026-10-12 08:05'),
(3,2,11500,12000,'2026-10-14 07:50'),(7,2,3600,3800,'2026-10-15 08:20'),
(10,1,12500,12900,'2026-10-16 08:15');

INSERT INTO promocion (codigo, nombre, descripcion, fecha_inicio, fecha_fin) VALUES
('PRM-001','Desayuno campesino','Pan de bono y leche a precio especial','2026-10-01','2026-10-10'),
('PRM-002','Fin de mes con gaseosa','Gaseosa y agua en promocion','2026-10-23','2026-10-31'),
('PRM-003','Carnes de la semana','Carne molida y pechuga con descuento','2026-10-20','2026-10-30'),
('PRM-004','Mes de la despensa','Arroz y aceite a precio promocional','2026-10-15','2026-11-15'),
('PRM-005','Pan caliente de noviembre','Pan tajado en promocion (aun no inicia)','2026-11-01','2026-11-07');

INSERT INTO producto_promocion (id_promocion, id_producto, precio_promocional) VALUES
(1,2,1200),(1,7,3400),(2,5,5200),(2,6,1700),(3,3,10900),(3,4,8700),(4,9,4300),(4,10,11500),(5,1,5800);

INSERT INTO miembro (documento, nombre, telefono, fecha_afiliacion, autoriza_mensajes, estado) VALUES
('1012345678','Laura Valentina Ruiz','3101234567','2026-08-05',TRUE,'activo'),
('1023456789','Pedro Antonio Salcedo','3112345678','2026-08-12',TRUE,'activo'),
('52345678','Gloria Esperanza Mora','3123456789','2026-09-01',TRUE,'activo'),
('80123456','Hector Fabio Ortiz','3134567890','2026-09-15',TRUE,'activo'),
('1098765432','Yesica Paola Torres','3145678901','2026-09-20',FALSE,'activo'),
('79456123','Ramiro Alberto Diaz','3156789012','2026-07-30',TRUE,'inactivo');

INSERT INTO mensaje_promocion (id_promocion, id_miembro, fecha_hora_envio) VALUES
(1,1,'2026-10-01 08:00'),(1,2,'2026-10-01 08:00'),(1,3,'2026-10-01 08:00'),
(2,1,'2026-10-23 08:30'),(2,2,'2026-10-23 08:30'),(3,1,'2026-10-20 08:15'),(3,4,'2026-10-20 08:15');

-- Ventas: se insertan con total 0, luego sus líneas (el trigger descuenta el
-- inventario) y por último el total se calcula como suma de subtotales (RN-13).
INSERT INTO venta (fecha_hora, id_empleado) VALUES
('2026-10-18 10:05',1),('2026-10-18 15:30',2),('2026-10-19 09:15',1),('2026-10-19 11:40',1),
('2026-10-20 08:30',2),('2026-10-20 17:05',1),('2026-10-21 10:10',2),('2026-10-22 12:20',1),
('2026-10-22 18:45',2),('2026-10-23 09:00',1);

INSERT INTO detalle_venta (id_venta, id_producto, cantidad, precio_unitario) VALUES
(1,9,2,4800),(1,7,1,3800),(2,4,1,9500),(2,6,1,2000),(3,1,2,6500),(3,5,1,6000),
(4,3,1.5,12000),(4,9,2,4800),(5,2,4,1500),(5,6,2,2000),(6,4,2.5,9500),(6,8,1,11000),
(7,7,3,3800),(7,1,1,6500),(8,5,2,6000),(8,2,6,1500),(9,3,1,12000),(9,7,2,3800),
(10,6,3,2000),(10,8,0.5,11000);

UPDATE venta v SET total = (SELECT SUM(d.subtotal) FROM detalle_venta d WHERE d.id_venta = v.id_venta);

INSERT INTO pago (id_venta, metodo, monto, valor_recibido, cambio, tipo_tarjeta, numero_aprobacion, referencia_bre_b) VALUES
(1,'efectivo',13400,15000,1600,NULL,NULL,NULL),
(2,'tarjeta',11500,NULL,NULL,'credito','AP-884102',NULL),
(3,'efectivo',19000,20000,1000,NULL,NULL,NULL),
(4,'tarjeta',27600,NULL,NULL,'credito','AP-884213',NULL),
(5,'efectivo',10000,10000,0,NULL,NULL,NULL),
(6,'transferencia_bre_b',34750,NULL,NULL,NULL,NULL,'BREB-20261020-0001'),
(7,'efectivo',17900,20000,2100,NULL,NULL,NULL),
(8,'tarjeta',21000,NULL,NULL,'debito','AP-884977',NULL),
(10,'transferencia_bre_b',11500,NULL,NULL,NULL,NULL,'BREB-20261023-0001');

-- Anulación de la venta 9 (RF-14): el trigger reintegra el inventario
UPDATE venta SET estado='anulada', motivo_anulacion='Error al registrar los productos de la venta',
       fecha_hora_anulacion='2026-10-22 18:52', id_empleado_anulacion=1
 WHERE id_venta = 9;

INSERT INTO cierre_diario (fecha, total_vendido, efectivo_esperado, efectivo_contado, id_empleado) VALUES
('2026-10-18',24900,13400,13400,1),('2026-10-19',46600,19000,19000,1),
('2026-10-20',44750,10000,9500,2),('2026-10-21',17900,17900,17900,2),('2026-10-22',21000,0,0,1);
