# Source: Spanish Ministry fuel station prices (ServiciosRESTCarburantes)

> Report filled in by the research agent for each source. Copy this file to `docs/sources/<source_id>.md`.

## Summary

- **source_id**: `fuel`
- **Category**: fuel
- **Verdict**: ✅ feasible
- **Reason for the verdict** (one sentence): An official, keyless JSON API returns current prices for all 313 stations in Málaga province in one ~330 KB request, has a dated history going back to at least 2010, and may be reused under Spain's public-sector reuse rules with attribution. **However, the API has moved to a new domain and the old one returns 503.**

## Access

- **URL / endpoint**:
  - Current prices, whole province (what the collector should call):
    `GET https://energia.serviciosmin.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestres/FiltroProvincia/29`
  - Municipality filter (it exists): `.../EstacionesTerrestres/FiltroMunicipio/{IDMunicipio}`. The city of Málaga is `IDMunicipio=4521`, which returned 57 stations. This is the Ministry's internal id, **not** the INE municipality code. Get ids from `.../Listados/MunicipiosPorProvincia/29`.
  - Province + single product: `.../EstacionesTerrestres/FiltroProvinciaProducto/29/{IDProducto}`. Not needed, because the province call already returns every product.
  - History: `.../EstacionesTerrestresHist/FiltroProvincia/{DD-MM-YYYY}/29` (also `FiltroMunicipio/{FECHA}/{IDMunicipio}` and the `...Producto` variants).
  - Reference lists: `.../Listados/Provincias/`, `.../Listados/ProductosPetroliferos/`, `.../Listados/MunicipiosPorProvincia/29`.
  - Endpoint list (official help page): `https://energia.serviciosmin.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/help`. The help page spells the path `ServiciosRestCarburantes`, but the path is case-insensitive.
  - ⚠️ **The old host is dead.** `https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/...`, which most tutorials and third-party projects still use, returned `HTTP 503 Service Unavailable` for every path on 2026-12-06. `https://geoportalgasolineras.es/` also returned 503. The same paths work on `energia.serviciosmin.gob.es`.
- **Type**: official API
- **Authentication**: None. No key, no registration. The API also sends `Access-Control-Allow-Origin: *`.
- **Format**: JSON (`Content-Type: application/json; charset=utf-8`, UTF-8 without BOM, one single line). It returns XML instead when called with `Accept: application/xml`. Minimal example, with one station and the unused product fields removed:

  ```json
  {
    "Fecha": "06/12/2026 19:08:48",
    "ListaEESSPrecio": [
      {
        "C.P.": "29530",
        "Dirección": "CL PLAZA. CONSTITUCION, 14",
        "Horario": "L-D: 09:00-14:00 y 17:00-20:00",
        "Latitud": "37,206167",
        "Localidad": "ALAMEDA",
        "Longitud (WGS84)": "-4,654250",
        "Margen": "D",
        "Municipio": "Alameda",
        "Precio Gases licuados del petróleo": "",
        "Precio Gasoleo A": "1,605",
        "Precio Gasoleo Premium": "1,665",
        "Precio Gasolina 95 E5": "1,435",
        "Precio Gasolina 98 E5": "",
        "Provincia": "MÁLAGA",
        "Remisión": "dm",
        "Rótulo": "DINERGIA",
        "Tipo Venta": "P",
        "% BioEtanol": "0,0",
        "% Éster metílico": "0,0",
        "IDEESS": "7386",
        "IDMunicipio": "4455",
        "IDProvincia": "29",
        "IDCCAA": "01"
      }
    ],
    "Nota": "Archivo de todos los productos en todas las estaciones de servicio. La actualización de precios se realiza cada media hora, con los precios en vigor en ese momento.",
    "ResultadoConsulta": "OK"
  }
  ```

  In the raw bytes, slashes are escaped (`"06\/12\/2026 19:08:48"`), which is standard JSON. Every station object has the same 41 keys, and every value is a string.
- **How to filter to Málaga**: Use the province id `29`, which is confirmed by `Listados/Provincias/`: `{"IDPovincia":"29","IDCCAA":"01","Provincia":"MÁLAGA","CCAA":"Andalucia"}`. The key really is spelled `IDPovincia` in that listing. Andalucía is `IDCCAA=01`. Use the municipality filter above if only the city is needed. The province call is cheap enough that the collector should fetch the whole province and filter later if needed.

## Terms

- **License or terms of use**: No licence specific to this dataset could be confirmed. The datos.gob.es catalogue entry (`https://datos.gob.es/es/catalogo/e05068001-precio-de-carburantes-en-las-gasolineras-espanolas`) returns "Página no encontrada" (404) as of 2026-12-06, and the API itself states no licence. The applicable terms are the general MITECO legal notice (`https://www.miteco.gob.es/es/atencion-al-ciudadano/aviso-legal.html`) under Ley 37/2007 on the reuse of public-sector information and Real Decreto 1495/2011. The relevant parts:
  - "Esta información puede ser utilizada en parte o en su integridad, sin necesidad de autorización expresa" ("This information may be used in part or in full, without express authorisation"). The source must be cited.
  - It must not be stated or suggested that the Ministry "participan, patrocinan o apoyan" ("participates in, sponsors or supports") the reuse.
  - "Se conservarán y no se alterarán ni suprimirán los metadatos sobre la fecha de actualización" ("The metadata about the update date will be kept and not altered or removed").
  - The datos.gob.es general notice (`https://datos.gob.es/es/aviso-legal`) adds: "Está prohibido desnaturalizar el sentido de la información" ("It is forbidden to distort the meaning of the information"), and the date of the last update must be stated.
  - The Ministry may change or suspend the service "en cualquier momento y sin necesidad de previo aviso" ("at any time and without prior notice"). The domain move shows this happens.
- **robots.txt**: `energia.serviciosmin.gob.es/robots.txt` returns 404, so it has no rules. The old `sedeaplicaciones.minetur.gob.es/robots.txt` only disallows named crawlers (AhrefsBot, SemrushBot, Googlebot, Bingbot) and does not block API clients.
- **Rate limits**: None documented and no rate-limit headers in responses. The data only changes every 30 minutes, so the collector should poll **at most every 30 minutes**, send the honest User-Agent and back off on 5xx. The service is known to have occasional 503 outages.
- **Required attribution**: Cite the source and the data's update time. Suggested wording for the website footer and the fuel page: "Source: Ministerio para la Transición Ecológica y el Reto Demográfico — Precios de carburantes en las estaciones de servicio. Data as of {Fecha}." Do not imply endorsement.

## Data

- **Update frequency**: Every 30 minutes, according to the response's own `Nota` field ("La actualización de precios se realiza cada media hora, con los precios en vigor en ese momento"). Stations only have to report when they change a price, so many prices stay the same for days.
- **Available history**: Yes, by day. `EstacionesTerrestresHist/FiltroProvincia/{DD-MM-YYYY}/29` returns the same structure with `"Fecha": "06/12/2025 0:00:00"`, one snapshot per day. Verified for 2025-12-06 (306 stations) and 2010-01-01 (203 stations). This allows a backfill of daily prices per station, which is useful for the "how has its price changed" chart from the first day. Intraday history is not available, so our own 30-minute polling is the only source for it.
- **Useful fields** and how they map to `Observation`:

  | Observation field | Source | Notes |
  |---|---|---|
  | `source_id` | constant `"fuel"` | |
  | `item_id` | `IDEESS` | Stable numeric station id as a string (e.g. `"7386"`), unique in the response. |
  | `item_name` | `Rótulo` + `Dirección` (+ `Municipio`) | `Rótulo` is the brand or sign (e.g. `REPSOL`, `SHELL`, `BALLENOIL`) and can be the owner's name for independent stations. Strip whitespace. |
  | `category` | one `Observation` per non-empty price field | See the table below. |
  | `price` | price field value | Spanish decimal comma, 3 decimals: `"1,605"` → `Decimal("1.605")`. Never use `float`. An empty string means the station does not sell that product, so emit no observation. |
  | `unit` | `"EUR/l"` | Liquid fuels and LPG are priced per litre. Compressed and liquefied natural gas are priced per kg (see Known issues). |
  | `observed_at` | top-level `Fecha` | `DD/MM/YYYY HH:MM:SS`, **local Europe/Madrid time** with no offset. Verified: `Fecha` `19:08:48` matched the HTTP `Date` `18:08:48 GMT` (CET, UTC+1). Convert to UTC with `zoneinfo("Europe/Madrid")`. There is **no per-station timestamp**: `Fecha` is when the file was generated, not when the station last changed its price. History responses use `0:00:00` (one-digit hour). |
  | `location` | `Latitud`, `Longitud (WGS84)` | WGS84 decimal degrees, comma decimals, 6 decimals: `Point(lat=37.206167, lon=-4.654250)`. In this snapshot every station had coordinates, ranging from lat 36.33 to 37.27 and lon -5.33 to -3.88 (inside the province). |
  | `extra` | `C.P.`, `Dirección`, `Localidad`, `Municipio`, `IDMunicipio`, `Horario`, `Margen`, `Tipo Venta`, `Remisión`, `% BioEtanol`, `% Éster metílico` | `Horario` is opening hours as free text (e.g. `L-D: 24H`). `Margen` is the side of the road (`D` right, `I` left, `N` none). `Tipo Venta` is `P` public or `R` restricted (all 313 are `P` today). `Remisión` is the reporting channel (`dm`/`OM`), meaning unclear and probably not useful. |

  Price field → category:

  | Source field | Category | Stations with a price (Málaga, 2026-12-06, n=313) |
  |---|---|---|
  | `Precio Gasolina 95 E5` | `gasoline95` | 307 |
  | `Precio Gasolina 98 E5` | `gasoline98` | 167 |
  | `Precio Gasoleo A` | `diesel` | 310 |
  | `Precio Gasoleo Premium` | `diesel_premium` | 212 |
  | `Precio Gases licuados del petróleo` | `lpg` | 34 |

  Other price fields present but out of scope for the agreed categories: `Precio Gasolina 95 E5 Premium` (44), `Precio Gasolina 98 E10` (1), `Precio Gasolina 95 E10` / `E25` / `E85` (0), `Precio Gasoleo B` (35, agricultural red diesel, not for road cars), `Precio Diésel Renovable` (18), `Precio Adblue` (74), `Precio Gas Natural Comprimido` (1), `Precio Gas Natural Licuado` (1), `Precio Biogas Natural Licuado` (1), `Precio Biogas Natural Comprimido`, `Precio Biodiesel`, `Precio Bioetanol`, `Precio Gasolina Renovable`, `Precio Hidrogeno`, `Precio Metanol`, `Precio Amoniaco` (all 0). `Gasolina 95 E5 Premium` could be added later as `gasoline95_premium` if the tech lead wants it. It is not mapped to `gasoline95` here so the averages are not mixed.

- **Known issues**:
  - **Domain move**: The legacy host `sedeaplicaciones.minetur.gob.es` returns 503. The base URL must be configurable (environment variable or constant) so the next move only needs a config change.
  - **Missing prices**: These are empty strings `""`, not `null` and not `0`. In this snapshot 6 stations had no 95 E5 price and 3 had no diesel price, including diesel-only stations and two gas-only stations (`NATURGY ANTEQUERA`, `HAM`) with neither. No station had all prices empty. No zero or negative prices were seen.
  - **Spread of values**: 95 E5 ranges from 1.279 to 2.099 €/l and diesel from 1.517 to 2.049 €/l. These are plausible (low-cost unattended stations against motorway stations), not obviously wrong, but the analytics wave should flag outliers rather than trust every value.
  - **Units**: The field names carry no unit. Liquid fuels and LPG are €/l. Compressed and liquefied natural gas and biogas are believed to be **€/kg**, which is how Spanish stations sell them, but the API does not say so. This does not affect the five agreed categories.
  - **Number format**: The API uses comma decimals for prices, coordinates and percentages. Always parse with `value.replace(",", ".")` into `Decimal` (or `float` only for coordinates).
  - **Whitespace**: Some strings have leading or trailing spaces (7 in today's file: `"Rótulo":"BP "`, `"Dirección":" N-331 KM 114,2, "`). History responses pad `Localidad` with many spaces. Always use `.strip()`.
  - **Encoding**: Clean UTF-8 with no BOM. The JSON keys themselves contain non-ASCII characters and spaces (`"Rótulo"`, `"Dirección"`, `"Remisión"`, `"% Éster metílico"`, `"Longitud (WGS84)"`, `"C.P."`), so the parser must look them up exactly. The Windows console shows them as mojibake, but the bytes are correct.
  - **Typo in a listing key**: `Listados/Provincias/` uses `IDPovincia`, not `IDProvincia`. Station objects use the correct `IDProvincia`.
  - **No per-station update time**: An unchanged price looks the same as a fresh one. Store one observation per poll (or deduplicate on unchanged price in the pipeline, which is the tech lead's call).
  - **Availability**: Public forum threads on datos.gob.es report occasional 503 errors on this service. Retries with back-off are needed.

## Verification

- Checked on **2026-12-06** (about 18:08–18:10 UTC) with `curl`, using the User-Agent `BoqueronIndex/0.1 (+https://github.com/devmcap/boqueron-index)` and `Accept: application/json`. About ten requests in total:
  ```bash
  B=https://energia.serviciosmin.gob.es/ServiciosRESTCarburantes/PreciosCarburantes
  curl -A "$UA" -H "Accept: application/json" "$B/EstacionesTerrestres/FiltroProvincia/29"          # 200, 330,842 bytes, 313 stations
  curl -A "$UA" -H "Accept: application/json" "$B/EstacionesTerrestres/FiltroMunicipio/4521"        # 200, 57 stations (Málaga city)
  curl -A "$UA" -H "Accept: application/json" "$B/EstacionesTerrestresHist/FiltroProvincia/06-12-2025/29"  # 200, 306 stations
  curl -A "$UA" -H "Accept: application/json" "$B/EstacionesTerrestresHist/FiltroProvincia/01-01-2010/29"  # 200, 203 stations
  curl -A "$UA" -H "Accept: application/json" "$B/Listados/Provincias/"                             # 200
  curl -A "$UA" -H "Accept: application/json" "$B/Listados/ProductosPetroliferos/"                  # 200
  curl -A "$UA" -H "Accept: application/json" "$B/Listados/MunicipiosPorProvincia/29"               # 200
  curl -A "$UA" "https://sedeaplicaciones.minetur.gob.es/ServiciosRESTCarburantes/PreciosCarburantes/EstacionesTerrestres/FiltroProvincia/29"  # 503
  ```
  The response was then analysed with a short Python script: key sets, empty-value counts per price field, minimum and maximum values, coordinate ranges and whitespace.
- Real response saved as a fixture in: `src/boqueron/collectors/fuel/fixtures/malaga_province_20261206.json`.
  - **Trimmed**: The full response was 330,842 bytes (313 stations), above the ~300 KB limit, so the fixture keeps **50 stations** (52,879 bytes). Station objects were cut from the original bytes and joined with commas, not re-serialized, so the formatting matches the API exactly: single line, `\/` escapes, UTF-8, key order, and the original `Fecha`, `Nota` and `ResultadoConsulta`. The 50 stations were chosen on purpose and are kept in original order. They include every station missing 95 E5 or diesel (two of them have neither), every station with padded strings, the stations with CNG, LNG, biogas and 98 E10 prices, 8 LPG stations, and Málaga-city stations (`IDMunicipio=4521`) to make up the total.
  - Product IDs (from `Listados/ProductosPetroliferos/`) in case the per-product endpoints are needed: 95 E5 = `1`, 98 E5 = `3`, Gasóleo A = `4`, Gasóleo Premium = `5`, GLP = `17`.
