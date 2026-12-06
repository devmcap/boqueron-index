-- The Boquerón Index: initial schema.
-- Migrations are applied in numeric order and are never edited once published:
-- any change goes into a new migration (002_..., 003_...).

CREATE EXTENSION IF NOT EXISTS postgis;

-- Data sources (one row per collector).
CREATE TABLE sources (
    id            TEXT PRIMARY KEY,                 -- "fuel", "electricity", ...
    name          TEXT NOT NULL,
    url           TEXT NOT NULL,
    license       TEXT,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Anything with a price: a fuel station, an hour of the day, a listing, a product.
CREATE TABLE items (
    id            BIGSERIAL PRIMARY KEY,
    source_id     TEXT NOT NULL REFERENCES sources(id),
    external_id   TEXT NOT NULL,                    -- Observation.item_id
    name          TEXT NOT NULL,
    location      GEOGRAPHY(POINT, 4326),           -- NULL when it has no location
    extra         JSONB NOT NULL DEFAULT '{}',
    first_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (source_id, external_id)
);
CREATE INDEX items_location_idx ON items USING GIST (location);

-- Every collector run.
CREATE TABLE runs (
    id            BIGSERIAL PRIMARY KEY,
    source_id     TEXT NOT NULL REFERENCES sources(id),
    started_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at   TIMESTAMPTZ,
    status        TEXT NOT NULL DEFAULT 'running'
                  CHECK (status IN ('running', 'success', 'failed')),
    raw_path      TEXT,                             -- where the RawSnapshot was stored
    observations  INTEGER,
    error         TEXT
);
CREATE INDEX runs_source_started_idx ON runs (source_id, started_at DESC);

-- The price time series.
CREATE TABLE observations (
    item_id       BIGINT NOT NULL REFERENCES items(id),
    category      TEXT NOT NULL,                    -- "gasoline95", "kwh", ...
    observed_at   TIMESTAMPTZ NOT NULL,
    price         NUMERIC(12, 4) NOT NULL CHECK (price >= 0),
    unit          TEXT NOT NULL,                    -- "EUR/l", "EUR/kWh", ...
    run_id        BIGINT REFERENCES runs(id),
    PRIMARY KEY (item_id, category, observed_at)    -- reprocessing never duplicates data
);
CREATE INDEX observations_category_time_idx ON observations (category, observed_at DESC);

-- Málaga areas (districts and neighborhoods) for per-area aggregation.
CREATE TABLE areas (
    id            BIGSERIAL PRIMARY KEY,
    kind          TEXT NOT NULL CHECK (kind IN ('district', 'neighborhood')),
    name          TEXT NOT NULL,
    geom          GEOGRAPHY(MULTIPOLYGON, 4326) NOT NULL,
    UNIQUE (kind, name)
);
CREATE INDEX areas_geom_idx ON areas USING GIST (geom);
