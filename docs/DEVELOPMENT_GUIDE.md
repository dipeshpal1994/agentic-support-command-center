# Development Guide: Agentic Support Command Center

## Codebase tour

`backend/app/main.py` owns HTTP concerns: middleware, authentication boundary, routes and status codes. `models.py` defines validated contracts, `services.py` holds domain behavior, and `config.py` loads environment settings. Tests use FastAPI's in-process client. The frontend App Router lives under `frontend/src/app`; infrastructure and operational material are deliberately separated from application code.

Follow a request in this order: browser or curl → FastAPI middleware → Pydantic input model → route → domain service → response model/JSON. For this product the core path is to create a support case, plan and run an agent workflow, pause a refund action for approval, and record the supervisor decision.

## Daily developer loop

```bash
source .venv/bin/activate
ruff check backend
ruff format --check backend
pytest backend/tests -q
cd frontend && npm run typecheck && npm run build && cd ..
```

During active work use `uvicorn app.main:app --reload --port 8000` from `backend` and `npm run dev` from `frontend`. Before a commit, run the full non-watch quality gates. Never accept a passing UI as a substitute for tests.

## Add a backend capability step by step

1. Write the use case and acceptance examples in plain language.
2. Add or extend a Pydantic request model with bounds, enums and descriptions.
3. Write failing happy-path, validation, authentication and not-found tests.
4. Implement domain behavior in `services.py`, keeping framework objects out of it.
5. Add the smallest route in `main.py`; choose intentional status codes.
6. Return stable public fields rather than internal storage structures.
7. Add structured logs without customer payloads or credentials.
8. Update `API.md`, OpenAPI examples and the smoke test.
9. Run lint, unit/API tests and a container smoke test.

The next valuable extension is to add durable workflow persistence, a typed tool registry, policy engine, idempotency keys, semantic case memory and offline agent evaluation. Define Python protocols for providers so tests can supply fakes and production can inject AWS or Azure implementations.

## Provider adapter pattern

```python
from typing import Protocol

class Provider(Protocol):
    async def execute(self, tenant_id: str, payload: dict) -> dict: ...

class LocalProvider:
    async def execute(self, tenant_id: str, payload: dict) -> dict:
        return {"tenant_id": tenant_id, "result": "deterministic-demo"}
```

Keep credentials, retries, SDK clients, token accounting and provider errors inside adapters. Keep business policy and state transitions in the domain service. Map provider failures to a small public error vocabulary and retain the original exception only in protected telemetry.

## Frontend workflow

Create typed request/response interfaces, isolate API calls in a small client module when the UI grows, represent loading/empty/success/error states explicitly, and never embed a privileged secret in browser code. `NEXT_PUBLIC_*` variables are shipped to the browser and therefore are not secret. For production, authenticate users using OIDC and let the backend authorize each action.

Check accessibility with keyboard navigation, visible labels, focus states and readable error messages. Test narrow and wide viewports. Treat server output as untrusted text; do not render model-generated HTML directly.

## Data and schema evolution

The demo store is in memory. A production store needs migrations, unique constraints, indexes, timestamps, tenant keys, optimistic concurrency and deletion/retention workflows. Use an outbox or transactional event pattern where a database write and published event must agree. Version event schemas and tolerate additive fields.

## Async and idempotency

Move slow work to a queue. The synchronous request should validate, create a job, return `202`, and let a worker claim work with bounded retries. Require an idempotency key for retried mutations, store its result, and make consumers deduplicate event IDs. Send poison messages to a dead-letter queue with an operator replay procedure.

## Git and review discipline

Use a focused branch, small commits and a pull request that explains problem, design, tests, security impact, observability, rollout and rollback. Avoid committing `.env`, generated builds, caches, cloud state or customer samples. Review dependency and lockfile changes. A model or prompt change is a behavior change and needs evaluation evidence.

## Definition of done

A feature is done only when contracts are validated, behavior is tested, failure handling is bounded, logs/metrics support diagnosis, authorization and data classification are considered, documentation is current, container builds succeed, and a rollback path exists.
