-- ============================================================
-- Base de Datos: we'e Cafetería v1.0
-- Motor: SQLite
-- ============================================================

PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

-- ------------------------------------------------------------
-- ACTORES / USUARIOS DEL SISTEMA
-- ------------------------------------------------------------
CREATE TABLE usuarios (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre      TEXT    NOT NULL,
    pin         TEXT    NOT NULL,               -- PIN de 4 dígitos (hasheado)
    rol         TEXT    NOT NULL CHECK(rol IN ('admin', 'cajero')),
    turno       TEXT    CHECK(turno IN ('matutino', 'vespertino', NULL)),
    activo      INTEGER NOT NULL DEFAULT 1,
    creado_en   TEXT    NOT NULL DEFAULT (datetime('now','localtime'))
);

-- ------------------------------------------------------------
-- CATEGORÍAS DE INGRESO (RF-01: Categoría A: Pan / B: Café)
-- RF-02: Escalable para nuevas categorías (RNF-02)
-- ------------------------------------------------------------
CREATE TABLE categorias_socio (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    clave       TEXT    NOT NULL UNIQUE,        -- 'PAN', 'CAFE', 'ARTESANIAS', etc.
    nombre      TEXT    NOT NULL,
    descripcion TEXT,
    activa      INTEGER NOT NULL DEFAULT 1
);

INSERT INTO categorias_socio (clave, nombre) VALUES
    ('PAN',  'Panadería'),
    ('CAFE', 'Barra de Café');

-- ------------------------------------------------------------
-- SOCIOS DE LA ASOCIACIÓN (stakeholders financieros)
-- ------------------------------------------------------------
CREATE TABLE socios (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre              TEXT    NOT NULL,
    categoria_socio_id  INTEGER NOT NULL REFERENCES categorias_socio(id),
    porcentaje_utilidad REAL    NOT NULL DEFAULT 100.0, -- % que recibe del total de su categoría
    activo              INTEGER NOT NULL DEFAULT 1
);

-- ------------------------------------------------------------
-- CATÁLOGO DE PRODUCTOS (RF-01: etiqueta por categoría)
-- ------------------------------------------------------------
CREATE TABLE productos (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre              TEXT    NOT NULL,
    precio              REAL    NOT NULL CHECK(precio >= 0),
    categoria_socio_id  INTEGER NOT NULL REFERENCES categorias_socio(id),
    activo              INTEGER NOT NULL DEFAULT 1,
    creado_en           TEXT    NOT NULL DEFAULT (datetime('now','localtime'))
);

-- Productos de ejemplo
INSERT INTO productos (nombre, precio, categoria_socio_id) VALUES
    ('Café Americano',   30.0, 2),
    ('Café Cappuccino',  45.0, 2),
    ('Café Latte',       50.0, 2),
    ('Pan de Dulce',     15.0, 1),
    ('Croissant',        25.0, 1),
    ('Concha',           12.0, 1);

-- ------------------------------------------------------------
-- COMBOS (RF-01 crítico: ¿quién asume el descuento?)
-- ------------------------------------------------------------
CREATE TABLE combos (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre          TEXT    NOT NULL,
    precio_combo    REAL    NOT NULL,
    activo          INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE combo_productos (
    id                      INTEGER PRIMARY KEY AUTOINCREMENT,
    combo_id                INTEGER NOT NULL REFERENCES combos(id),
    producto_id             INTEGER NOT NULL REFERENCES productos(id),
    cantidad                INTEGER NOT NULL DEFAULT 1,
    -- El descuento se distribuye proporcionalmente por default,
    -- pero se puede asignar manualmente a una categoría
    absorbe_descuento       INTEGER NOT NULL DEFAULT 0  -- 1 = esta línea absorbe el descuento total del combo
);

-- Combo: Café + Pan
INSERT INTO combos (nombre, precio_combo) VALUES ('Café + Pan', 40.0);
INSERT INTO combo_productos (combo_id, producto_id, cantidad, absorbe_descuento) VALUES
    (1, 1, 1, 0),   -- Café Americano (precio normal: 30)
    (1, 4, 1, 1);   -- Pan de Dulce absorbe el descuento (precio normal: 15 → combo total 40 vs 45)

-- ------------------------------------------------------------
-- INVENTARIO / INSUMOS (RF-03: Stock Multi-Almacén lógico)
-- ------------------------------------------------------------
CREATE TABLE insumos (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre              TEXT    NOT NULL,
    unidad              TEXT    NOT NULL,       -- 'kg', 'lt', 'pza', etc.
    stock_actual        REAL    NOT NULL DEFAULT 0,
    stock_minimo        REAL    NOT NULL DEFAULT 0,
    categoria_socio_id  INTEGER NOT NULL REFERENCES categorias_socio(id)  -- almacén lógico
);

CREATE TABLE producto_insumos (
    producto_id INTEGER NOT NULL REFERENCES productos(id),
    insumo_id   INTEGER NOT NULL REFERENCES insumos(id),
    cantidad    REAL    NOT NULL,
    PRIMARY KEY (producto_id, insumo_id)
);

-- ------------------------------------------------------------
-- TURNOS Y CORTE DE CAJA (RF-04: Cierre de Turno Parcial)
-- ------------------------------------------------------------
CREATE TABLE turnos (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    usuario_id          INTEGER NOT NULL REFERENCES usuarios(id),
    tipo_turno          TEXT    NOT NULL CHECK(tipo_turno IN ('matutino', 'vespertino')),
    apertura_en         TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    fondo_inicial       REAL    NOT NULL DEFAULT 0,
    cierre_en           TEXT,
    efectivo_contado    REAL,                  -- lo que el cajero cuenta físicamente (corte ciego)
    efectivo_sistema    REAL,                  -- lo que el sistema calculó
    diferencia          REAL GENERATED ALWAYS AS (
                            CASE WHEN efectivo_contado IS NOT NULL
                            THEN efectivo_contado - efectivo_sistema
                            ELSE NULL END
                        ) STORED,
    estado              TEXT    NOT NULL DEFAULT 'abierto' CHECK(estado IN ('abierto', 'cerrado'))
);

-- ------------------------------------------------------------
-- VENTAS (RF-02: Ticket unificado para el cliente)
-- ------------------------------------------------------------
CREATE TABLE ventas (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    turno_id        INTEGER NOT NULL REFERENCES turnos(id),
    fecha_hora      TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    total           REAL    NOT NULL,
    metodo_pago     TEXT    NOT NULL CHECK(metodo_pago IN ('efectivo', 'tarjeta', 'transferencia')),
    es_combo        INTEGER NOT NULL DEFAULT 0,
    combo_id        INTEGER REFERENCES combos(id),
    folio           TEXT    UNIQUE,            -- para ticket impreso
    estado          TEXT    NOT NULL DEFAULT 'completada' CHECK(estado IN ('completada', 'cancelada'))
);

-- ------------------------------------------------------------
-- DETALLE DE VENTAS (RF-01: etiqueta por categoría de socio)
-- ------------------------------------------------------------
CREATE TABLE venta_detalle (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    venta_id            INTEGER NOT NULL REFERENCES ventas(id),
    producto_id         INTEGER NOT NULL REFERENCES productos(id),
    cantidad            INTEGER NOT NULL DEFAULT 1,
    precio_unitario     REAL    NOT NULL,
    subtotal            REAL    NOT NULL,
    categoria_socio_id  INTEGER NOT NULL REFERENCES categorias_socio(id)  -- RF-01: etiqueta interna
);

-- ------------------------------------------------------------
-- VENTAS OFFLINE / MANUAL (contingencia sin internet o fallo)
-- ------------------------------------------------------------
CREATE TABLE ventas_manuales (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    turno_id        INTEGER NOT NULL REFERENCES turnos(id),
    fecha_hora      TEXT    NOT NULL DEFAULT (datetime('now','localtime')),
    descripcion     TEXT    NOT NULL,           -- ej: "1 café + 1 pan"
    monto_pan       REAL    NOT NULL DEFAULT 0,
    monto_cafe      REAL    NOT NULL DEFAULT 0,
    sincronizada    INTEGER NOT NULL DEFAULT 0  -- 1 cuando se sube al sistema
);

-- ------------------------------------------------------------
-- REPORTE DE ASOCIACIÓN (RF-05: Vista de cierre de día)
-- Generada por consulta, pero también como vista materializable
-- ------------------------------------------------------------
CREATE VIEW reporte_asociacion AS
SELECT
    t.id                                                    AS turno_id,
    t.tipo_turno,
    u.nombre                                                AS cajero,
    t.apertura_en,
    t.cierre_en,

    -- Totales globales
    SUM(vd.subtotal)                                        AS total_venta,
    SUM(CASE WHEN v.metodo_pago = 'efectivo' THEN vd.subtotal ELSE 0 END) AS total_efectivo,

    -- Totales por categoría (RF-05)
    SUM(CASE WHEN vd.categoria_socio_id = 1 THEN vd.subtotal ELSE 0 END) AS total_panaderia,
    SUM(CASE WHEN vd.categoria_socio_id = 2 THEN vd.subtotal ELSE 0 END) AS total_cafe

FROM turnos t
JOIN usuarios u         ON u.id = t.usuario_id
JOIN ventas v           ON v.turno_id = t.id AND v.estado = 'completada'
JOIN venta_detalle vd   ON vd.venta_id = v.id
GROUP BY t.id;

-- ------------------------------------------------------------
-- ÍNDICES para rendimiento
-- ------------------------------------------------------------
CREATE INDEX idx_ventas_turno     ON ventas(turno_id);
CREATE INDEX idx_detalle_venta    ON venta_detalle(venta_id);
CREATE INDEX idx_detalle_cat      ON venta_detalle(categoria_socio_id);
CREATE INDEX idx_productos_cat    ON productos(categoria_socio_id);
CREATE INDEX idx_turnos_estado    ON turnos(estado);

