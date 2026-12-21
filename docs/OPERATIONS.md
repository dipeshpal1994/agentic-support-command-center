# Operations, SLOs, and Runbooks

## Suggested SLOs

| Indicator | Objective |
|---|---|
| API availability | 99.9% successful eligible requests monthly |
| Interactive latency | 95% under 1 second excluding declared async work |
| Async completion | 99% within workload-specific deadline |
| Correctness/quality | Domain evaluation threshold with no critical safety regressions |
| Durability | No acknowledged durable state lost; restore meets documented RPO |

## Dashboards

Traffic, errors, latency, saturation, instance/concurrency, queue depth/oldest age, database pool/latency, model request/token/cost/error, cache hit, workflow states, dead letters, quality/evaluation, human overrides, security denials, and deployment version.

## Alerting

Page on fast SLO burn, sustained async deadline breach, dead-letter growth, unavailable critical state, security incident, or confirmed data loss. Ticket slow capacity, drift, cost anomaly, stale backups, dependency deprecation, and declining quality.

## High latency

1. Scope by operation, tenant tier, version, region, and time.
2. Split ingress/API queue, model/search/database, worker, and serialization spans.
3. Check rate limits, pool wait, queue age, cache, payload size, model tokens and deployment changes.
4. Mitigate with rollback, concurrency cap, degradation/fallback, queueing, or capacity.
5. Verify user SLI recovery and preserve evidence.

## Queue backlog

Confirm incoming versus completed rate, oldest age, worker health, poison messages, dependency throttle, and downstream capacity. Scale only when downstream can absorb it. Quarantine poison messages, checkpoint/retry idempotently, and validate backlog drain time.

## Bad AI release

Stop promotion or route traffic to previous model/prompt/index version. Preserve evaluation and user feedback, compare exact version/config/data, check safety/cost/latency and retrieval/features, then repair offline. Reconcile consequential actions taken during exposure.

## Restore

Restore data into an isolated environment, reapply IaC/config/keys, run integrity and application tests, then shift controlled traffic. Record achieved RTO/RPO. Backups are not considered valid until restored and verified.
