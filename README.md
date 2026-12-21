# Agentic Customer Support Command Center

Tool-using support agents with planning, policy checks, human approval, audit trails, and safe execution.

This portfolio project is a runnable local implementation plus production architecture for both AWS and Azure. It demonstrates FastAPI, Next.js, LangGraph-style state machines, tool calling, human approval, audit, policy engines, event workflows. The local adapter is deterministic so reviewers can run it without paid cloud or model credentials; the documented provider boundaries show how production managed AI services replace it.

## What this does

- Solves a recognizable enterprise problem in **Agentic AI and human-in-the-loop automation**.
- Includes backend, frontend, tests, containers, CI, Kubernetes, Terraform, dual-cloud architecture, security, observability, SLOs, and runbooks.
- Provides design trade-offs and failure scenarios for system-design interviews.
- Separates domain logic from cloud/model adapters, enabling local tests and provider portability.

## Architecture

```text
Browser / Next.js dashboard
           |
           v
FastAPI API (auth, validation, request IDs, rate boundary)
           |
           v
Domain service / workflow state machine
     |             |              |
managed AI     durable data    queue/event bus
     |             |              |
object store   search/database   async workers
           |
metrics, logs, traces, audit, alerts
```

### AWS mapping

Bedrock, ECS Fargate, Step Functions, EventBridge, SQS, DynamoDB, KMS, CloudWatch.

### Azure mapping

Azure OpenAI, Container Apps, Durable Functions, Service Bus, Cosmos DB, Key Vault, Azure Monitor.

See [architecture](docs/ARCHITECTURE.md), [API](docs/API.md), [security](docs/SECURITY.md), [operations](docs/OPERATIONS.md), and [interview guide](docs/INTERVIEW_GUIDE.md).

## Repository layout

```text
backend/                 FastAPI application and pytest suite
frontend/                Next.js/React operations dashboard
infra/aws/               AWS Terraform foundation
infra/azure/             Azure Terraform foundation
k8s/                     Cloud-neutral Kubernetes baseline
docs/                    Architecture, API, security, operations, interview notes
scripts/                 Smoke test
.github/workflows/       CI pipeline
docker-compose.yml       Local full-stack runtime
```

## Quick start

Prerequisites: Python 3.12+, Node.js 20+, Docker/Compose for the container path.

```bash
cp .env.example .env
make install
make test
make dev-backend
```

In another terminal:

```bash
make dev-frontend
```

Open <http://localhost:3000>. API docs are at <http://localhost:8000/docs>.

Container path:

```bash
docker compose up --build
python scripts/smoke_test.py
```

## Production capabilities

### Security

- Workload identity/managed identity instead of static cloud keys.
- OAuth2/OIDC at ingress, tenant/resource authorization in domain services.
- TLS, private networking, KMS/Key Vault encryption, secret rotation, audit logs.
- Input/body limits, file/content validation, rate/concurrency controls, dependency allow-lists.
- Model prompt/output protections and human approval for consequential actions.

### Reliability

- Multi-zone stateless API deployment and durable managed state.
- Idempotency, bounded retries with jitter, timeouts, dead-letter handling, replay and reconciliation.
- Readiness distinct from liveness, graceful shutdown, deployment canaries and rollback.
- Backup/PITR and restore tests; RTO/RPO documented per production environment.

### Observability

- Structured request and domain-event logs with correlation IDs.
- OpenTelemetry-ready traces across API, model, search, queue, and database calls.
- RED metrics plus domain quality signals, queue age, model latency/cost, and safety failures.
- SLO burn-rate alerts and runbooks for high latency, dependency failure, backlog, and bad release.

## Local API example

```bash
curl -sS http://localhost:8000/v1/cases \
  -H 'content-type: application/json' \
  -H 'x-api-key: local-development-key' \
  --data '{"customer_id":"cust-42","subject":"Refund delayed","description":"Refund has not arrived after 10 days","priority":"high"}' | jq .
```

## Testing

```bash
make lint
make test
make frontend-check
```

The suite covers health, validation, domain happy paths, and project-specific safety/correctness invariants. Production expansion should add real service integration tests, contract tests, adversarial AI evaluations, load tests, and restore/game-day tests.

## Deployment workflow

1. CI formats, lints, tests, scans dependencies/IaC, and builds immutable images.
2. Artifact is signed and pushed to ECR or ACR.
3. Terraform plan is reviewed with special attention to IAM, replacement, networking, keys, and data.
4. Database/index/schema changes are applied with expand-contract compatibility.
5. API/worker is deployed to a small canary.
6. Synthetic, domain-quality, latency, error, and cost signals gate promotion.
7. Roll back code/traffic or execute forward-fix; data side effects are reconciled explicitly.

## Resume bullets

- Built **Agentic Customer Support Command Center**, a production-oriented full-stack Agentic AI and human-in-the-loop automation platform using Python/FastAPI, Next.js, containers, event-driven processing, and dual AWS/Azure infrastructure.
- Designed secure multi-tenant AI workflows with workload identity, encrypted data, auditability, idempotency, human safeguards, OpenTelemetry, SLOs, and failure recovery.
- Implemented automated tests, CI/CD, Terraform, Kubernetes manifests, cloud service adapters, operational runbooks, and architecture trade-off documentation.

Quantify these bullets after running realistic tests: requests/events per second, p95 latency, retrieval/model quality, false-positive rate, backlog recovery time, infrastructure cost, or deployment lead time.

## Interview demonstration

Start locally and show one end-to-end workflow. Then explain the domain invariant, why the deterministic adapter exists, how AWS and Azure implementations differ, the primary bottleneck, one security boundary, a failure injection, the SLO, and how you restore state. Avoid claiming managed services guarantee application correctness.

## License

MIT for portfolio use. Replace the sample license and dependency policy if used commercially.

## Detailed step-by-step run paths

For a first run, use the complete [Getting Started guide](docs/GETTING_STARTED.md). It includes prerequisites, environment setup, native development, an exact API walkthrough, smoke testing, Docker Compose, shutdown and reset instructions.

### Fast native path

```bash
cd "/Users/dipeshpal/My Files/B-Drive/Career/Job/PYPROJ/PycharmProjects/Job/Projects/AI/agentic-support-command-center"
cp .env.example .env
make install
make test
make lint
make frontend-check
```

Start `make dev-backend` and `make dev-frontend` in separate terminals, then open <http://localhost:3000> and <http://localhost:8000/docs>. Run `.venv/bin/python scripts/smoke_test.py` with the backend active.

### Reproducible container path

```bash
docker compose config
docker compose up --build
```

Verify `/health/live`, `/health/ready`, the UI and the primary workflow. Stop with `docker compose down`. Local data is in memory and resets when the backend restarts.

### Verified product workflow

The demonstration will create a support case, plan and run an agent workflow, pause a refund action for approval, and record the supervisor decision. The run pauses in `awaiting_approval`; approval moves the case to `resolved` and adds a human-decision audit event.

## Complete engineering handbook

| Guide | What it teaches |
|---|---|
| [Getting Started](docs/GETTING_STARTED.md) | Exact native and Docker setup with verified API commands |
| [Architecture](docs/ARCHITECTURE.md) | Components, data flow, cloud mapping, scaling and design trade-offs |
| [API](docs/API.md) | Contracts, authentication, errors and endpoint behavior |
| [Development Guide](docs/DEVELOPMENT_GUIDE.md) | Code tour, feature workflow, adapters, async design and Git discipline |
| [Testing and AI Evaluation](docs/TESTING_AND_EVALUATION.md) | Test pyramid, quality metrics, adversarial tests, load tests and release evidence |
| [Security](docs/SECURITY.md) | Threats, controls, privacy, identity and secrets |
| [Production Readiness](docs/PRODUCTION_READINESS.md) | Reliability, governance, observability, cost and launch checklists |
| [AWS and Azure Deployment](docs/DEPLOYMENT_GUIDE.md) | Image, Terraform, managed services, Kubernetes, verification and rollback |
| [Operations](docs/OPERATIONS.md) | SLOs, alerts and incident response |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Local, API, frontend, Docker, Kubernetes and cloud diagnosis |
| [Interview Demo](docs/DEMO_GUIDE.md) | A timed demonstration narrative and defensible resume positioning |
| [Interview Guide](docs/INTERVIEW_GUIDE.md) | Questions, trade-offs and deeper discussion prompts |

## Production boundary

The checked-in application is fully runnable for local demonstration and automated testing. Before production, replace in-memory persistence and deterministic AI behavior, implement OIDC/RBAC, managed secrets, private networking, queues, durable databases/search, migrations, rate limits, full telemetry, evaluation gates and disaster-recovery procedures. The deployment and readiness guides provide the ordered path and review checkpoints.

## Advanced deep-dive library
- [System Design Deep Dive](docs/SYSTEM_DESIGN_DEEP_DIVE.md)
- [Api Cookbook](docs/API_COOKBOOK.md)
- [Data And Storage](docs/DATA_AND_STORAGE.md)
- [Ai Ml Engineering](docs/AI_ML_ENGINEERING.md)
- [Observability Runbook](docs/OBSERVABILITY_RUNBOOK.md)
- [Security Threat Model](docs/SECURITY_THREAT_MODEL.md)
- [Performance Capacity Cost](docs/PERFORMANCE_CAPACITY_COST.md)
- [Implementation Roadmap](docs/IMPLEMENTATION_ROADMAP.md)
- [Command Reference](docs/COMMAND_REFERENCE.md)
- [Interview Question Bank](docs/INTERVIEW_QUESTION_BANK.md)

## Architecture diagrams

The diagrams below are high-resolution PNG assets suitable for GitHub, presentations and interview walkthroughs.

### System architecture

![Agentic Support Command Center system architecture](docs/diagrams/system-architecture.png)

### End-to-end request and data flow

![Agentic Support Command Center request and data flow](docs/diagrams/request-data-flow.png)

### AWS and Azure deployment topology

![Agentic Support Command Center AWS and Azure deployment topology](docs/diagrams/aws-azure-deployment.png)
