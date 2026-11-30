-- =====================================================================
-- TiendaPOS - Proyecto Final Bases de Datos (Grupo 11, UD)
-- Script 01: tablas, restricciones, claves foráneas e índices
-- Motor: PostgreSQL 14+ (probado en 16)
-- Integrantes: Juan David Mayorga Lopez (20232020116)
--              Brayan Felipe Castro Narvaez (20232020147)
-- Ejecutar sobre una base de datos vacía (ej.: "TiendaPos"), en orden:
--   01_tablas.sql -> 02_triggers.sql -> 03_vistas.sql -> 04_datos_prueba.sql
-- =====================================================================

DROP VIEW  IF EXISTS vw_productos_inventario, vw_ranking_productos_vendidos, vw_resumen_ventas;
DROP TABLE IF EXISTS mensaje_promocion, producto_promocion, promocion, miembro,
                     pago, detalle_venta, venta, cierre_diario, cambio_precio,
                     entrada_mercancia, producto, categoria, empleado CASCADE;

-- ---------------------------------------------------------------------
-- Tablas padre (sin dependencias)
-- ---------------------------------------------------------------------
CREATE TABLE categoria (
    id_categoria SERIAL PRIMARY KEY,
    nombre       VARCHAR(60)  NOT NULL,
    descripcion  VARCHAR(200),
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre)                      -- RN-02
);

CREATE TABLE empleado (
    id_empleado     SERIAL PRIMARY KEY,
    usuario         VARCHAR(30)  NOT NULL,
    nombre          VARCHAR(100) NOT NULL,
    contrasena_hash VARCHAR(100) NOT NULL,                              -- RNF-02: nunca texto plano
    CONSTRAINT uq_empleado_usuario UNIQUE (usuario)
);

CREATE TABLE promocion (
    id_promocion SERIAL PRIMARY KEY,
    codigo       VARCHAR(20)  NOT NULL,
    nombre       VARCHAR(100) NOT NULL,
    descripcion  VARCHAR(250),
    fecha_inicio DATE NOT NULL,
    fecha_fin    DATE NOT NULL,
    CONSTRAINT uq_promocion_codigo UNIQUE (codigo),
    CONSTRAINT chk_promocion_fechas CHECK (fecha_fin >= fecha_inicio)   -- RN-25
);

CREATE TABLE miembro (
    id_miembro        SERIAL PRIMARY KEY,
    documento         VARCHAR(20)  NOT NULL,
    nombre            VARCHAR(100) NOT NULL,
    telefono          VARCHAR(20)  NOT NULL,
    fecha_afiliacion  DATE NOT NULL DEFAULT CURRENT_DATE,
    autoriza_mensajes BOOLEAN NOT NULL,                                 -- RNF-09 (Ley 1581 de 2012)
    estado            VARCHAR(10) NOT NULL DEFAULT 'activo',
    CONSTRAINT uq_miembro_documento UNIQUE (documento),                 -- RN-22
    CONSTRAINT chk_miembro_estado CHECK (estado IN ('activo','inactivo'))
);

CREATE TABLE cierre_diario (
    id_cierre         SERIAL PRIMARY KEY,
    fecha             DATE NOT NULL,
    total_vendido     NUMERIC(12,2) NOT NULL,
    efectivo_esperado NUMERIC(12,2) NOT NULL,
    efectivo_contado  NUMERIC(12,2) NOT NULL,
    diferencia        NUMERIC(12,2) GENERATED ALWAYS AS (efectivo_contado - efectivo_esperado) STORED,
    id_empleado       INT NOT NULL,
    CONSTRAINT uq_cierre_fecha UNIQUE (fecha),                          -- RN-30
    CONSTRAINT chk_cierre_valores CHECK
        (total_vendido >= 0 AND efectivo_esperado >= 0 AND efectivo_contado >= 0),
    CONSTRAINT fk_cierre_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT ON UPDATE NO ACTION
);

-- ---------------------------------------------------------------------
-- Inventario
-- ---------------------------------------------------------------------
CREATE TABLE producto (
    id_producto         SERIAL PRIMARY KEY,
    codigo              VARCHAR(20)  NOT NULL,
    nombre              VARCHAR(100) NOT NULL,
    descripcion         VARCHAR(250),
    id_categoria        INT NOT NULL,
    unidad_medida       VARCHAR(10)  NOT NULL,
    precio_venta        NUMERIC(10,2) NOT NULL,
    cantidad_disponible NUMERIC(10,3) NOT NULL,
    stock_minimo        NUMERIC(10,3) NOT NULL,
    estado              VARCHAR(10)  NOT NULL DEFAULT 'activo',
    CONSTRAINT uq_producto_codigo UNIQUE (codigo),                      -- RN-01
    CONSTRAINT fk_producto_categoria FOREIGN KEY (id_categoria)
        REFERENCES categoria(id_categoria) ON DELETE RESTRICT ON UPDATE CASCADE, -- RN-03, RN-04
    CONSTRAINT chk_producto_precio_positivo CHECK (precio_venta > 0),   -- RN-05
    CONSTRAINT chk_producto_cantidad_no_neg CHECK (cantidad_disponible >= 0), -- RN-06, RNF-01
    CONSTRAINT chk_producto_stock_no_neg    CHECK (stock_minimo >= 0),  -- RN-06
    CONSTRAINT chk_producto_unidad CHECK
        (unidad_medida IN ('unidad','libra','kilogramo','litro')),      -- RN-07
    CONSTRAINT chk_producto_estado CHECK (estado IN ('activo','inactivo')) -- RN-08
);

CREATE TABLE entrada_mercancia (
    id_entrada  SERIAL PRIMARY KEY,
    id_producto INT NOT NULL,
    id_empleado INT NOT NULL,
    cantidad    NUMERIC(10,3) NOT NULL,
    fecha_hora  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_entrada_producto FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_entrada_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_entrada_cantidad CHECK (cantidad > 0)
);

CREATE TABLE cambio_precio (                                            -- RNF-06: auditoría de precios
    id_cambio       SERIAL PRIMARY KEY,
    id_producto     INT NOT NULL,
    id_empleado     INT NOT NULL,
    precio_anterior NUMERIC(10,2) NOT NULL,
    precio_nuevo    NUMERIC(10,2) NOT NULL,
    fecha_hora      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cambio_producto FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_cambio_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_cambio_precios_positivos CHECK (precio_anterior > 0 AND precio_nuevo > 0),
    CONSTRAINT chk_cambio_distintos CHECK (precio_anterior <> precio_nuevo)
);

-- ---------------------------------------------------------------------
-- Promociones y membresía
-- ---------------------------------------------------------------------
CREATE TABLE producto_promocion (                                       -- N:M promocion <-> producto
    id_promocion       INT NOT NULL,
    id_producto        INT NOT NULL,
    precio_promocional NUMERIC(10,2) NOT NULL,
    CONSTRAINT pk_producto_promocion PRIMARY KEY (id_promocion, id_producto),
    CONSTRAINT fk_pp_promocion FOREIGN KEY (id_promocion)
        REFERENCES promocion(id_promocion) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pp_producto FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_pp_precio_positivo CHECK (precio_promocional > 0)    -- RN-26 (parte 1)
);

CREATE TABLE mensaje_promocion (                                        -- N:M promocion <-> miembro
    id_promocion     INT NOT NULL,
    id_miembro       INT NOT NULL,
    fecha_hora_envio TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_mensaje_promocion PRIMARY KEY (id_promocion, id_miembro), -- RN-29
    CONSTRAINT fk_mp_promocion FOREIGN KEY (id_promocion)
        REFERENCES promocion(id_promocion) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_mp_miembro FOREIGN KEY (id_miembro)
        REFERENCES miembro(id_miembro) ON DELETE RESTRICT ON UPDATE NO ACTION
);

-- ---------------------------------------------------------------------
-- Ventas
-- ---------------------------------------------------------------------
CREATE TABLE venta (
    id_venta              SERIAL PRIMARY KEY,
    fecha_hora            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total                 NUMERIC(12,2) NOT NULL DEFAULT 0,
    estado                VARCHAR(10) NOT NULL DEFAULT 'completada',
    motivo_anulacion      VARCHAR(200),
    fecha_hora_anulacion  TIMESTAMP,
    id_empleado           INT NOT NULL,
    id_empleado_anulacion INT,
    CONSTRAINT fk_venta_empleado FOREIGN KEY (id_empleado)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT ON UPDATE NO ACTION,        -- RN-21
    CONSTRAINT fk_venta_empleado_anula FOREIGN KEY (id_empleado_anulacion)
        REFERENCES empleado(id_empleado) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_venta_total  CHECK (total >= 0),
    CONSTRAINT chk_venta_estado CHECK (estado IN ('completada','anulada')),         -- RN-19
    CONSTRAINT chk_venta_anulacion CHECK (                                          -- RN-20
        (estado = 'completada' AND motivo_anulacion IS NULL
            AND fecha_hora_anulacion IS NULL AND id_empleado_anulacion IS NULL)
        OR
        (estado = 'anulada' AND motivo_anulacion IS NOT NULL
            AND fecha_hora_anulacion IS NOT NULL AND id_empleado_anulacion IS NOT NULL))
);

CREATE TABLE detalle_venta (                                            -- N:M venta <-> producto
    id_venta        INT NOT NULL,
    id_producto     INT NOT NULL,
    cantidad        NUMERIC(10,3) NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,                             -- RN-14: precio congelado
    subtotal        NUMERIC(12,2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED, -- RN-13
    CONSTRAINT pk_detalle_venta PRIMARY KEY (id_venta, id_producto),    -- RN-12
    CONSTRAINT fk_detalle_venta FOREIGN KEY (id_venta)
        REFERENCES venta(id_venta) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_detalle_producto FOREIGN KEY (id_producto)
        REFERENCES producto(id_producto) ON DELETE RESTRICT ON UPDATE CASCADE,         -- RN-08
    CONSTRAINT chk_detalle_cantidad CHECK (cantidad > 0),               -- RN-10
    CONSTRAINT chk_detalle_precio   CHECK (precio_unitario > 0)
);

CREATE TABLE pago (
    id_pago           SERIAL PRIMARY KEY,
    id_venta          INT NOT NULL,
    metodo            VARCHAR(20) NOT NULL,
    monto             NUMERIC(12,2) NOT NULL,
    valor_recibido    NUMERIC(12,2),
    cambio            NUMERIC(12,2),
    tipo_tarjeta      VARCHAR(10),
    numero_aprobacion VARCHAR(20),
    referencia_bre_b  VARCHAR(30),
    CONSTRAINT uq_pago_venta UNIQUE (id_venta),                         -- RN-15: un pago por venta
    CONSTRAINT uq_pago_referencia_bre_b UNIQUE (referencia_bre_b),      -- RN-18
    CONSTRAINT fk_pago_venta FOREIGN KEY (id_venta)
        REFERENCES venta(id_venta) ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_pago_monto CHECK (monto > 0),
    CONSTRAINT chk_pago_metodo CHECK
        (metodo IN ('efectivo','tarjeta','transferencia_bre_b')),       -- RN-15
    CONSTRAINT chk_pago_efectivo CHECK (metodo <> 'efectivo' OR         -- RN-16
        (valor_recibido IS NOT NULL AND valor_recibido >= monto AND cambio = valor_recibido - monto)),
    CONSTRAINT chk_pago_tarjeta CHECK (metodo <> 'tarjeta' OR           -- RN-17
        (tipo_tarjeta IN ('debito','credito') AND numero_aprobacion IS NOT NULL)),
    CONSTRAINT chk_pago_bre_b CHECK (metodo <> 'transferencia_bre_b' OR -- RN-18
        referencia_bre_b IS NOT NULL)
);

-- ---------------------------------------------------------------------
-- Índices (RNF-03, RNF-04, RNF-08)
-- ---------------------------------------------------------------------
CREATE INDEX idx_producto_nombre    ON producto (nombre);
CREATE INDEX idx_producto_categoria ON producto (id_categoria);
CREATE INDEX idx_venta_fecha        ON venta (fecha_hora);
CREATE INDEX idx_detalle_producto   ON detalle_venta (id_producto);
