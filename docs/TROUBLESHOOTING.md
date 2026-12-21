# Troubleshooting Guide: Agentic Support Command Center

## Diagnose systematically

Start with the smallest boundary: prerequisites → configuration → backend process → health probes → authenticated API → domain workflow → frontend → container/network → cloud dependency. Capture the exact command, status, request ID, timestamp and relevant sanitized log lines.

## Installation failures

Check versions with `python3 --version`, `node --version`, `npm --version` and `docker compose version`. Recreate a virtual environment only after confirming you are in this project. If editable installation fails, run `.venv/bin/pip install -e 'backend[dev]' -v` and inspect the first real error. If npm state differs from CI, use `npm ci`; do not casually delete the lockfile.

## Backend does not start

Run from the expected directory using `cd backend && ../.venv/bin/uvicorn app.main:app --reload --port 8000`. `ModuleNotFoundError: app` usually means the working directory or installation is wrong. Check port ownership with `lsof -nP -iTCP:8000 -sTCP:LISTEN`. Validate `.env` names and avoid shell tracing around secrets.

## Health or API failures

```bash
curl -v http://localhost:8000/health/live
curl -v http://localhost:8000/health/ready
curl -v -H 'x-api-key: local-development-key' http://localhost:8000/docs
```

- connection refused: process/port/listener problem;
- 401: missing or mismatched API key;
- 404: wrong route or prefix;
- 422: JSON failed Pydantic validation—read `detail`;
- 429: respect retry guidance and reduce rate;
- 5xx: correlate request ID with backend logs and dependency telemetry.

For the complete domain call, copy the verified examples from `GETTING_STARTED.md`. Expected success is: The run pauses in `awaiting_approval`; approval moves the case to `resolved` and adds a human-decision audit event.

## Frontend problems

Confirm `NEXT_PUBLIC_API_URL=http://localhost:8000`, then run `cd frontend && npm run typecheck && npm run build`. Browser network tools reveal CORS, URL, status and mixed-content errors. CORS requires the browser origin to exactly match `ALLOWED_ORIGINS`. A public frontend environment variable is visible to users and cannot contain a secret.

If server-side build succeeds but browser calls fail, distinguish build-time and runtime configuration. In production, prefer a same-origin backend-for-frontend or controlled runtime configuration rather than rebuilding accidentally against localhost.

## Docker problems

Run `docker compose config`, `docker compose ps`, `docker compose logs --tail=200 backend` and `docker compose logs --tail=200 frontend`. Host `localhost` and container `localhost` are different network namespaces. The browser must reach a host/public URL; one container reaches another by Compose service name. Check health status before debugging the dependent frontend.

Inspect resource exhaustion with `docker stats` and disk use with `docker system df`. Avoid indiscriminate prune commands on shared machines.

## Domain-specific failures

Important failure classes are cyclic plans, duplicate tool execution, prompt injection, excessive autonomy, approval bypass, non-idempotent actions and lost workflow state. Reproduce with a minimal synthetic input, identify whether failure is validation, policy, provider, persistence or quality, and preserve version metadata. Do not “fix” a quality regression by silently weakening a security or approval control.

## Kubernetes problems

```bash
kubectl -n <namespace> get deploy,pods,svc
kubectl -n <namespace> describe pod <pod>
kubectl -n <namespace> logs <pod> --all-containers --tail=200
kubectl -n <namespace> logs <pod> --previous --all-containers
kubectl -n <namespace> get events --sort-by=.metadata.creationTimestamp
kubectl -n <namespace> rollout status deployment/<name>
```

`ImagePullBackOff` points to image name/registry identity; `CrashLoopBackOff` needs current and previous logs; pending pods often indicate resources, policy, scheduling or volumes; failed readiness with healthy liveness indicates dependency/configuration trouble.

## Cloud-provider failures

Confirm caller identity, region/subscription, resource name, private DNS, route/security rules, workload identity, quota, model deployment availability and secrets access. Distinguish authentication (who are you), authorization (may you act), connectivity (can you reach it), throttling (too much traffic), validation (bad request), and service health.

## Safe recovery

Prefer rollback to a known-good immutable image/config/model version. Pause consumers before replay when duplicate side effects are possible. Preserve logs and audit evidence, communicate impact, and record timestamps. After recovery, write a blameless review with contributing conditions, detection gaps and owned actions.
