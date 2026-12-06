# Source: Groceries (supermarket basket)

> Feasibility report for `source_id: groceries`. Research done on 2026-12-06 with an honest
> User-Agent (`BoqueronIndex/0.1 (+https://github.com/devmcap/boqueron-index)`), a handful
> of requests per site, no logins, no accounts and no attempt to get past any protection.

## Summary

- **source_id**: `groceries`
- **Category**: groceries
- **Verdict**: ❌ rejected for daily per-chain prices (for now) → ✅ fallback: INE provincial CPI for Málaga (food subgroup)
- **Reason for the verdict** (one sentence): every chain either blocks an honest client (Cloudflare or Akamai 403), disallows the price endpoints in robots.txt, hides prices behind store selection or login, or has terms of use that forbid reusing its content in a public, derived service; none offers an official API or open data, so no chain can be scraped daily in a way that is both legal and robust without written permission.

### Verdict in one table

| Chain | Online prices for Málaga | How prices are served | robots.txt (relevant paths) | Terms on reuse / automation | Anti-bot observed | Unit price + pack size | Risk | Include? |
|---|---|---|---|---|---|---|---|---|
| **Mercadona** | Yes, the shop asks for a postcode and assigns a warehouse | Unofficial JSON API (`tienda.mercadona.es/api/...`) behind a JS single-page app; the HTML shell (2 KB) has no prices | `Disallow: /api`, `Disallow: /` (only `/`, `/product`, `/sitemap.xml` allowed) | Not readable: `info.mercadona.es` legal pages return 403 to automated clients | Akamai Bot Manager (`_abck`, `bm_sz` cookies); `info.mercadona.es` 403 | Yes in the app (bulk price per kg/l and size) | High | ❌ API explicitly disallowed |
| **Carrefour** | Yes, depends on postcode/store (`/supermercado/CambioCentro`) | HTML + internal JSON (`/cloud-api/...`) | Catalogue pages allowed; `/supermercado/ajax/*`, `/buscador/`, `/browse/*`, sort/filter params disallowed | Not readable: `/aviso-legal/mas-info` returns 403 | **Cloudflare challenge: 403 on `/supermercado` for an honest UA** | Yes (`€/kg`, `€/l`) | High | ❌ blocked |
| **Dia** | Yes; assortment adapts to postcode ("¿Sabes que podemos adaptar nuestro surtido a tu código postal?"), price default shown without one | Server-side rendered HTML with embedded JSON: `prices.price`, `prices.price_per_unit`, `prices.measure_unit` (e.g. `"price":2.99,"price_per_unit":9.97,"measure_unit":"KILO"`) | Category pages allowed; `/products/`, `*/search?*`, `*?filters=*`, `*?sort=*`, `*/pag-*` (beyond page 5) **and `/l/aviso-legal` itself** disallowed | Per search-engine snippet of `dia.es/l/aviso-legal`: "queda prohibido modificar, copiar, reproducir…" content for public or commercial purposes without written authorisation (page not fetched: disallowed by robots.txt) | Akamai Bot Manager cookies, but pages served (200) | **Yes** (price, price per unit, unit; pack size in the name, e.g. "300 g") | Medium-high | ⚠️ technically the best candidate; only with written permission |
| **Lidl** | No real grocery shop online: lidl.es sells non-food/bazaar; fresh categories are editorial, no grocery prices | HTML | Mostly allowed (`*search?q=*`, `*?offset=*`, `*sort=*` disallowed) | Clause 3: "Quedan expresamente prohibidas la reproducción, la distribución y la comunicación pública de la totalidad o parte de los contenidos de esta página web, con fines comerciales sin la autorización de LIDL" | Myra Cloud (served 200) | n/a for groceries | n/a | ❌ no data |
| **Aldi** | Partially: product sheets with prices "válidos para la península", no postcode, no online shop | HTML | Mostly allowed (`/*?*filters` disallowed) | Clause 3.4: "El uso de esta página web será siempre con fines privados … no podrá, de ningún modo explotarse, reproducirse, distribuirse, modificarse o usarse con fines comerciales"; clause 5.2: contents "no podrán ser descargados, copiados, reproducidos, distribuidos … sin el previo consentimiento por escrito de ALDI" | None observed (200) | Not confirmed | Medium | ❌ terms ("fines privados") + incomplete catalogue |
| **Eroski** | Unclear: delivery/pickup selector; Eroski has little presence in Málaga | HTML (prices not in the server-rendered home page) | `*/?zipCode`, `*/search/results/?q=`, `/*?filter=` disallowed | Clause 6: "no puede copiar, modificar, distribuir, transmitir, reproducir, publicar, ceder, vender … crear nuevos productos o servicios derivados de la información obtenida"; "Únicamente queda autorizada la visualización y carga para el uso personal y no comercial del usuario" | Google front end; captcha widgets present in the page | Not confirmed | High | ❌ terms explicitly forbid derived services |
| **Alcampo** | Unclear: "elegir tu tienda" requires a delivery location; full catalogue partly behind login | Ocado-style SPA with JSON state; prices empty in the server-rendered page | Catalogue allowed; `/basket`, `/delivery`, `/checkout`, `sortBy` disallowed | Clause 4.1: use only "para su exclusivo uso personal y sin ningún fin comercial, no pudiendo, en consecuencia, distribuir, modificar, transmitir, reenviar o usar en forma alguna dichos contenidos"; clause 6.5: "no puede copiar, … publicar, ceder, vender … crear nuevos productos o servicios derivados de la información obtenida" | CloudFront; captcha strings in page | Yes (unitPrice field) | High | ❌ terms explicitly forbid derived services |
| **Covirán** | No: catalogue ("1279 productos encontrados") without prices; no online shop found | HTML | `/api/` disallowed | Section 6: reproduction and distribution "expresamente prohibidas" without Covirán's authorisation | None observed | No prices | n/a | ❌ no data |
| **Supersol** | Could not verify | n/a | `www.supersol.es` failed: TLS certificate is for another host (`av2391873.avantys.com`) | n/a | n/a | n/a | n/a | ❌ no usable site (ownership/rebrand status unverified) |
| **El Corte Inglés Supermercado** | Probably (store/postcode based) | Unknown | **Even `robots.txt` returns 403** | Not readable (403) | **Akamai: 403 "Access Denied" for every request** | Unknown | High | ❌ blocked |

Terms quotes for Lidl, Aldi, Eroski, Alcampo and Covirán come from the pages listed in
[Terms](#terms); Mercadona, Carrefour and El Corte Inglés legal pages could not be read by an
automated client and must be read by a human (see [Open questions](#open-questions)).

## Recommendation

1. **Do not build daily scrapers for any chain in wave 1.** The two chains that matter most in
   Málaga by market share (Mercadona and Carrefour) are the ones most clearly closed: Mercadona
   disallows `/api` in robots.txt and Carrefour serves a Cloudflare challenge to an honest client.
   Getting past either would require disguising the client, which CLAUDE.md rule 6 forbids.
2. **Ship the fallback the spec already names: INE provincial CPI for Málaga** (official, CC BY 4.0,
   JSON API, monthly). It answers "how much has the shopping basket gone up in Málaga?" with
   authority, but **not** "which supermarket is cheapest" or shrinkflation (index, not prices).
3. **Ask for permission (tech lead, by email) from Dia first**, then Mercadona and Carrefour.
   Dia is the only chain whose public, robots-allowed category pages already carry price, price
   per unit and unit in machine-readable form, so with a written OK a polite once-a-day collector
   for ~20 SKUs would be technically simple. If permission arrives, reopen this report and record
   a Dia fixture; until then nothing from a retailer is stored in the repo.
4. **Optional complement**: MAPA's weekly origin/wholesale prices for 34 fresh products (XLSX),
   national only. Useful context ("tomato at origin vs. CPI"), not a basket.

### Fallback source: INE CPI, Málaga province

- **Endpoint**: `https://servicios.ine.es/wstempus/js/ES/DATOS_SERIE/{COD}?nult=13&tip=AM`
- **Type**: official API (open data), no key, JSON.
- **Since January 2026 the CPI uses ECOICOP v2 (base 2025 = 100)**. The old tables (e.g. 50918,
  ECOICOP v1, base 2021) stop at December 2025. Use the new tables:
  - Table **76141** – provincial indices, general and ECOICOP v2 groups.
  - Table **76142** – provincial indices of ECOICOP v2 **subgroups** (finest level per province).
- **Series for Málaga (province code 29)**:

  | COD | Name | Use |
  |---|---|---|
  | `IPC313868` | Málaga. Alimentos. Índice (subgroup 01.1) | Main "basket" line |
  | `IPC313867` | Málaga. Alimentos. Variación anual | Headline yearly change |
  | `IPC307316` | Málaga. Alimentos y bebidas no alcohólicas. Índice (group 01) | Secondary line |
  | `IPC307315` | Málaga. Alimentos y bebidas no alcohólicas. Variación anual | |
  | `IPC313872` | Málaga. Bebidas no alcohólicas. Índice (subgroup 01.2) | |
  | `IPC307312` | Málaga. Índice general. Índice | Comparison with overall inflation |

- **Granularity limit**: per province INE publishes groups and subgroups only; product-level
  indices (bread, milk, eggs, oil…) exist only nationally. So the fallback cannot show
  individual products for Málaga.
- **Frequency**: monthly, published mid-month for the previous month (latest value on
  2026-12-06: October 2026, `IPC313868` = 103.527). A daily collector would just re-read the
  same value; schedule it daily or weekly and de-duplicate by period.
- **Example response** (trimmed from the fixture):

  ```json
  {"COD":"IPC313868", "Nombre":"Málaga. Alimentos. Índice. ", "T3_Unidad":"Índice",
   "MetaData":[{"Id":30,"T3_Variable":"Provincias","Nombre":"Málaga","Codigo":"29"},
               {"Id":304105,"T3_Variable":"Subgrupos ECOICOP","Nombre":"Alimentos","Codigo":"01.1"},
               {"Id":83,"T3_Variable":"Índices y Tasas","Nombre":"Índice","Codigo":"0"}],
   "Data":[{"Fecha":"2026-10-01T00:00:00.000+02:00","T3_TipoDato":"Definitivo",
            "T3_Periodo":"M10","Anyo":2026,"Valor":103.527}]}
  ```

- **Mapping to `Observation`**:
  - `item_id`: the series code, e.g. `ine:IPC313868`.
  - `item_name`: `Nombre`, trimmed.
  - `category`: `cpi_food` (subgroup 01.1), `cpi_food_beverages` (group 01), `cpi_general`.
  - `price`: `Decimal(str(Valor))`. **This is an index, not euros**; `unit`: `index_2025=100`
    for indices and `percent` for rates. The spec lists units such as `EUR/kg`; whether an index
    is acceptable in `Observation.price`/`unit` is a contract question for the tech lead.
  - `observed_at`: first day of the period in Madrid time converted to UTC (`Fecha` carries the
    offset, e.g. `+02:00`), i.e. a month-start timestamp, not the publication time.
  - `location`: `None` (province-level); `extra`: `{"province_code": "29", "ecoicop": "01.1",
    "data_type": "Definitivo" | "Provisional", "period": "M10", "year": 2026}`.
- **Known issues**: the latest month may be `Provisional` and later revised; base and
  classification changed in 2026 (series codes changed), so a future base change will again
  break codes; `T3_Escala` is a blank string; the API can be slow (table 76142 is ~4 MB, so
  always request single series, never whole tables).

## Proposed fixed basket (20 products)

Meant to be comparable across chains if permission is obtained later. Each item is defined by a
**generic description + target pack size**; per chain we would pin one SKU (store brand where
possible) and always compare by **price per unit** (EUR/kg, EUR/l, EUR/dozen), storing pack size
so shrinkflation is visible (same price, smaller `pack_size`).

| # | item_id | Product (store brand) | Target pack | Unit for comparison |
|---|---|---|---|---|
| 1 | `milk_semi` | Semi-skimmed UHT milk | 1 l brick | EUR/l |
| 2 | `eggs_l` | Fresh eggs, size L | 12 units | EUR/dozen |
| 3 | `bread_loaf` | Sliced white sandwich bread | 450–500 g | EUR/kg |
| 4 | `rice_round` | Round rice | 1 kg | EUR/kg |
| 5 | `pasta_macaroni` | Macaroni (durum wheat) | 500 g | EUR/kg |
| 6 | `chickpeas_cooked` | Cooked chickpeas, glass jar | ~400 g net / 240–250 g drained | EUR/kg (drained) |
| 7 | `olive_oil_evoo` | Extra virgin olive oil | 1 l | EUR/l |
| 8 | `sunflower_oil` | Refined sunflower oil | 1 l | EUR/l |
| 9 | `sugar_white` | White sugar | 1 kg | EUR/kg |
| 10 | `flour_wheat` | Wheat flour | 1 kg | EUR/kg |
| 11 | `tomato_crushed` | Crushed tomato, tin | 400 g | EUR/kg |
| 12 | `tuna_oil` | Light tuna in sunflower oil | pack 3 × 80 g | EUR/kg (drained) |
| 13 | `chicken_breast` | Chicken breast fillets, tray | ~500 g | EUR/kg |
| 14 | `ham_cooked` | Cooked ham slices | 200–250 g | EUR/kg |
| 15 | `cheese_mild` | Semi-cured mixed cheese wedge | ~250 g | EUR/kg |
| 16 | `yogurt_plain` | Plain yoghurt | 4 × 125 g | EUR/kg |
| 17 | `coffee_ground` | Ground coffee, natural | 250 g | EUR/kg |
| 18 | `bananas` | Bananas (loose or tray) | per kg | EUR/kg |
| 19 | `potatoes` | Potatoes, bag | 3–5 kg | EUR/kg |
| 20 | `water_still` | Still mineral water | 1.5 l bottle (or 6 × 1.5 l) | EUR/l |

Notes: fresh produce (18, 19) is often sold by weight with prices that vary by store and are the
most likely to be missing online; packaged staples (1–17, 20) are the most comparable. Store
brands: Hacendado (Mercadona), Carrefour, Dia, Milbona/etc. (Lidl), Aldi brands, Eroski,
Auchan/Alcampo, Covirán. The same 20 `item_id`s can label the national INE subclasses (e.g.
milk, eggs, olive oil) if the project later shows national product-level CPI as context.

## Access

- **URL / endpoint**: none for retailers (see table). Fallback: `https://servicios.ine.es/wstempus/js/ES/DATOS_SERIE/{COD}`.
- **Type**: retailers: unofficial JSON APIs or HTML only, no official API or open data from any
  chain. Fallback: official API (open data).
- **Authentication**: retailers: none needed to browse, but several gate the catalogue behind
  postcode/store selection (Mercadona, Carrefour, Alcampo) and Alcampo partly behind login.
  INE: no key.
- **Format**: Dia embeds JSON in SSR HTML; Mercadona and Alcampo are JS apps fed by JSON
  APIs; INE returns JSON (also CSV/PC-Axis).
- **How to filter to Málaga**: retailers: postcode (e.g. 29001 for the city centre) or chosen
  store; Mercadona maps the postcode to a warehouse, Dia adapts assortment by postcode. INE: province code `29` (series codes
  above already fix it).

## Terms

- **License or terms of use**:
  - Lidl – <https://www.lidl.es/c/aviso-legal/s10075786> (version 2022-09-23), clause 3:
    "Quedan expresamente prohibidas la reproducción, la distribución y la comunicación pública de
    la totalidad o parte de los contenidos de esta página web, con fines comerciales sin la
    autorización de LIDL." No clause about robots or automated access.
  - Aldi – <https://www.aldi.es/nota-legal.html>, clause 3.4: "El uso de esta página web será
    siempre con fines privados" and it "no podrá, de ningún modo explotarse, reproducirse,
    distribuirse, modificarse o usarse con fines comerciales"; clause 5.2: "Los contenidos de
    estos Web Sites no podrán ser descargados, copiados, reproducidos, distribuidos … sin el
    previo consentimiento por escrito de ALDI". Clause 9: "los precios mostrados son válidos
    para la península (España)".
  - Eroski – <https://www.eroski.es/terminos-y-condiciones-de-uso/>, clause 6: "no puede copiar,
    modificar, distribuir, transmitir, reproducir, publicar, ceder, vender … crear nuevos
    productos o servicios derivados de la información obtenida" and "Únicamente queda autorizada
    la visualización y carga para el uso personal y no comercial del usuario"; clause 1:
    "Cualquier utilización distinta a la autorizada está expresamente prohibida."
  - Alcampo – <https://www.compraonline.alcampo.es/content/aviso-legal>, clause 4.1: "siempre
    que sea para su exclusivo uso personal y sin ningún fin comercial, no pudiendo, en
    consecuencia, distribuir, modificar, transmitir, reenviar o usar en forma alguna dichos
    contenidos"; clause 6.5 repeats the "crear nuevos productos o servicios derivados de la
    información obtenida" prohibition. Prices are listed among "contenidos de acceso público".
  - Covirán – <https://www.coviran.es/legal>, section 6: reproduction and distribution of content
    "expresamente prohibidas" without Covirán's authorisation.
  - Dia – <https://www.dia.es/l/aviso-legal> (not fetched: disallowed in robots.txt; text from a
    search-engine snippet, to be confirmed by a human): "Quedan reservados todos los derechos de
    Propiedad Intelectual e Industrial sobre los contenidos y/o servicios y, en particular, queda
    prohibido modificar, copiar, reproducir…".
  - Mercadona, Carrefour, El Corte Inglés: **legal pages returned 403** to automated clients;
    not verified.
  - Legal background (not legal advice): prices are facts, but EU/Spanish law protects
    databases against repeated, systematic extraction of even insubstantial parts
    (Directive 96/9/EC art. 7(5); Spanish LPI art. 133), and terms of use can bind as a contract
    where database rights do not apply (CJEU C-30/14 *Ryanair v PR Aviation*). Daily automated
    collection for a public comparison site is exactly the pattern those rules target.
  - **INE (fallback)**: statistical information is reusable under **CC BY 4.0**, with attribution
    ("Elaboración propia con datos extraídos del sitio web del INE: www.ine.es") and the date of
    last update; it must not suggest INE endorses the project. See
    <https://ine.es/dyngs/AYU/index.htm?cid=125>.
- **robots.txt**: fetched on 2026-12-06 for every chain; relevant rules are in the table.
  INE: `servicios.ine.es/robots.txt` is 404 (no rules); `www.ine.es/robots.txt` only disallows
  `/cgi-bin/`, `/buscar/` and test/admin paths.
- **Rate limits**: no chain publishes one. INE publishes none; be polite (single series per call,
  at most a few calls per day).
- **Required attribution**: INE as above.

## Data

- **Update frequency**: retailers: prices change daily/weekly (promotions). INE: monthly.
- **Available history**: retailers: none (current price only). INE: series start in 2002
  (ECOICOP v2 back-cast); `nult=N` returns the last N periods.
- **Useful fields** and mapping: see the fallback section. For Dia (if permission is given):
  `sku_id` → `item_id`, `display_name` → `item_name` (pack size is in the name, e.g. "300 g",
  so it has to be parsed), `prices.price` → `price` (EUR/unit), `prices.price_per_unit` +
  `prices.measure_unit` (`KILO`, `LITRO`…) → `extra.unit_price`, `prices.is_promo_price`,
  `prices.strikethrough_price` → `extra`.
- **Known issues**: retailer prices are postcode/store dependent and promotions change the
  shown price; INE is an index with monthly lag and provisional values.

## Other sources checked

| Source | What it offers | Usable? |
|---|---|---|
| OCU supermarket study (<https://www.ocu.org/consumo-familia/supermercados/informe/cadenas-mas-baratas>, 2026-09-25) | Yearly chain price index, 244-product basket, >101,000 prices; Málaga not broken out | No: HTML article, no dataset, no reuse licence; cite as context only |
| OCU price observatory (old page) | Quarterly 2018–2019, 8 cities, not Málaga | No |
| MAPA "Precios semanales origen – mayorista" (<https://www.mapa.gob.es/es/alimentacion/temas/observatorio-cadena>) | 34 fresh products, weekly XLSX, national | Optional context; licence not confirmed |
| Junta de Andalucía prices observatory | Regional observatory linked from MAPA | Not checked (open question) |
| datos.gob.es request "Precios diarios actualizados de los supermercados" | A citizen request (2023) assigned to the now-defunct Ministry of Consumer Affairs | No dataset published |
| Zenodo record 4675690 | One-off CSV of Dia prices (2021-04-09), CC BY 4.0 | Historical curiosity only |
| Academic work (e.g. UB bachelor thesis 2024 on a scraped CPI from Carrefour/Dia/Mercadona) | Methodology, not data | No |
| Commercial scrapers (Apify actors, etc.) | Scraped data resold | No: same legal problem, laundered |

## Verification

- Date: 2026-12-06. All requests with `curl -A "BoqueronIndex/0.1 (+https://github.com/devmcap/boqueron-index)"`,
  1–2 s between requests, one request per page:
  - `robots.txt` of `tienda.mercadona.es`, `www.mercadona.es`, `www.carrefour.es`, `www.dia.es`,
    `www.lidl.es`, `www.aldi.es`, `supermercado.eroski.es`, `www.compraonline.alcampo.es`,
    `www.coviran.es`, `www.supersol.es` (TLS failure), `www.elcorteingles.es` (403).
  - One GET of each home/supermarket page to record status and anti-bot headers
    (`server: cloudflare` + challenge page at Carrefour; `AkamaiGHost` 403 at El Corte Inglés;
    `_abck`/`bm_sz` cookies at Mercadona and Dia).
  - INE: `TABLAS_OPERACION/IPC` (to find the ECOICOP v2 provincial tables), then
    `DATOS_SERIE/IPC313868?nult=13&tip=AM` and `DATOS_SERIE/IPC307316?nult=13&tip=AM`.
- Fixtures (fallback, real responses, unmodified):
  - `src/boqueron/collectors/groceries/fixtures/ine_ipc313868_malaga_food_20261206.json`
  - `src/boqueron/collectors/groceries/fixtures/ine_ipc307316_malaga_food_bev_20261206.json`
- No retailer fixture was recorded, because no chain was marked feasible and allowed.

## Open questions

1. **Index in `Observation`**: the fallback yields an index (base 2025 = 100), not a price in
   euros. Is `unit="index_2025=100"` acceptable in the contract, or should CPI live under a
   different category/source_id (e.g. `cpi`)?
2. **Permission requests**: should the tech lead email Dia (and Mercadona/Carrefour) asking for
   written permission to read ~20 product prices once a day for a non-commercial public site?
   Dia is the only one where this would be technically simple and polite.
3. **Human review of terms**: Mercadona, Carrefour and El Corte Inglés legal pages returned 403
   to automated clients, and Dia's is disallowed in robots.txt. A human should read them in a
   browser and paste the relevant clauses into this report.
4. **Supersol**: the domain serves a certificate for another host; its current ownership and
   whether it still trades under that name in Málaga were not verified.
5. **Junta de Andalucía observatory**: may have regional consumer prices for fresh products;
   worth a follow-up research task.
