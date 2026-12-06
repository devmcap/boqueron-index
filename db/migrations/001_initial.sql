-- The Boquerón Index: esquema inicial.
-- Las migraciones se aplican en orden numérico y nunca se editan una vez publicadas:
-- cualquier cambio va en una migración nueva (002_..., 003_...).

CREATE EXTENSION IF NOT EXISTS postgis;

-- Fuentes de datos (una fila por collector).
CREATE TABLE sources (
    id            TEXT PRIMARY KEY,                 -- "carburantes", "pvpc", ...
    name          TEXT NOT NULL,
    url           TEXT NOT NULL,
    license       TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Lo que tiene precio: una gasolinera, una hora del día, un anuncio, un producto.
CREATE TABLE items (
    id            BIGSERIAL PRIMARY KEY,
    source_id     TEXT NOT NULL REFERENCES sources(id),
    external_id   TEXT NOT NULL,                    -- Observation.item_id
    name          TEXT NOT NULL,
    location      GEOGRAPHY(POINT, 4326),           -- NULL si no tiene ubicación
    extra         JSONB NOT NULL DEFAULT '{}',
    first_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (source_id, external_id)
);
CREATE INDEX items_location_idx ON items USING GIST (location);

-- Cada ejecución de un collector.
CREATE TABLE runs (
    id            BIGSERIAL PRIMARY KEY,
    source_id     TEXT NOT NULL REFERENCES sources(id),
    started_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at   TIMESTAMPTZ,
    status        TEXT NOT NULL DEFAULT 'running'
                  CHECK (status IN ('running', 'success', 'failed')),
    raw_path      TEXT,                             -- dónde se guardó el RawSnapshot
    observations  INTEGER,
    error         TEXT
);
CREATE INDEX runs_source_started_idx ON runs (source_id, started_at DESC);

-- La serie temporal de precios.
CREATE TABLE observations (
    item_id       BIGINT NOT NULL REFERENCES items(id),
    category      TEXT NOT NULL,                    -- "gasolina95", "kwh", ...
    observed_at   TIMESTAMPTZ NOT NULL,
    price         NUMERIC(12, 4) NOT NULL CHECK (price >= 0),
    unit          TEXT NOT NULL,                    -- "EUR/l", "EUR/kWh", ...
    run_id        BIGINT REFERENCES runs(id),
    PRIMARY KEY (item_id, category, observed_at)    -- reprocesar no duplica datos
);
CREATE INDEX observations_category_time_idx ON observations (category, observed_at DESC);

-- Zonas de Málaga (distritos y barrios) para agregar por área.
CREATE TABLE areas (
    id            BIGSERIAL PRIMARY KEY,
    kind          TEXT NOT NULL CHECK (kind IN ('distrito', 'barrio')),
    name          TEXT NOT NULL,
    geom          GEOGRAPHY(MULTIPOLYGON, 4326) NOT NULL,
    UNIQUE (kind, name)
);
CREATE INDEX areas_geom_idx ON areas USING GIST (geom);
