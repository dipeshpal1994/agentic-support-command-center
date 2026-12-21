# Data and Storage Design: Agentic Support Command Center

## Conceptual model

Core entities are Customer, Case, AgentRun, PlanStep, ToolCall, Approval, PolicyDecision, AuditEvent. Give every record a stable identifier, tenant/owner key where applicable, created/updated timestamps, lifecycle state, schema version and provenance. Store immutable source evidence separately from mutable projections.

## Storage choices

Use object storage for large immutable payloads; a relational database for transactions, constraints and review/workflow state; NoSQL when access patterns demand predictable key-scale; search/vector indexes as rebuildable projections; Redis only for disposable cache/rate/state acceleration; an event log for decoupling and replay. Never make a vector index the sole system of record.

## Schema workflow

1. List access patterns and consistency needs before choosing a database.
2. Define keys that include the security/tenant partition.
3. Add constraints enforcing `a consequential tool can never execute without deterministic policy authorization and required human approval` where possible.
4. Design indexes from measured queries and verify plans.
5. Use expand → backfill → switch reads/writes → contract for zero-downtime migrations.
6. Version event and AI artifact schemas; tolerate additive fields.
7. Rehearse backup restoration, not merely backup creation.

## Lifecycle and lineage

Record source URI/hash, ingest time, transformation versions, model/prompt/index versions, actor and downstream outputs. Define hot/warm/archive/delete tiers. Deletion must cover primary stores, projections, caches, search indexes, backups according to policy and provider constraints. Legal hold overrides ordinary expiry through an audited workflow.

## Quality controls

Validate completeness, uniqueness, allowed values, referential integrity, freshness, distribution and reconciliation counts. Quarantine invalid events rather than silently dropping them. Monitor late data and schema drift. Create synthetic fixtures; do not put customer data in source control.

## Privacy and encryption

Minimize sensitive fields, tokenize identifiers where possible, encrypt in transit/at rest, restrict keys and exports, mask non-production environments and redact telemetry. Audit reads of highly sensitive artifacts as well as writes.

## Recovery

Define RPO/RTO per store. Test point-in-time recovery, index rebuild from truth, event replay with deduplication and regional recovery. Document ordering and validation checks so restoration does not re-trigger unsafe side effects.
