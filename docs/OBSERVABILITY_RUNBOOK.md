# Observability and Incident Runbook: Agentic Support Command Center

## Telemetry contract

Logs: timestamp, environment, service, version, level, trace/request ID, route/job type, status, duration and safe identifiers. Metrics: request rate/errors/duration, worker throughput/retries, queue age/DLQ, dependency latency/errors, resource saturation, AI quality and cost. Traces: edge → API → domain → queue/worker → model/store with sensitive bodies excluded.

## Dashboard order

1. User experience and SLO/error-budget burn.
2. API RED metrics and status distribution.
3. Queue backlog, oldest age, retries and DLQ.
4. Provider/store latency, throttling and availability.
5. CPU, memory, connections, concurrency and autoscaling.
6. Domain quality: task success, tool accuracy, escalation precision, approval bypass rate, turns, latency and cost.
7. Spend by environment, tenant and model/workload.

## Triage

Confirm incident scope, start time, affected versions/regions/tenants and user impact. Correlate deploy/config/model changes. Mitigate first with rollback, traffic shift, feature disable, concurrency reduction or provider fallback. Preserve evidence and avoid replay until idempotency is confirmed.

## Symptom playbooks

- High 5xx: segment by route/version; inspect dependency failures and recent release.
- High latency: compare queueing, provider, store and application spans; check saturation/throttle.
- Backlog: compare arrival/service rates; scale safe consumers; inspect poison messages.
- Quality regression: freeze promotion, identify model/prompt/data/index change, run golden slices and rollback.
- Cost spike: identify tenant/route/model, stop loops, enforce quotas and inspect cache/batching changes.
- Security signal: restrict access, preserve audit evidence and follow the incident-response authority chain.

## Alert design

Page on fast/slow multi-window error-budget burn and imminent data/safety loss. Ticket slow capacity/cost trends. Each alert includes impact, dashboard, owner, first three safe checks, mitigation, escalation and rollback. Review false pages monthly.

## Post-incident

Build a factual timeline, explain contributing technical/organizational conditions, quantify detection and recovery, and assign owned dated actions. Test the fix and update dashboards, alerts, runbooks and interview narrative.
