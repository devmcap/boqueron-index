# 001. Registered tourist flat counts get their own contract, per neighborhood only

- Status: accepted
- Date: 2026-12-11

## Context

The housing page (spec §6.4) shows how many tourist flats each neighborhood has. The best
source for that number is the Junta de Andalucía tourism registry, OpenRTA
(`docs/sources/housing.md`, section B): official, CC BY 4.0, updated daily. A registry record
has no price, so its useful output is a *count* of registered flats per area and date.

That count does not fit the collector contract (spec §4): `Observation.price` and
`Observation.unit` are required, and a count with a fake price would pollute the price series.
The housing research already decided that registry counts get their own model (Decision 1,
2026-12-06), but left its design open.

The area level also needed a decision. The City Council publishes 419 neighborhoods (barrios)
and 11 districts as separate layers, and the neighborhood layer has no district field. A
geometric check on 2026-12-11 (`da_cartografiaBarrio-4326` against
`da_cartografiaDistritoMunicipal-4326`) found that 414 neighborhoods lie at least 99% inside
one district, but 5 are split between two:

| Neighborhood | Split |
|---|---|
| Parque del Guadalhorce | Churriana 84.8% / Carretera de Cádiz 15.2% |
| Depuradora Guadalhorce | Churriana 76.2% / Carretera de Cádiz 23.8% |
| La Caleta | Centro 87.0% / Este 13.0% |
| Mármoles | Centro 62.8% / Cruz de Humilladero 37.2% |
| La Trinidad | Centro 53.2% / Bailén-Miraflores 46.8% |

So district totals cannot be derived exactly by adding up neighborhoods.

## Decision

1. **Housing only.** A new `RegisteredFlatCount` dataclass in `src/boqueron/core/models.py`
   (`source_id`, `neighborhood_id`, `count`, `observed_at`), validated like `Observation`:
   UTC-aware `observed_at`, non-empty ids, `count` a non-negative `int`. It is not a generic
   per-area statistics model and has no `metric` field.
2. **Neighborhoods only, by official code.** Counts are stored and shown per neighborhood; there
   are no district rows and no district aggregation endpoint. A neighborhood is identified by
   the City Council code `ID_BARRIO` (as a string), not by its name. Migration 002 adds
   `areas.external_id` (unique per kind; `ID_BARRIO` for neighborhoods, `ID_DISMUNI` for
   districts), and the pipeline maps the code to `areas.id`.
3. **A second protocol.** `Collector` and `Observation` stay unchanged. The OpenRTA collector
   implements `RegisteredFlatCountCollector`: the same `fetch() -> RawSnapshot`, and
   `parse(raw) -> list[RegisteredFlatCount]`. Every priced source keeps using `Collector`.
4. **Distinct source ids.** The two housing collectors are `housing_airbnb` (Inside Airbnb,
   `Collector`) and `housing_registry` (OpenRTA, `RegisteredFlatCountCollector`).
5. **Zero is stored.** The collector emits a count for every neighborhood, with `count = 0` when
   it has no registered flats, so "0 flats" and "no data" can be told apart.
6. **Storage.** `registered_flat_counts (area_id, area_kind, observed_on, count, run_id)`:
   - `observed_at` is the date of the registry state at 00:00 UTC; the table keeps it as
     `observed_on DATE`, and the primary key `(area_id, observed_on)` allows one count per
     neighborhood and date.
   - A composite foreign key `(area_id, area_kind) → areas(id, kind)` with
     `area_kind = 'neighborhood'` makes district rows impossible.
   - No `source_id` or `extra` columns: provenance comes from `run_id`, as in `observations`.
7. **API in the same change.** `GET /v1/housing/registered-flats`, separate from
   `/v1/housing/areas` (which has district rows and a different snapshot date), returns a GeoJSON
   FeatureCollection with one feature per neighborhood (`neighborhood_id`, `name`,
   `registered_flats`). Its only parameter is `date`, defaulting to the latest date. The API
   implementation comes later.

## Alternatives considered

- **(A) Widen `parse()` to `list[Observation | RegisteredFlatCount]`.** Rejected: it loosens the
  contract for every collector, for the sake of one source.
- **(C) A generic `Collector[T]`.** Rejected: over-abstraction for a single case.
- **A generic per-area statistics model (`metric`, `value`).** Rejected: housing is the only
  case today.
- **District counts.** Rejected: 5 neighborhoods are split between districts, so any district
  total would be approximate.
- **Neighborhood by name.** Rejected: names are padded, inconsistently accented, and can change.

## Consequences

- **`isinstance()` cannot tell the two protocols apart.** `@runtime_checkable` only checks that
  `fetch` and `parse` exist, not their return types, so an OpenRTA collector also passes
  `isinstance(x, Collector)` (a test pins this). The pipeline, which does not exist yet, must
  know each collector's kind some other way, for example a separate registry next to
  `collectors.REGISTRY`.
- **The areas seed script must fill `areas.external_id`** (`ID_BARRIO` / `ID_DISMUNI`, as text).
  The column is `NOT NULL`, so the script cannot load an area without it.
- **Open point for the OpenRTA collector task.** `parse()` is pure and receives only the OpenRTA
  dump, but assigning flats to neighborhoods needs the neighborhood polygons and a reprojection
  from EPSG:25830. How the collector gets the polygons (for example a versioned copy of the
  City Council GeoJSON) is decided in that task. Flats outside every polygon are not counted.
- The housing page cannot show registered flats per district. Inside Airbnb prices and listing
  counts are unaffected by this decision.
