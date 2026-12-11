-- The Boquerón Index: registered tourist flat counts (ADR 001).
-- Counts of flats in the Junta de Andalucía tourism registry (OpenRTA). They have no
-- price, so they do not fit `observations`. Housing only, and per neighborhood only:
-- there are no district rows (some neighborhoods are split between two districts).

-- Official City Council code of each area: ID_BARRIO for neighborhoods, ID_DISMUNI for
-- districts. It is stable when a name changes, and it is how collectors identify areas.
-- The areas seed script fills it.
ALTER TABLE areas ADD COLUMN external_id TEXT NOT NULL;
ALTER TABLE areas ADD CONSTRAINT areas_kind_external_id_key UNIQUE (kind, external_id);

-- Lets other tables reference an area together with its kind (see area_kind below).
ALTER TABLE areas ADD CONSTRAINT areas_id_kind_key UNIQUE (id, kind);

-- One row per neighborhood and date: RegisteredFlatCount from core/models.py.
-- Every neighborhood gets a row on each date, with count = 0 when it has no registered
-- flats, so a missing row means "no data", never "0 flats".
CREATE TABLE registered_flat_counts (
    area_id       BIGINT NOT NULL,                  -- areas.id, from RegisteredFlatCount.neighborhood_id
    area_kind     TEXT NOT NULL DEFAULT 'neighborhood'
                  CHECK (area_kind = 'neighborhood'),  -- districts can never get a count
    observed_on   DATE NOT NULL,                    -- UTC date of RegisteredFlatCount.observed_at
    count         INTEGER NOT NULL CHECK (count >= 0),
    run_id        BIGINT REFERENCES runs(id),       -- provenance (source and raw snapshot)
    PRIMARY KEY (area_id, observed_on),             -- one count per neighborhood and date
    FOREIGN KEY (area_id, area_kind) REFERENCES areas(id, kind)
);
CREATE INDEX registered_flat_counts_date_idx ON registered_flat_counts (observed_on DESC);
