# The Boquerón Index — Reglas para agentes

Lee `docs/spec.md` antes de empezar cualquier tarea. Es la fuente de verdad: si algo no está ahí, para y pregunta en lugar de inventarlo.

## Roles

- **Tech lead (humano)**: escribe la especificación y los contratos, reparte tareas, revisa y fusiona cada PR.
- **Agentes**: implementan una tarea concreta, con tests, dentro de los límites de esa tarea.

## Reglas de trabajo

1. **Una tarea = una rama = un worktree = una PR pequeña.** Rama: `feat/<area>-<descripcion>`, `fix/...` o `docs/...`.
2. **Quédate en tu directorio.** Cada tarea indica qué carpetas puede tocar. Si necesitas cambiar algo fuera, para y pregunta.
3. **Los contratos son intocables sin aprobación**:
   - `src/boqueron/core/models.py` (contrato de collectors)
   - `db/migrations/` (las migraciones publicadas no se editan; los cambios van en una migración nueva)
   - `docs/api/openapi.yaml` (contrato entre API y web)
4. **Toda PR lleva tests y pasa la CI.** En la descripción explica qué has hecho, qué has decidido y por qué, y qué queda pendiente.
5. **Sin red en los tests.** Los parsers se testean con respuestas grabadas en `src/boqueron/collectors/<fuente>/fixtures/`.
6. **Respeta las fuentes de datos.** Revisa sus condiciones de uso y su robots.txt, identifica el cliente con un User-Agent honesto, limita la frecuencia de peticiones y prefiere siempre APIs oficiales o datos abiertos.
7. **Nada de secretos en el repo.** Las claves van en variables de entorno; documenta las necesarias en `.env.example`.

## Comandos

```bash
uv sync                                         # instalar dependencias
uv run python -m pytest                         # tests (en Windows, Smart App Control bloquea pytest.exe)
uv run ruff check . && uv run ruff format .     # lint y formato
docker compose -f infra/docker-compose.yml up -d   # base de datos local (PostGIS)
```

## Estructura

```
src/boqueron/core/          Contrato compartido (Observation, RawSnapshot, Collector)
src/boqueron/collectors/    Un subpaquete por fuente: <fuente>/{collector.py, fixtures/}
src/boqueron/pipeline/      Programación, reintentos y carga en la base de datos
src/boqueron/api/           FastAPI, implementa docs/api/openapi.yaml
web/                        Next.js
db/migrations/              SQL numerado, se aplica en orden
docs/                       Especificación, contrato de la API, fichas de fuentes y ADRs
```

## Convenciones

- Python 3.14, tipado en todo el código público.
- Precios siempre como `Decimal`; fechas siempre en UTC con zona horaria.
- Código e identificadores en inglés; documentación y comentarios en español.
- Las decisiones de arquitectura relevantes se registran como ADR en `docs/adr/NNN-titulo.md`.
