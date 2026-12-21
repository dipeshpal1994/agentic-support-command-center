# Production Readiness: Agentic Support Command Center

## Readiness principle

“Production grade” is an operating property, not a framework choice. This repository supplies a runnable reference and architecture; a real launch must satisfy the following controls with evidence and named owners.

## Architecture and reliability

- Define availability, latency and quality SLOs with an error budget.
- Remove process-memory state; use durable, encrypted, backed-up stores.
- Queue slow work and define timeouts, bounded exponential backoff, jitter and dead-letter handling.
- Make mutations idempotent and consumers tolerant of duplicates and out-of-order events.
- Use health probes that distinguish process life from dependency readiness.
- Autoscale on meaningful signals such as queue age, concurrency and latency, not CPU alone.
- Test dependency degradation involving cyclic plans, duplicate tool execution, prompt injection, excessive autonomy, approval bypass, non-idempotent actions and lost workflow state.
- Document RTO/RPO, restore steps, regional strategy and failover authority.

## Security and privacy

Replace the local API key with OIDC/OAuth2, short-lived tokens, server-side authorization and tenant-scoped access. Use workload identities, least privilege, private networking, TLS, managed keys, secrets rotation, WAF/rate limits, supply-chain scanning and signed artifacts. Classify inputs and outputs, minimize collection, redact telemetry, define retention/deletion, and audit administrative and consequential actions.

Threat-model users, administrators, CI, cloud control planes, dependencies, model providers, tools, uploaded content and generated output. AI-specific threats include prompt injection, poisoned context, data exfiltration, excessive agency, insecure output handling, denial-of-wallet and model supply-chain changes. Deterministic policy must remain outside model control.

## Data and AI governance

Track dataset, schema, prompt, model, embedding, index and code versions. Document intended use, exclusions, data lineage, consent/legal basis, geographic handling and human escalation. Validate outputs against schemas, retain provenance, evaluate critical slices and require approval for behavior-changing releases. Metrics for this system include task success, tool-selection accuracy, policy compliance, escalation precision, approval bypass rate, resolution time and cost per case.

## Observability

Emit structured logs containing timestamp, level, service, environment, trace/request ID, route, status, duration and safe domain identifiers. Emit RED metrics for APIs and queue age/retry/DLQ metrics for workers. Trace browser/API/provider/store/queue spans while suppressing secrets and sensitive content. Record model name/version, token counts, latency, cache behavior and evaluation version without logging raw confidential prompts by default.

Suggested alerts:

- availability or latency burns the error budget;
- authentication failures or denials spike unexpectedly;
- dependency throttle/timeout rate rises;
- queue oldest-message age or DLQ count crosses threshold;
- quality, drift or safety metric breaches its release baseline;
- token/cloud spend deviates materially from forecast;
- backup, restore test or certificate rotation fails.

Every page needs severity, owner, user impact, dashboard, first safe checks, mitigation, escalation and rollback link. Prefer symptom-based paging; ticket slow trends.

## Capacity and cost

Capacity drivers are open cases, agent turns, tool latency, concurrent workflows, approval backlog, retry volume and model token rate. Model arrival rate, service time, concurrency, payload size, storage growth and peak multipliers. Load test at expected peak plus safety margin. Apply per-tenant quotas, request bounds, caching where safe, batching where latency allows, tiered models, lifecycle policies and budget alerts. Cost per successful business outcome is more useful than raw token cost.

## Release checklist

1. CI, integration, security and evaluation gates pass against immutable artifacts.
2. Infrastructure plan, migrations and cost delta are reviewed.
3. Dashboards, alerts, runbooks and on-call ownership exist before rollout.
4. Backward compatibility and rollback are demonstrated in staging.
5. Canary population and automatic halt thresholds are defined.
6. Release metadata records code, image, config, model/prompt and dataset versions.
7. Post-deploy smoke, quality and audit checks pass.
8. The release is observed through the agreed bake period.

## Operational acceptance checklist

- [ ] Identity and authorization tested across roles and tenants
- [ ] Secrets are external, rotated and absent from repository/logs
- [ ] Encryption, backup and restore evidence is current
- [ ] Load, soak, chaos/dependency and failover tests meet targets
- [ ] Accessibility and browser support meet product requirements
- [ ] Data retention, export and deletion workflows are tested
- [ ] AI evaluation and red-team suites meet thresholds
- [ ] Incident, rollback, provider outage and cost-spike runbooks are rehearsed
- [ ] Dependency, container, IaC and license scans are clean or risk-accepted
- [ ] Product, security, platform, data/AI and operations owners approve launch
