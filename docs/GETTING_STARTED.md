# Getting Started: Agentic Support Command Center

This guide takes a new developer from an empty terminal to a verified full-stack demonstration. Complete the native path first because it gives the fastest debugging loop; use Docker afterward to prove container reproducibility.

## 1. Understand what you will run

The local system demonstrates create a support case, plan and run an agent workflow, pause a refund action for approval, and record the supervisor decision. It contains two processes: a FastAPI backend on port `8000` and a Next.js frontend on port `3000`. The local domain service keeps data in process memory, so restarting the backend clears demo data. That behavior is intentional for a credential-free portfolio run and must be replaced by managed persistence before production.

## 2. Install prerequisites

Required tools:

- Python 3.12 or newer: `python3 --version`
- Node.js 20 or newer: `node --version`
- npm: `npm --version`
- Git: `git --version`
- `curl`; `jq` is strongly recommended for readable responses
- Docker Desktop or Docker Engine with Compose for the container path
- GNU Make for convenience; every Make target is also explained as a direct command

On macOS, Homebrew examples are `brew install python@3.12 node jq` and Docker Desktop. On Ubuntu/WSL, install Python, `python3-venv`, Node 20+, `jq`, `make`, and Docker from trusted vendor repositories. Confirm Docker with `docker version` and `docker compose version`.

## 3. Enter the repository safely

The parent path contains spaces, so quote it:

```bash
cd "/Users/dipeshpal/My Files/B-Drive/Career/Job/PYPROJ/PycharmProjects/Job/Projects/AI/agentic-support-command-center"
pwd
```

Never run cleanup commands until `pwd` shows this project directory.

## 4. Configure local environment

```bash
cp .env.example .env
sed -n '1,120p' .env
```

The sample config defines `ENVIRONMENT`, `API_KEY`, `ALLOWED_ORIGINS`, `LOG_LEVEL`, and `NEXT_PUBLIC_API_URL`. The key is deliberately public only for local development. Generate and inject a secret through AWS Secrets Manager or Azure Key Vault in a deployed environment. Do not commit `.env`.

If ports 8000 or 3000 are occupied, inspect them with `lsof -nP -iTCP:8000 -sTCP:LISTEN` and `lsof -nP -iTCP:3000 -sTCP:LISTEN`. Stop the known process or deliberately change both server and client configuration.

## 5. Install dependencies

Convenience path:

```bash
make install
```

Equivalent explicit commands:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip
.venv/bin/pip install -e 'backend[dev]'
cd frontend
npm ci
cd ..
```

`npm ci` uses the committed lockfile and is preferred in CI and reproducible setups. The Makefile uses `npm install` to accommodate ordinary local dependency changes.

## 6. Run quality gates before starting

```bash
make test
make lint
make frontend-check
```

These execute pytest, Ruff lint/format checks, TypeScript checking, and a production Next.js build. Fix failures before treating a runtime problem as an application defect.

## 7. Start the backend

In terminal one:

```bash
make dev-backend
```

Wait for Uvicorn to report `http://127.0.0.1:8000`. Verify both probes:

```bash
curl --fail --silent http://localhost:8000/health/live | jq .
curl --fail --silent http://localhost:8000/health/ready | jq .
```

Open <http://localhost:8000/docs> and inspect the generated OpenAPI contract. `/health/*` is intentionally public; `/v1/*` requires `x-api-key`.

## 8. Start the frontend

In terminal two, from the project root:

```bash
make dev-frontend
```

Open <http://localhost:3000>. Keep the backend terminal visible while using the interface so request IDs and failures are easy to correlate.

## 9. Exercise the primary API workflow

In terminal three:

```bash
CASE_ID=$(curl -sS -X POST http://localhost:8000/v1/cases \
  -H 'content-type: application/json' \
  -H 'x-api-key: local-development-key' \
  -d '{"customer_id":"customer-101","subject":"Refund delayed","description":"Please refund the order","priority":"high"}' | tee /tmp/support-case.json | jq -r '.case_id')

curl -sS -X POST "http://localhost:8000/v1/cases/${CASE_ID}/run" \
  -H 'x-api-key: local-development-key' | jq .

curl -sS -X POST "http://localhost:8000/v1/cases/${CASE_ID}/approval" \
  -H 'content-type: application/json' \
  -H 'x-api-key: local-development-key' \
  -d '{"approved":true,"actor":"interview-supervisor"}' | jq .
```

Expected result: The run pauses in `awaiting_approval`; approval moves the case to `resolved` and adds a human-decision audit event. A `401` response normally means the key header is absent or different from the backend setting. A `422` response means Pydantic rejected the JSON; its response identifies the exact field.

## 10. Run the automated smoke test

With the backend running:

```bash
.venv/bin/python scripts/smoke_test.py
```

The smoke test validates live API wiring, while pytest validates isolated behavior. Both are useful: unit/API tests fail quickly, and a smoke test catches process, port, and configuration mistakes.

## 11. Run the complete stack with Docker

Stop native processes with `Ctrl-C`, then run:

```bash
docker compose config
docker compose build --pull
docker compose up
```

Wait until the backend is healthy and the frontend starts. In another terminal run `docker compose ps`, `docker compose logs --tail=100 backend`, and the smoke test. To run detached, use `docker compose up -d --build`; follow logs with `docker compose logs -f`.

Stop without deleting images:

```bash
docker compose down
```

## 12. Reset and repeat

The demo state is in memory, so restarting the backend resets it. Remove only generated local artifacts you understand, such as `.next` or Python caches; do not use broad recursive deletion. Reinstall with the locked dependency files if behavior becomes inconsistent.

## 13. Next reading order

Read `ARCHITECTURE.md`, `API.md`, `DEVELOPMENT_GUIDE.md`, `TESTING_AND_EVALUATION.md`, `SECURITY.md`, `PRODUCTION_READINESS.md`, `DEPLOYMENT_GUIDE.md`, `OPERATIONS.md`, `TROUBLESHOOTING.md`, and finally `DEMO_GUIDE.md` plus `INTERVIEW_GUIDE.md`.
