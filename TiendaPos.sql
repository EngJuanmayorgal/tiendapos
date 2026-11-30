--
-- PostgreSQL database dump
--

\restrict i0o2Q2NHeQbRYoc4WdWPJTzF3dvQIJIujxrTaLCmRD614jl3HhgYPq2cfeYWJAY

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-11-29 23:06:46

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 248 (class 1255 OID 25200)
-- Name: fn_detalle_venta_descuenta(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_detalle_venta_descuenta() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


ALTER FUNCTION public.fn_detalle_venta_descuenta() OWNER TO postgres;

--
-- TOC entry 247 (class 1255 OID 25198)
-- Name: fn_entrada_suma_stock(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_entrada_suma_stock() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE producto SET cantidad_disponible = cantidad_disponible + NEW.cantidad
     WHERE id_producto = NEW.id_producto;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_entrada_suma_stock() OWNER TO postgres;

--
-- TOC entry 250 (class 1255 OID 25204)
-- Name: fn_pago_monto_total(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_pago_monto_total() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE v_total NUMERIC(12,2);
BEGIN
    SELECT total INTO v_total FROM venta WHERE id_venta = NEW.id_venta;
    IF NEW.monto <> v_total THEN
        RAISE EXCEPTION 'El monto del pago (%) debe ser igual al total de la venta (%)', NEW.monto, v_total;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_pago_monto_total() OWNER TO postgres;

--
-- TOC entry 246 (class 1255 OID 25196)
-- Name: fn_validar_mensaje(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_validar_mensaje() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM miembro
                    WHERE id_miembro = NEW.id_miembro
                      AND estado = 'activo' AND autoriza_mensajes) THEN
        RAISE EXCEPTION 'RN-24: el miembro % no esta activo o no autorizo recibir mensajes',
            NEW.id_miembro;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_validar_mensaje() OWNER TO postgres;

--
-- TOC entry 245 (class 1255 OID 25194)
-- Name: fn_validar_producto_promocion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_validar_producto_promocion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
        RAISE EXCEPTION 'RN-27: el producto % ya esta en otra promocion con vigencia superpuesta',
            NEW.id_producto;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_validar_producto_promocion() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 25202)
-- Name: fn_venta_anulacion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_venta_anulacion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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


ALTER FUNCTION public.fn_venta_anulacion() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 228 (class 1259 OID 24996)
-- Name: cambio_precio; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cambio_precio (
    id_cambio integer NOT NULL,
    id_producto integer NOT NULL,
    id_empleado integer NOT NULL,
    precio_anterior numeric(10,2) NOT NULL,
    precio_nuevo numeric(10,2) NOT NULL,
    fecha_hora timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_cambio_distintos CHECK ((precio_anterior <> precio_nuevo)),
    CONSTRAINT chk_cambio_precios_positivos CHECK (((precio_anterior > (0)::numeric) AND (precio_nuevo > (0)::numeric)))
);


ALTER TABLE public.cambio_precio OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 24995)
-- Name: cambio_precio_id_cambio_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cambio_precio_id_cambio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cambio_precio_id_cambio_seq OWNER TO postgres;

--
-- TOC entry 5219 (class 0 OID 0)
-- Dependencies: 227
-- Name: cambio_precio_id_cambio_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cambio_precio_id_cambio_seq OWNED BY public.cambio_precio.id_cambio;


--
-- TOC entry 220 (class 1259 OID 24919)
-- Name: categoria; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categoria (
    id_categoria integer NOT NULL,
    nombre character varying(60) NOT NULL,
    descripcion character varying(200)
);


ALTER TABLE public.categoria OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 24918)
-- Name: categoria_id_categoria_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.categoria_id_categoria_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.categoria_id_categoria_seq OWNER TO postgres;

--
-- TOC entry 5220 (class 0 OID 0)
-- Dependencies: 219
-- Name: categoria_id_categoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.categoria_id_categoria_seq OWNED BY public.categoria.id_categoria;


--
-- TOC entry 241 (class 1259 OID 25169)
-- Name: cierre_diario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cierre_diario (
    id_cierre integer NOT NULL,
    fecha date NOT NULL,
    total_vendido numeric(12,2) NOT NULL,
    efectivo_esperado numeric(12,2) NOT NULL,
    efectivo_contado numeric(12,2) NOT NULL,
    diferencia numeric(12,2) GENERATED ALWAYS AS ((efectivo_contado - efectivo_esperado)) STORED,
    id_empleado integer NOT NULL,
    CONSTRAINT chk_cierre_valores CHECK (((total_vendido >= (0)::numeric) AND (efectivo_esperado >= (0)::numeric) AND (efectivo_contado >= (0)::numeric)))
);


ALTER TABLE public.cierre_diario OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 25168)
-- Name: cierre_diario_id_cierre_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cierre_diario_id_cierre_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cierre_diario_id_cierre_seq OWNER TO postgres;

--
-- TOC entry 5221 (class 0 OID 0)
-- Dependencies: 240
-- Name: cierre_diario_id_cierre_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cierre_diario_id_cierre_seq OWNED BY public.cierre_diario.id_cierre;


--
-- TOC entry 237 (class 1259 OID 25121)
-- Name: detalle_venta; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.detalle_venta (
    id_venta integer NOT NULL,
    id_producto integer NOT NULL,
    cantidad numeric(10,3) NOT NULL,
    precio_unitario numeric(10,2) NOT NULL,
    subtotal numeric(12,2) GENERATED ALWAYS AS ((cantidad * precio_unitario)) STORED,
    CONSTRAINT chk_detalle_cantidad CHECK ((cantidad > (0)::numeric)),
    CONSTRAINT chk_detalle_precio CHECK ((precio_unitario > (0)::numeric))
);


ALTER TABLE public.detalle_venta OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 24930)
-- Name: empleado; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.empleado (
    id_empleado integer NOT NULL,
    usuario character varying(30) NOT NULL,
    nombre character varying(100) NOT NULL,
    contrasena_hash character varying(100) NOT NULL
);


ALTER TABLE public.empleado OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24929)
-- Name: empleado_id_empleado_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.empleado_id_empleado_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.empleado_id_empleado_seq OWNER TO postgres;

--
-- TOC entry 5222 (class 0 OID 0)
-- Dependencies: 221
-- Name: empleado_id_empleado_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.empleado_id_empleado_seq OWNED BY public.empleado.id_empleado;


--
-- TOC entry 226 (class 1259 OID 24972)
-- Name: entrada_mercancia; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.entrada_mercancia (
    id_entrada integer NOT NULL,
    id_producto integer NOT NULL,
    id_empleado integer NOT NULL,
    cantidad numeric(10,3) NOT NULL,
    fecha_hora timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_entrada_cantidad CHECK ((cantidad > (0)::numeric))
);


ALTER TABLE public.entrada_mercancia OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24971)
-- Name: entrada_mercancia_id_entrada_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.entrada_mercancia_id_entrada_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.entrada_mercancia_id_entrada_seq OWNER TO postgres;

--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 225
-- Name: entrada_mercancia_id_entrada_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.entrada_mercancia_id_entrada_seq OWNED BY public.entrada_mercancia.id_entrada;


--
-- TOC entry 234 (class 1259 OID 25074)
-- Name: mensaje_promocion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mensaje_promocion (
    id_promocion integer NOT NULL,
    id_miembro integer NOT NULL,
    fecha_hora_envio timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.mensaje_promocion OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 25056)
-- Name: miembro; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.miembro (
    id_miembro integer NOT NULL,
    documento character varying(20) NOT NULL,
    nombre character varying(100) NOT NULL,
    telefono character varying(20) NOT NULL,
    fecha_afiliacion date DEFAULT CURRENT_DATE NOT NULL,
    autoriza_mensajes boolean NOT NULL,
    estado character varying(10) DEFAULT 'activo'::character varying NOT NULL,
    CONSTRAINT chk_miembro_estado CHECK (((estado)::text = ANY ((ARRAY['activo'::character varying, 'inactivo'::character varying])::text[])))
);


ALTER TABLE public.miembro OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 25055)
-- Name: miembro_id_miembro_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.miembro_id_miembro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.miembro_id_miembro_seq OWNER TO postgres;

--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 232
-- Name: miembro_id_miembro_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.miembro_id_miembro_seq OWNED BY public.miembro.id_miembro;


--
-- TOC entry 239 (class 1259 OID 25144)
-- Name: pago; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pago (
    id_pago integer NOT NULL,
    id_venta integer NOT NULL,
    metodo character varying(20) NOT NULL,
    monto numeric(12,2) NOT NULL,
    valor_recibido numeric(12,2),
    cambio numeric(12,2),
    tipo_tarjeta character varying(10),
    numero_aprobacion character varying(20),
    referencia_bre_b character varying(30),
    CONSTRAINT chk_pago_bre_b CHECK ((((metodo)::text <> 'transferencia_bre_b'::text) OR (referencia_bre_b IS NOT NULL))),
    CONSTRAINT chk_pago_efectivo CHECK ((((metodo)::text <> 'efectivo'::text) OR ((valor_recibido IS NOT NULL) AND (valor_recibido >= monto) AND (cambio = (valor_recibido - monto))))),
    CONSTRAINT chk_pago_metodo CHECK (((metodo)::text = ANY ((ARRAY['efectivo'::character varying, 'tarjeta'::character varying, 'transferencia_bre_b'::character varying])::text[]))),
    CONSTRAINT chk_pago_monto CHECK ((monto > (0)::numeric)),
    CONSTRAINT chk_pago_tarjeta CHECK ((((metodo)::text <> 'tarjeta'::text) OR (((tipo_tarjeta)::text = ANY ((ARRAY['debito'::character varying, 'credito'::character varying])::text[])) AND (numero_aprobacion IS NOT NULL))))
);


ALTER TABLE public.pago OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 25143)
-- Name: pago_id_pago_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pago_id_pago_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pago_id_pago_seq OWNER TO postgres;

--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 238
-- Name: pago_id_pago_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pago_id_pago_seq OWNED BY public.pago.id_pago;


--
-- TOC entry 224 (class 1259 OID 24943)
-- Name: producto; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.producto (
    id_producto integer NOT NULL,
    codigo character varying(20) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    id_categoria integer NOT NULL,
    unidad_medida character varying(10) NOT NULL,
    precio_venta numeric(10,2) NOT NULL,
    cantidad_disponible numeric(10,3) NOT NULL,
    stock_minimo numeric(10,3) NOT NULL,
    estado character varying(10) DEFAULT 'activo'::character varying NOT NULL,
    CONSTRAINT chk_producto_cantidad_no_neg CHECK ((cantidad_disponible >= (0)::numeric)),
    CONSTRAINT chk_producto_estado CHECK (((estado)::text = ANY ((ARRAY['activo'::character varying, 'inactivo'::character varying])::text[]))),
    CONSTRAINT chk_producto_precio_positivo CHECK ((precio_venta > (0)::numeric)),
    CONSTRAINT chk_producto_stock_no_neg CHECK ((stock_minimo >= (0)::numeric)),
    CONSTRAINT chk_producto_unidad CHECK (((unidad_medida)::text = ANY ((ARRAY['unidad'::character varying, 'libra'::character varying, 'kilogramo'::character varying, 'litro'::character varying])::text[])))
);


ALTER TABLE public.producto OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 24942)
-- Name: producto_id_producto_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.producto_id_producto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.producto_id_producto_seq OWNER TO postgres;

--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 223
-- Name: producto_id_producto_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.producto_id_producto_seq OWNED BY public.producto.id_producto;


--
-- TOC entry 231 (class 1259 OID 25036)
-- Name: producto_promocion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.producto_promocion (
    id_promocion integer NOT NULL,
    id_producto integer NOT NULL,
    precio_promocional numeric(10,2) NOT NULL,
    CONSTRAINT chk_pp_precio_positivo CHECK ((precio_promocional > (0)::numeric))
);


ALTER TABLE public.producto_promocion OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 25022)
-- Name: promocion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promocion (
    id_promocion integer NOT NULL,
    codigo character varying(20) NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(250),
    fecha_inicio date NOT NULL,
    fecha_fin date NOT NULL,
    CONSTRAINT chk_promocion_fechas CHECK ((fecha_fin >= fecha_inicio))
);


ALTER TABLE public.promocion OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 25021)
-- Name: promocion_id_promocion_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.promocion_id_promocion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.promocion_id_promocion_seq OWNER TO postgres;

--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 229
-- Name: promocion_id_promocion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.promocion_id_promocion_seq OWNED BY public.promocion.id_promocion;


--
-- TOC entry 236 (class 1259 OID 25094)
-- Name: venta; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.venta (
    id_venta integer NOT NULL,
    fecha_hora timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    total numeric(12,2) DEFAULT 0 NOT NULL,
    estado character varying(10) DEFAULT 'completada'::character varying NOT NULL,
    motivo_anulacion character varying(200),
    fecha_hora_anulacion timestamp without time zone,
    id_empleado integer NOT NULL,
    id_empleado_anulacion integer,
    CONSTRAINT chk_venta_anulacion CHECK (((((estado)::text = 'completada'::text) AND (motivo_anulacion IS NULL) AND (fecha_hora_anulacion IS NULL) AND (id_empleado_anulacion IS NULL)) OR (((estado)::text = 'anulada'::text) AND (motivo_anulacion IS NOT NULL) AND (fecha_hora_anulacion IS NOT NULL) AND (id_empleado_anulacion IS NOT NULL)))),
    CONSTRAINT chk_venta_estado CHECK (((estado)::text = ANY ((ARRAY['completada'::character varying, 'anulada'::character varying])::text[]))),
    CONSTRAINT chk_venta_total CHECK ((total >= (0)::numeric))
);


ALTER TABLE public.venta OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 25093)
-- Name: venta_id_venta_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.venta_id_venta_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.venta_id_venta_seq OWNER TO postgres;

--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 235
-- Name: venta_id_venta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.venta_id_venta_seq OWNED BY public.venta.id_venta;


--
-- TOC entry 242 (class 1259 OID 25232)
-- Name: vw_productos_inventario; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_productos_inventario AS
 SELECT p.id_producto,
    p.codigo,
    p.nombre AS producto,
    c.nombre AS categoria,
    p.unidad_medida,
    p.precio_venta,
    p.cantidad_disponible,
    p.stock_minimo,
        CASE
            WHEN (p.cantidad_disponible <= p.stock_minimo) THEN 'STOCK_BAJO'::text
            ELSE 'NORMAL'::text
        END AS alerta_stock,
    p.estado
   FROM (public.producto p
     JOIN public.categoria c ON ((c.id_categoria = p.id_categoria)));


ALTER VIEW public.vw_productos_inventario OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 25240)
-- Name: vw_ranking_productos_vendidos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_ranking_productos_vendidos AS
 SELECT p.id_producto,
    p.codigo,
    p.nombre AS producto,
    c.nombre AS categoria,
    COALESCE(sum(dv.cantidad), (0)::numeric) AS unidades_vendidas,
    COALESCE(sum(dv.subtotal), (0)::numeric) AS ingreso_generado
   FROM ((public.producto p
     JOIN public.categoria c ON ((c.id_categoria = p.id_categoria)))
     LEFT JOIN public.detalle_venta dv ON ((dv.id_producto = p.id_producto)))
  GROUP BY p.id_producto, p.codigo, p.nombre, c.nombre;


ALTER VIEW public.vw_ranking_productos_vendidos OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 25245)
-- Name: vw_resumen_ventas; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vw_resumen_ventas AS
 SELECT v.id_venta,
    v.fecha_hora,
    v.estado,
    e.nombre AS empleado,
    count(dv.id_producto) AS items_distintos,
    COALESCE(sum(dv.cantidad), (0)::numeric) AS unidades_totales,
    v.total,
    v.motivo_anulacion
   FROM ((public.venta v
     JOIN public.empleado e ON ((e.id_empleado = v.id_empleado)))
     LEFT JOIN public.detalle_venta dv ON ((dv.id_venta = v.id_venta)))
  GROUP BY v.id_venta, v.fecha_hora, v.estado, e.nombre, v.total, v.motivo_anulacion;


ALTER VIEW public.vw_resumen_ventas OWNER TO postgres;

--
-- TOC entry 4937 (class 2604 OID 24999)
-- Name: cambio_precio id_cambio; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambio_precio ALTER COLUMN id_cambio SET DEFAULT nextval('public.cambio_precio_id_cambio_seq'::regclass);


--
-- TOC entry 4931 (class 2604 OID 24922)
-- Name: categoria id_categoria; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria ALTER COLUMN id_categoria SET DEFAULT nextval('public.categoria_id_categoria_seq'::regclass);


--
-- TOC entry 4950 (class 2604 OID 25172)
-- Name: cierre_diario id_cierre; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierre_diario ALTER COLUMN id_cierre SET DEFAULT nextval('public.cierre_diario_id_cierre_seq'::regclass);


--
-- TOC entry 4932 (class 2604 OID 24933)
-- Name: empleado id_empleado; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empleado ALTER COLUMN id_empleado SET DEFAULT nextval('public.empleado_id_empleado_seq'::regclass);


--
-- TOC entry 4935 (class 2604 OID 24975)
-- Name: entrada_mercancia id_entrada; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.entrada_mercancia ALTER COLUMN id_entrada SET DEFAULT nextval('public.entrada_mercancia_id_entrada_seq'::regclass);


--
-- TOC entry 4940 (class 2604 OID 25059)
-- Name: miembro id_miembro; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.miembro ALTER COLUMN id_miembro SET DEFAULT nextval('public.miembro_id_miembro_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 25147)
-- Name: pago id_pago; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pago ALTER COLUMN id_pago SET DEFAULT nextval('public.pago_id_pago_seq'::regclass);


--
-- TOC entry 4933 (class 2604 OID 24946)
-- Name: producto id_producto; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto ALTER COLUMN id_producto SET DEFAULT nextval('public.producto_id_producto_seq'::regclass);


--
-- TOC entry 4939 (class 2604 OID 25025)
-- Name: promocion id_promocion; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promocion ALTER COLUMN id_promocion SET DEFAULT nextval('public.promocion_id_promocion_seq'::regclass);


--
-- TOC entry 4944 (class 2604 OID 25097)
-- Name: venta id_venta; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta ALTER COLUMN id_venta SET DEFAULT nextval('public.venta_id_venta_seq'::regclass);


--
-- TOC entry 5200 (class 0 OID 24996)
-- Dependencies: 228
-- Data for Name: cambio_precio; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cambio_precio (id_cambio, id_producto, id_empleado, precio_anterior, precio_nuevo, fecha_hora) FROM stdin;
1	1	1	6200.00	6500.00	2026-10-10 08:00:00
2	5	1	5800.00	6000.00	2026-10-12 08:05:00
3	3	2	11500.00	12000.00	2026-10-14 07:50:00
4	7	2	3600.00	3800.00	2026-10-15 08:20:00
5	10	1	12500.00	12900.00	2026-10-16 08:15:00
\.


--
-- TOC entry 5192 (class 0 OID 24919)
-- Dependencies: 220
-- Data for Name: categoria; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categoria (id_categoria, nombre, descripcion) FROM stdin;
1	Panes	Pan tajado, pan de bono y productos de panaderia
2	Carnes	Carnes de res, pollo y cerdo que se venden por peso
3	Bebidas	Gaseosas, aguas y jugos
4	Lacteos	Leche, quesos y derivados
5	Despensa	Granos, aceites y productos de cocina
6	Aseo	Productos de aseo del hogar (aun sin productos registrados)
\.


--
-- TOC entry 5213 (class 0 OID 25169)
-- Dependencies: 241
-- Data for Name: cierre_diario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cierre_diario (id_cierre, fecha, total_vendido, efectivo_esperado, efectivo_contado, id_empleado) FROM stdin;
1	2026-10-18	24900.00	13400.00	13400.00	1
2	2026-10-19	46600.00	19000.00	19000.00	1
3	2026-10-20	44750.00	10000.00	9500.00	2
4	2026-10-21	17900.00	17900.00	17900.00	2
5	2026-10-22	21000.00	0.00	0.00	1
\.


--
-- TOC entry 5209 (class 0 OID 25121)
-- Dependencies: 237
-- Data for Name: detalle_venta; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.detalle_venta (id_venta, id_producto, cantidad, precio_unitario) FROM stdin;
1	9	2.000	4800.00
1	7	1.000	3800.00
2	4	1.000	9500.00
2	6	1.000	2000.00
3	1	2.000	6500.00
3	5	1.000	6000.00
4	3	1.500	12000.00
4	9	2.000	4800.00
5	2	4.000	1500.00
5	6	2.000	2000.00
6	4	2.500	9500.00
6	8	1.000	11000.00
7	7	3.000	3800.00
7	1	1.000	6500.00
8	5	2.000	6000.00
8	2	6.000	1500.00
9	3	1.000	12000.00
9	7	2.000	3800.00
10	6	3.000	2000.00
10	8	0.500	11000.00
15	1	1.000	6500.00
16	2	3.001	1500.00
17	1	1.000	6500.00
17	4	1.000	9500.00
17	5	1.000	6000.00
17	8	1.000	11000.00
18	7	2.000	3800.00
18	8	1.000	11000.00
\.


--
-- TOC entry 5194 (class 0 OID 24930)
-- Dependencies: 222
-- Data for Name: empleado; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.empleado (id_empleado, usuario, nombre, contrasena_hash) FROM stdin;
1	cajero1	Marta Lucia Rodriguez	1
2	cajero2	Carlos Andres Pineda	2
3	cajero3	Diana Patricia Gomez	3
4	relevo1	Jorge Eliecer Beltran	4
5	relevo2	Sandra Milena Castro	5
\.


--
-- TOC entry 5198 (class 0 OID 24972)
-- Dependencies: 226
-- Data for Name: entrada_mercancia; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.entrada_mercancia (id_entrada, id_producto, id_empleado, cantidad, fecha_hora) FROM stdin;
1	1	1	24.000	2026-10-17 07:30:00
2	2	2	48.000	2026-10-17 07:40:00
3	3	1	15.000	2026-10-19 07:45:00
4	5	3	24.000	2026-10-20 14:00:00
5	6	2	48.000	2026-10-21 08:00:00
6	10	1	12.000	2026-10-22 08:10:00
\.


--
-- TOC entry 5206 (class 0 OID 25074)
-- Dependencies: 234
-- Data for Name: mensaje_promocion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mensaje_promocion (id_promocion, id_miembro, fecha_hora_envio) FROM stdin;
1	1	2026-10-01 08:00:00
1	2	2026-10-01 08:00:00
1	3	2026-10-01 08:00:00
2	1	2026-10-23 08:30:00
2	2	2026-10-23 08:30:00
3	1	2026-10-20 08:15:00
3	4	2026-10-20 08:15:00
\.


--
-- TOC entry 5205 (class 0 OID 25056)
-- Dependencies: 233
-- Data for Name: miembro; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.miembro (id_miembro, documento, nombre, telefono, fecha_afiliacion, autoriza_mensajes, estado) FROM stdin;
1	1012345678	Laura Valentina Ruiz	3101234567	2026-08-05	t	activo
2	1023456789	Pedro Antonio Salcedo	3112345678	2026-08-12	t	activo
3	52345678	Gloria Esperanza Mora	3123456789	2026-09-01	t	activo
4	80123456	Hector Fabio Ortiz	3134567890	2026-09-15	t	activo
5	1098765432	Yesica Paola Torres	3145678901	2026-09-20	f	activo
6	79456123	Ramiro Alberto Diaz	3156789012	2026-07-30	t	inactivo
\.


--
-- TOC entry 5211 (class 0 OID 25144)
-- Dependencies: 239
-- Data for Name: pago; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pago (id_pago, id_venta, metodo, monto, valor_recibido, cambio, tipo_tarjeta, numero_aprobacion, referencia_bre_b) FROM stdin;
1	1	efectivo	13400.00	15000.00	1600.00	\N	\N	\N
2	2	tarjeta	11500.00	\N	\N	credito	AP-884102	\N
3	3	efectivo	19000.00	20000.00	1000.00	\N	\N	\N
4	4	tarjeta	27600.00	\N	\N	credito	AP-884213	\N
5	5	efectivo	10000.00	10000.00	0.00	\N	\N	\N
6	6	transferencia_bre_b	34750.00	\N	\N	\N	\N	BREB-20261020-0001
7	7	efectivo	17900.00	20000.00	2100.00	\N	\N	\N
8	8	tarjeta	21000.00	\N	\N	debito	AP-884977	\N
9	10	transferencia_bre_b	11500.00	\N	\N	\N	\N	BREB-20261023-0001
\.


--
-- TOC entry 5196 (class 0 OID 24943)
-- Dependencies: 224
-- Data for Name: producto; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.producto (id_producto, codigo, nombre, descripcion, id_categoria, unidad_medida, precio_venta, cantidad_disponible, stock_minimo, estado) FROM stdin;
11	P-011	Jugo de frutas 1 L	Jugo de frutas (producto descontinuado)	3	litro	5200.00	0.000	5.000	inactivo
10	P-010	Aceite de girasol 1 L	Aceite vegetal de girasol botella de 1 L	5	litro	12900.00	18.000	6.000	activo
9	P-009	Arroz 1 kg	Arroz blanco de 1 kilogramo	5	kilogramo	4800.00	36.000	10.000	activo
6	P-006	Agua 600 ml	Agua sin gas botella de 600 ml	3	unidad	2000.00	90.000	12.000	activo
3	P-003	Carne molida de res	Carne molida de res, se vende por libra	2	libra	12000.00	22.500	8.000	activo
2	P-002	Pan de bono	Pan de bono horneado del dia	1	unidad	1500.00	94.999	20.000	activo
1	P-001	Pan tajado 500 g	Pan tajado blanco bolsa de 500 g	1	unidad	6500.00	51.000	10.000	activo
4	P-004	Pechuga de pollo	Pechuga de pollo sin hueso, por libra	2	libra	9500.00	15.500	8.000	activo
5	P-005	Gaseosa 1.5 L	Gaseosa cola botella de 1.5 litros	3	unidad	6000.00	44.000	10.000	activo
7	P-007	Leche entera 1 L	Leche entera larga vida bolsa de 1 litro	4	litro	3800.00	28.000	10.000	activo
8	P-008	Queso campesino	Queso campesino fresco, por libra	4	libra	11000.00	3.500	4.000	activo
\.


--
-- TOC entry 5203 (class 0 OID 25036)
-- Dependencies: 231
-- Data for Name: producto_promocion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.producto_promocion (id_promocion, id_producto, precio_promocional) FROM stdin;
1	2	1200.00
1	7	3400.00
2	5	5200.00
2	6	1700.00
3	3	10900.00
3	4	8700.00
4	9	4300.00
4	10	11500.00
5	1	5800.00
\.


--
-- TOC entry 5202 (class 0 OID 25022)
-- Dependencies: 230
-- Data for Name: promocion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promocion (id_promocion, codigo, nombre, descripcion, fecha_inicio, fecha_fin) FROM stdin;
1	PRM-001	Desayuno campesino	Pan de bono y leche a precio especial	2026-10-01	2026-10-10
2	PRM-002	Fin de mes con gaseosa	Gaseosa y agua en promocion	2026-10-23	2026-10-31
3	PRM-003	Carnes de la semana	Carne molida y pechuga con descuento	2026-10-20	2026-10-30
4	PRM-004	Mes de la despensa	Arroz y aceite a precio promocional	2026-10-15	2026-11-15
5	PRM-005	Pan caliente de noviembre	Pan tajado en promocion (aun no inicia)	2026-11-01	2026-11-07
\.


--
-- TOC entry 5208 (class 0 OID 25094)
-- Dependencies: 236
-- Data for Name: venta; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.venta (id_venta, fecha_hora, total, estado, motivo_anulacion, fecha_hora_anulacion, id_empleado, id_empleado_anulacion) FROM stdin;
1	2026-10-18 10:05:00	13400.00	completada	\N	\N	1	\N
2	2026-10-18 15:30:00	11500.00	completada	\N	\N	2	\N
3	2026-10-19 09:15:00	19000.00	completada	\N	\N	1	\N
4	2026-10-19 11:40:00	27600.00	completada	\N	\N	1	\N
5	2026-10-20 08:30:00	10000.00	completada	\N	\N	2	\N
6	2026-10-20 17:05:00	34750.00	completada	\N	\N	1	\N
7	2026-10-21 10:10:00	17900.00	completada	\N	\N	2	\N
8	2026-10-22 12:20:00	21000.00	completada	\N	\N	1	\N
10	2026-10-23 09:00:00	11500.00	completada	\N	\N	1	\N
9	2026-10-22 18:45:00	19600.00	anulada	Error al registrar los productos de la venta	2026-10-22 18:52:00	2	1
15	2026-11-29 20:54:21.650479	6500.00	anulada	Prueba	2026-11-29 20:58:52.853187	1	1
16	2026-11-29 21:37:16.543447	4501.50	completada	\N	\N	1	\N
17	2026-11-29 22:14:03.20682	33000.00	completada	\N	\N	1	\N
18	2026-11-29 22:14:19.362925	18600.00	anulada	producto defectuoso	2026-11-29 22:22:08.853917	1	1
\.


--
-- TOC entry 5229 (class 0 OID 0)
-- Dependencies: 227
-- Name: cambio_precio_id_cambio_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cambio_precio_id_cambio_seq', 5, true);


--
-- TOC entry 5230 (class 0 OID 0)
-- Dependencies: 219
-- Name: categoria_id_categoria_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.categoria_id_categoria_seq', 7, true);


--
-- TOC entry 5231 (class 0 OID 0)
-- Dependencies: 240
-- Name: cierre_diario_id_cierre_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cierre_diario_id_cierre_seq', 5, true);


--
-- TOC entry 5232 (class 0 OID 0)
-- Dependencies: 221
-- Name: empleado_id_empleado_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.empleado_id_empleado_seq', 5, true);


--
-- TOC entry 5233 (class 0 OID 0)
-- Dependencies: 225
-- Name: entrada_mercancia_id_entrada_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.entrada_mercancia_id_entrada_seq', 6, true);


--
-- TOC entry 5234 (class 0 OID 0)
-- Dependencies: 232
-- Name: miembro_id_miembro_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.miembro_id_miembro_seq', 6, true);


--
-- TOC entry 5235 (class 0 OID 0)
-- Dependencies: 238
-- Name: pago_id_pago_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pago_id_pago_seq', 9, true);


--
-- TOC entry 5236 (class 0 OID 0)
-- Dependencies: 223
-- Name: producto_id_producto_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.producto_id_producto_seq', 13, true);


--
-- TOC entry 5237 (class 0 OID 0)
-- Dependencies: 229
-- Name: promocion_id_promocion_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.promocion_id_promocion_seq', 5, true);


--
-- TOC entry 5238 (class 0 OID 0)
-- Dependencies: 235
-- Name: venta_id_venta_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.venta_id_venta_seq', 18, true);


--
-- TOC entry 4991 (class 2606 OID 25010)
-- Name: cambio_precio cambio_precio_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambio_precio
    ADD CONSTRAINT cambio_precio_pkey PRIMARY KEY (id_cambio);


--
-- TOC entry 4975 (class 2606 OID 24926)
-- Name: categoria categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT categoria_pkey PRIMARY KEY (id_categoria);


--
-- TOC entry 5017 (class 2606 OID 25182)
-- Name: cierre_diario cierre_diario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierre_diario
    ADD CONSTRAINT cierre_diario_pkey PRIMARY KEY (id_cierre);


--
-- TOC entry 4979 (class 2606 OID 24939)
-- Name: empleado empleado_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empleado
    ADD CONSTRAINT empleado_pkey PRIMARY KEY (id_empleado);


--
-- TOC entry 4989 (class 2606 OID 24984)
-- Name: entrada_mercancia entrada_mercancia_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.entrada_mercancia
    ADD CONSTRAINT entrada_mercancia_pkey PRIMARY KEY (id_entrada);


--
-- TOC entry 4999 (class 2606 OID 25071)
-- Name: miembro miembro_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.miembro
    ADD CONSTRAINT miembro_pkey PRIMARY KEY (id_miembro);


--
-- TOC entry 5011 (class 2606 OID 25158)
-- Name: pago pago_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT pago_pkey PRIMARY KEY (id_pago);


--
-- TOC entry 5009 (class 2606 OID 25132)
-- Name: detalle_venta pk_detalle_venta; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta
    ADD CONSTRAINT pk_detalle_venta PRIMARY KEY (id_venta, id_producto);


--
-- TOC entry 5003 (class 2606 OID 25082)
-- Name: mensaje_promocion pk_mensaje_promocion; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_promocion
    ADD CONSTRAINT pk_mensaje_promocion PRIMARY KEY (id_promocion, id_miembro);


--
-- TOC entry 4997 (class 2606 OID 25044)
-- Name: producto_promocion pk_producto_promocion; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_promocion
    ADD CONSTRAINT pk_producto_promocion PRIMARY KEY (id_promocion, id_producto);


--
-- TOC entry 4985 (class 2606 OID 24963)
-- Name: producto producto_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT producto_pkey PRIMARY KEY (id_producto);


--
-- TOC entry 4993 (class 2606 OID 25033)
-- Name: promocion promocion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promocion
    ADD CONSTRAINT promocion_pkey PRIMARY KEY (id_promocion);


--
-- TOC entry 4977 (class 2606 OID 24928)
-- Name: categoria uq_categoria_nombre; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categoria
    ADD CONSTRAINT uq_categoria_nombre UNIQUE (nombre);


--
-- TOC entry 5019 (class 2606 OID 25184)
-- Name: cierre_diario uq_cierre_fecha; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierre_diario
    ADD CONSTRAINT uq_cierre_fecha UNIQUE (fecha);


--
-- TOC entry 4981 (class 2606 OID 24941)
-- Name: empleado uq_empleado_usuario; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empleado
    ADD CONSTRAINT uq_empleado_usuario UNIQUE (usuario);


--
-- TOC entry 5001 (class 2606 OID 25073)
-- Name: miembro uq_miembro_documento; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.miembro
    ADD CONSTRAINT uq_miembro_documento UNIQUE (documento);


--
-- TOC entry 5013 (class 2606 OID 25162)
-- Name: pago uq_pago_referencia_bre_b; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT uq_pago_referencia_bre_b UNIQUE (referencia_bre_b);


--
-- TOC entry 5015 (class 2606 OID 25160)
-- Name: pago uq_pago_venta; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT uq_pago_venta UNIQUE (id_venta);


--
-- TOC entry 4987 (class 2606 OID 24965)
-- Name: producto uq_producto_codigo; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT uq_producto_codigo UNIQUE (codigo);


--
-- TOC entry 4995 (class 2606 OID 25035)
-- Name: promocion uq_promocion_codigo; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promocion
    ADD CONSTRAINT uq_promocion_codigo UNIQUE (codigo);


--
-- TOC entry 5006 (class 2606 OID 25110)
-- Name: venta venta_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta
    ADD CONSTRAINT venta_pkey PRIMARY KEY (id_venta);


--
-- TOC entry 5007 (class 1259 OID 25193)
-- Name: idx_detalle_producto; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_detalle_producto ON public.detalle_venta USING btree (id_producto);


--
-- TOC entry 4982 (class 1259 OID 25191)
-- Name: idx_producto_categoria; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_producto_categoria ON public.producto USING btree (id_categoria);


--
-- TOC entry 4983 (class 1259 OID 25190)
-- Name: idx_producto_nombre; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_producto_nombre ON public.producto USING btree (nombre);


--
-- TOC entry 5004 (class 1259 OID 25192)
-- Name: idx_venta_fecha; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_venta_fecha ON public.venta USING btree (fecha_hora);


--
-- TOC entry 5039 (class 2620 OID 25201)
-- Name: detalle_venta trg_detalle_venta_descuenta; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_detalle_venta_descuenta BEFORE INSERT ON public.detalle_venta FOR EACH ROW EXECUTE FUNCTION public.fn_detalle_venta_descuenta();


--
-- TOC entry 5035 (class 2620 OID 25199)
-- Name: entrada_mercancia trg_entrada_suma_stock; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_entrada_suma_stock AFTER INSERT ON public.entrada_mercancia FOR EACH ROW EXECUTE FUNCTION public.fn_entrada_suma_stock();


--
-- TOC entry 5037 (class 2620 OID 25197)
-- Name: mensaje_promocion trg_mensaje_promocion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_mensaje_promocion BEFORE INSERT ON public.mensaje_promocion FOR EACH ROW EXECUTE FUNCTION public.fn_validar_mensaje();


--
-- TOC entry 5040 (class 2620 OID 25205)
-- Name: pago trg_pago_monto_total; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_pago_monto_total BEFORE INSERT ON public.pago FOR EACH ROW EXECUTE FUNCTION public.fn_pago_monto_total();


--
-- TOC entry 5036 (class 2620 OID 25195)
-- Name: producto_promocion trg_producto_promocion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_producto_promocion BEFORE INSERT OR UPDATE ON public.producto_promocion FOR EACH ROW EXECUTE FUNCTION public.fn_validar_producto_promocion();


--
-- TOC entry 5038 (class 2620 OID 25203)
-- Name: venta trg_venta_anulacion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_venta_anulacion BEFORE UPDATE OF estado ON public.venta FOR EACH ROW EXECUTE FUNCTION public.fn_venta_anulacion();


--
-- TOC entry 5023 (class 2606 OID 25016)
-- Name: cambio_precio fk_cambio_empleado; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambio_precio
    ADD CONSTRAINT fk_cambio_empleado FOREIGN KEY (id_empleado) REFERENCES public.empleado(id_empleado) ON DELETE RESTRICT;


--
-- TOC entry 5024 (class 2606 OID 25011)
-- Name: cambio_precio fk_cambio_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambio_precio
    ADD CONSTRAINT fk_cambio_producto FOREIGN KEY (id_producto) REFERENCES public.producto(id_producto) ON DELETE RESTRICT;


--
-- TOC entry 5034 (class 2606 OID 25185)
-- Name: cierre_diario fk_cierre_empleado; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierre_diario
    ADD CONSTRAINT fk_cierre_empleado FOREIGN KEY (id_empleado) REFERENCES public.empleado(id_empleado) ON DELETE RESTRICT;


--
-- TOC entry 5031 (class 2606 OID 25216)
-- Name: detalle_venta fk_detalle_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta
    ADD CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto) REFERENCES public.producto(id_producto) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5032 (class 2606 OID 25211)
-- Name: detalle_venta fk_detalle_venta; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.detalle_venta
    ADD CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta) REFERENCES public.venta(id_venta) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5021 (class 2606 OID 24990)
-- Name: entrada_mercancia fk_entrada_empleado; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.entrada_mercancia
    ADD CONSTRAINT fk_entrada_empleado FOREIGN KEY (id_empleado) REFERENCES public.empleado(id_empleado) ON DELETE RESTRICT;


--
-- TOC entry 5022 (class 2606 OID 24985)
-- Name: entrada_mercancia fk_entrada_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.entrada_mercancia
    ADD CONSTRAINT fk_entrada_producto FOREIGN KEY (id_producto) REFERENCES public.producto(id_producto) ON DELETE RESTRICT;


--
-- TOC entry 5027 (class 2606 OID 25088)
-- Name: mensaje_promocion fk_mp_miembro; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_promocion
    ADD CONSTRAINT fk_mp_miembro FOREIGN KEY (id_miembro) REFERENCES public.miembro(id_miembro) ON DELETE RESTRICT;


--
-- TOC entry 5028 (class 2606 OID 25083)
-- Name: mensaje_promocion fk_mp_promocion; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensaje_promocion
    ADD CONSTRAINT fk_mp_promocion FOREIGN KEY (id_promocion) REFERENCES public.promocion(id_promocion) ON DELETE RESTRICT;


--
-- TOC entry 5033 (class 2606 OID 25163)
-- Name: pago fk_pago_venta; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pago
    ADD CONSTRAINT fk_pago_venta FOREIGN KEY (id_venta) REFERENCES public.venta(id_venta) ON DELETE RESTRICT;


--
-- TOC entry 5025 (class 2606 OID 25226)
-- Name: producto_promocion fk_pp_producto; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_promocion
    ADD CONSTRAINT fk_pp_producto FOREIGN KEY (id_producto) REFERENCES public.producto(id_producto) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5026 (class 2606 OID 25221)
-- Name: producto_promocion fk_pp_promocion; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto_promocion
    ADD CONSTRAINT fk_pp_promocion FOREIGN KEY (id_promocion) REFERENCES public.promocion(id_promocion) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5020 (class 2606 OID 25206)
-- Name: producto fk_producto_categoria; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.producto
    ADD CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria) REFERENCES public.categoria(id_categoria) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5029 (class 2606 OID 25111)
-- Name: venta fk_venta_empleado; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta
    ADD CONSTRAINT fk_venta_empleado FOREIGN KEY (id_empleado) REFERENCES public.empleado(id_empleado) ON DELETE RESTRICT;


--
-- TOC entry 5030 (class 2606 OID 25116)
-- Name: venta fk_venta_empleado_anula; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.venta
    ADD CONSTRAINT fk_venta_empleado_anula FOREIGN KEY (id_empleado_anulacion) REFERENCES public.empleado(id_empleado) ON DELETE RESTRICT;


-- Completed on 2026-11-29 23:06:46

--
-- PostgreSQL database dump complete
--

\unrestrict i0o2Q2NHeQbRYoc4WdWPJTzF3dvQIJIujxrTaLCmRD614jl3HhgYPq2cfeYWJAY

