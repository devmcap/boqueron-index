# Housing fixtures

Real responses recorded on 2026-12-06 (see `docs/sources/housing.md`). Each file was trimmed to keep
the repository small and to remove personal data. Values in the rows and features that were kept
are unchanged.

| File | Origin | Trimming |
|---|---|---|
| `insideairbnb_listings_2026-09-28_sample.csv` | `https://data.insideairbnb.com/spain/andaluc%C3%ADa/malaga/2026-09-28/data/listings.csv.gz` (CC BY 4.0, Inside Airbnb) | 50 of 9,505 rows (fixed random seed, 3 per district plus edge cases: no price, outliers, every room type, empty and "Exempt" licenses). Only 19 of 90 columns are kept. Dropped: host names, ids and URLs, picture URLs, free-text name, description and reviews. Uncompressed. |
| `insideairbnb_neighbourhoods_2026-09-28.csv` | `…/2026-09-28/visualisations/neighbourhoods.csv` | None (complete file). |
| `insideairbnb_neighbourhoods_2026-09-28_sample.geojson` | `…/2026-09-28/visualisations/neighbourhoods.geojson` | 2 of 11 features (Centro, Churriana). |
| `malaga_districts_4326_sample.geojson` | `https://datosabiertos.malaga.eu/recursos/urbanismoEInfraestructura/planimetria/callejero/da_cartografiaDistritoMunicipal-4326.geojson` (CC BY 4.0, Ayuntamiento de Málaga) | 3 of 11 features (Centro, Este as the only MultiPolygon, and Ciudad Jardín with a padded name). `totalFeatures`, `numberMatched` and `numberReturned` are set to the new count. |
| `malaga_neighborhoods_4326_sample.geojson` | `…/callejero/da_cartografiaBarrio-4326.geojson` (CC BY 4.0, Ayuntamiento de Málaga) | 10 of 419 features (Centro and nearby). Counts are updated as above. |
| `openrta_vut_malaga_2026-12-06_sample.json` | `https://datos.juntadeandalucia.es/api/v0/openrta/all?format=json` (CC BY 4.0, Junta de Andalucía) | 20 of 12,603 Málaga `Vivienda de uso turístico` records (one without coordinates, one by rooms). Only 18 non-personal keys are kept. Dropped: holder, email, phone, mobile, cadastral reference, address and name. Indented for readability. |
