# The Boquerón Index — Rules for agents

Read `docs/spec.md` before starting any task. It is the source of truth: if something is not covered there, stop and ask instead of inventing it.

## Language

**Everything in this repository is written in English**: code, identifiers, comments, docstrings, error and log messages, tests, documentation, commit messages, branch names and PR descriptions. No exceptions.

## Roles

- **Tech lead (human)**: writes the spec and the contracts, assigns tasks, reviews and merges every PR.
- **Agents**: implement one specific task, with tests, within that task's boundaries.

## Working rules

1. **One task = one branch = one worktree = one small PR.** Branch names: `feat/<area>-<description>`, `fix/...` or `docs/...`.
2. **Stay in your directory.** Each task states which folders it may touch. If you need to change anything else, stop and ask.
3. **Contracts cannot change without approval**:
   - `src/boqueron/core/models.py` (collector contract)
   - `db/migrations/` (published migrations are never edited; changes go in a new migration)
   - `docs/api/openapi.yaml` (contract between the API and the website)
4. **Every PR includes tests and passes CI.** Its description explains what was done, what was decided and why, and what is left.
5. **No network in tests.** Parsers are tested with recorded responses in `src/boqueron/collectors/<source_id>/fixtures/`.
6. **Respect data sources.** Check their terms of use and robots.txt, identify the client with an honest User-Agent, rate-limit requests and always prefer official APIs or open data.
7. **No secrets in the repo.** Keys go in environment variables; document the required ones in `.env.example`.

## Commands

```bash
uv sync                                            # install dependencies
uv run python -m pytest                            # tests (on Windows, Smart App Control blocks pytest.exe)
uv run ruff check . && uv run ruff format .        # lint and format
docker compose -f infra/docker-compose.yml up -d   # local database (PostGIS)
```

## Layout

```
src/boqueron/core/          Shared contract (Observation, RawSnapshot, Collector)
src/boqueron/collectors/    One subpackage per source: <source_id>/{collector.py, fixtures/}
src/boqueron/pipeline/      Scheduling, retries and loading into the database
src/boqueron/api/           FastAPI, implements docs/api/openapi.yaml
web/                        Next.js
db/migrations/              Numbered SQL, applied in order
docs/                       Spec, API contract, source reports and ADRs
```

## Conventions

- Python 3.14, type hints on all public code.
- Prices are always `Decimal`; datetimes are always timezone-aware UTC.
- Relevant architecture decisions are recorded as ADRs in `docs/adr/NNN-title.md`.
