# The Boquerón Index — Especificación v0.1

> Borrador del 2026-12-06. Este documento es la fuente de verdad para los agentes: si algo no está aquí, se pregunta antes de inventarlo.

## 1. Qué es

The Boquerón Index (inspirado en el Big Mac Index de The Economist) es una web pública que recoge a diario precios reales de Málaga, guarda su histórico y lo enseña con mapas y gráficas para responder preguntas concretas:

- ¿Dónde reposto hoy más barato cerca de mí y cómo ha evolucionado el precio?
- ¿A qué horas me sale más barato poner la lavadora hoy y mañana?
- ¿Cuánto cuesta un piso turístico por barrio y cuántos hay?
- ¿Cuánto ha subido la cesta de la compra y en qué supermercado sale más barata?

No lleva IA dentro: la IA está en el proceso de desarrollo (ver §7).

## 2. Fuentes de datos

| Categoría | Fuente prevista | Frecuencia | Riesgo |
|---|---|---|---|
| Carburantes | API REST abierta del Ministerio (precios por estación, filtrable por provincia; Málaga = 29) | Cada 30–60 min | Bajo |
| Electricidad | API pública de Red Eléctrica (REData) para el PVPC por horas | Diaria (precio de mañana ~20:30) | Bajo |
| Vivienda / turístico | Dataset de Inside Airbnb para Málaga + datos abiertos (Ayuntamiento de Málaga, Junta de Andalucía, INE) | Trimestral / mensual | Medio (son instantáneas, no series diarias) |
| Supermercados | Webs y APIs no oficiales de las cadenas | Diaria | **Alto**: condiciones de uso, bloqueos y cambios de formato |

**Todas las fuentes se verifican en la semana 0** (URL, formato, licencia y límites) y el resultado se anota en `docs/sources/<fuente>.md`. Supermercados solo entra si el informe de viabilidad sale bien. Si no, se sustituye por una cesta más pequeña o por datos del IPC del INE para la provincia.

## 3. Arquitectura

```
src/boqueron/core/        Contrato compartido (§4)
src/boqueron/collectors/  Un subpaquete por fuente, todos con el mismo contrato
src/boqueron/pipeline/    Programación de ejecuciones, reintentos y carga en la base de datos
src/boqueron/api/         FastAPI: API pública de solo lectura (contrato en docs/api/openapi.yaml)
web/                      Next.js: mapas, gráficas y páginas por categoría
db/migrations/            Esquema SQL numerado
infra/                    docker-compose para local; despliegue en GCP
docs/                     Esta especificación, contrato de la API, decisiones (ADRs) y fichas de fuentes
```

- **Base de datos**: PostgreSQL con PostGIS (mapas de gasolineras y barrios).
- **Programación**: en local, un scheduler en un contenedor. En producción, Cloud Run Jobs + Cloud Scheduler (aprovecha tu experiencia con GCP).
- **Datos en bruto**: cada respuesta original se guarda (en disco local o Cloud Storage) antes de parsear, para poder reprocesar si cambia el parser.

## 4. Contrato de los collectors

Es la pieza que permite que varios agentes trabajen en paralelo sin pisarse. Cada collector implementa:

```python
class Collector(Protocol):
    source_id: str  # "carburantes", "pvpc", ...

    def fetch(self) -> RawSnapshot: ...  # descarga y devuelve la respuesta original
    def parse(self, raw: RawSnapshot) -> list[Observation]: ...
```

```python
@dataclass
class Observation:
    source_id: str
    item_id: str  # id estable: estación, hora, anuncio, producto
    item_name: str
    category: str  # "gasolina95", "diesel", "kwh", "noche_turistico", ...
    price: Decimal
    unit: str  # "EUR/l", "EUR/kWh", "EUR/noche", "EUR/kg"
    observed_at: datetime  # UTC
    location: Point | None
    extra: dict  # campos propios de la fuente
```

Reglas:
- `parse` es una función pura: se testea con **respuestas grabadas** en `collectors/<fuente>/fixtures/`, sin red.
- Ningún collector escribe en la base de datos. Eso lo hace solo `pipeline/`.

## 5. Modelo de datos (mínimo)

- `sources`: fuente, URL, licencia y última ejecución correcta.
- `items`: lo que tiene precio (estación, producto, anuncio, hora), con su ubicación.
- `observations`: `(item_id, category, price, unit, observed_at)`. Es la serie temporal.
- `runs`: cada ejecución con su estado, duración, número de registros y error.

## 6. Funcionalidades de la web (por prioridad)

1. **Portada**: resumen del día ("gasolina 95 en Málaga: X €/l, −2 % en la semana"; "hora más barata de la luz hoy: 14:00").
2. **Carburantes**: mapa de gasolineras con precio, filtro por combustible y la más barata cerca de mí, más un histórico por estación.
3. **Luz**: curva de precios de hoy y mañana con las horas baratas resaltadas, y la evolución mensual.
4. **Vivienda**: mapa por barrios de pisos turísticos (número y precio medio) y su evolución entre instantáneas.
5. **Supermercados** (si es viable): evolución de una cesta fija, comparativa entre cadenas y detección de "reduflación" (mismo precio, menos cantidad).
6. **API pública** documentada y descarga de datos en CSV.

## 7. Cómo se construye: orquestación de agentes

**Tu papel es de tech lead**: escribes la especificación y los contratos, repartes tareas, revisas cada PR e integras.

**Reglas para los agentes** (irán en `CLAUDE.md`):
- Una tarea = una rama = un worktree = una PR pequeña.
- No se toca nada fuera del directorio asignado sin preguntar.
- Toda PR lleva tests que pasan en CI y explica qué se ha decidido y por qué.
- Si la especificación no cubre algo, se para y se pregunta.

### Oleadas de trabajo

**Semana 0–1 · Cimientos** (tú, con ayuda de un agente)
- Esqueleto del monorepo, CI, docker-compose, `CLAUDE.md`.
- Contrato de collectors (§4), esquema de base de datos (§5) y contrato OpenAPI de la API.
- En paralelo, investigación de cada fuente (un agente por fuente) → `docs/sources/*.md`.

**Semana 1–2 · Primera oleada en paralelo** (6 agentes, uno por worktree)
1. Collector de carburantes
2. Collector de PVPC (luz)
3. Collector de vivienda (carga de las instantáneas)
4. Collector de supermercados, o su alternativa si no es viable
5. API FastAPI con los endpoints del contrato
6. Web Next.js con datos simulados a partir del contrato OpenAPI

**Semana 2–3 · Segunda oleada**
- Pipeline: scheduler, reintentos, registro de `runs` y alertas si una fuente falla.
- Analítica: variaciones, mínimos y máximos, detección de reduflación.
- Páginas de la web conectadas a la API real: mapa, curvas y portada.
- Un agente revisor que repasa cada PR antes de tu revisión.

**Semana 4 · Producción y portfolio**
- Despliegue en GCP, dominio y monitorización básica.
- README con capturas, decisiones de arquitectura y la sección "Cómo lo construí con agentes".
- Artículo técnico.

## 8. Fuera de alcance (v1)

Cuentas de usuario, notificaciones, apps móviles, provincias distintas de Málaga y predicciones de precios.

## 9. Preguntas abiertas

- ¿Qué productos forman la cesta fija de supermercado? (Propuesta: unos 20 básicos con marca blanca.)
- ¿Dominio y nombre del proyecto?
- ¿Repositorio público desde el primer día? (Recomendado: sí; el historial de PRs es parte del portfolio.)
