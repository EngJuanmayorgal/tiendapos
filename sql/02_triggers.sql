-- =====================================================================
-- TiendaPOS - Script 02: funciones y triggers de reglas de negocio
-- Implementan las reglas que un CHECK no puede expresar.
-- =====================================================================

-- RN-09 / RN-11: al insertar una línea de venta valida que el producto esté
-- activo y que haya existencias, y descuenta del inventario (RF-13).
CREATE OR REPLACE FUNCTION fn_detalle_venta_descuenta() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_estado VARCHAR(10);
    v_disp   NUMERIC(10,3);
BEGIN
    SELECT estado, cantidad_disponible INTO v_estado, v_disp
      FROM producto WHERE id_producto = NEW.id_producto FOR UPDATE;
    IF v_estado <> 'activo' THEN
        RAISE EXCEPTION 'RN-09: el producto % esta desactivado y no puede venderse', NEW.id_producto;
    END IF;
    IF NEW.cantidad > v_disp THEN
        RAISE EXCEPTION 'RN-11: cantidad solicitada (%) mayor a la disponible (%)', NEW.cantidad, v_disp;
    END IF;
    UPDATE producto SET cantidad_disponible = cantidad_disponible - NEW.cantidad
     WHERE id_producto = NEW.id_producto;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_detalle_venta_descuenta BEFORE INSERT ON detalle_venta
    FOR EACH ROW EXECUTE FUNCTION fn_detalle_venta_descuenta();

-- RF-06: cada entrada de mercancía aumenta la cantidad disponible.
CREATE OR REPLACE FUNCTION fn_entrada_suma_stock() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE producto SET cantidad_disponible = cantidad_disponible + NEW.cantidad
     WHERE id_producto = NEW.id_producto;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_entrada_suma_stock AFTER INSERT ON entrada_mercancia
    FOR EACH ROW EXECUTE FUNCTION fn_entrada_suma_stock();

-- RN-20 / RF-14: una venta anulada no puede volver a 'completada'; al pasar de
-- 'completada' a 'anulada' reintegra al inventario las cantidades vendidas.
-- (El reintegro lo hace SOLO este trigger; la API no debe sumar stock por su cuenta.)
CREATE OR REPLACE FUNCTION fn_venta_anulacion() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.estado = 'anulada' AND NEW.estado <> 'anulada' THEN
        RAISE EXCEPTION 'RN-20: una venta anulada no puede volver a completada';
    END IF;
    IF OLD.estado = 'completada' AND NEW.estado = 'anulada' THEN
        UPDATE producto p
           SET cantidad_disponible = p.cantidad_disponible + d.cantidad
          FROM detalle_venta d
         WHERE d.id_venta = NEW.id_venta AND d.id_producto = p.id_producto;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_venta_anulacion BEFORE UPDATE OF estado ON venta
    FOR EACH ROW EXECUTE FUNCTION fn_venta_anulacion();

-- RN-15 / RN-16: el monto del pago debe ser igual al total de la venta.
CREATE OR REPLACE FUNCTION fn_pago_monto_total() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE v_total NUMERIC(12,2);
BEGIN
    SELECT total INTO v_total FROM venta WHERE id_venta = NEW.id_venta;
    IF NEW.monto <> v_total THEN
        RAISE EXCEPTION 'El monto del pago (%) debe ser igual al total de la venta (%)', NEW.monto, v_total;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_pago_monto_total BEFORE INSERT ON pago
    FOR EACH ROW EXECUTE FUNCTION fn_pago_monto_total();

-- RN-24: un miembro solo recibe mensajes si está activo y autorizó (Ley 1581).
CREATE OR REPLACE FUNCTION fn_validar_mensaje() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM miembro
                    WHERE id_miembro = NEW.id_miembro
                      AND estado = 'activo' AND autoriza_mensajes) THEN
        RAISE EXCEPTION 'RN-24: el miembro % no esta activo o no autorizo recibir mensajes', NEW.id_miembro;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_mensaje_promocion BEFORE INSERT ON mensaje_promocion
    FOR EACH ROW EXECUTE FUNCTION fn_validar_mensaje();

-- RN-26 / RN-27: el precio promocional debe ser menor que el precio de venta y
-- un producto no puede estar en dos promociones con vigencias superpuestas.
CREATE OR REPLACE FUNCTION fn_validar_producto_promocion() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_precio NUMERIC(10,2);
    v_ini DATE; v_fin DATE;
BEGIN
    SELECT precio_venta INTO v_precio FROM producto WHERE id_producto = NEW.id_producto;
    IF NEW.precio_promocional >= v_precio THEN
        RAISE EXCEPTION 'RN-26: el precio promocional (%) debe ser menor que el precio de venta (%)',
            NEW.precio_promocional, v_precio;
    END IF;

    SELECT fecha_inicio, fecha_fin INTO v_ini, v_fin
      FROM promocion WHERE id_promocion = NEW.id_promocion;

    IF EXISTS (
        SELECT 1
          FROM producto_promocion pp
          JOIN promocion pr ON pr.id_promocion = pp.id_promocion
         WHERE pp.id_producto = NEW.id_producto
           AND pp.id_promocion <> NEW.id_promocion
           AND pr.fecha_inicio <= v_fin
           AND pr.fecha_fin    >= v_ini
    ) THEN
        RAISE EXCEPTION 'RN-27: el producto % ya esta en otra promocion con vigencia superpuesta', NEW.id_producto;
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_producto_promocion BEFORE INSERT OR UPDATE ON producto_promocion
    FOR EACH ROW EXECUTE FUNCTION fn_validar_producto_promocion();
