# Architecture

## Goals

Tool-using support agents with planning, policy checks, human approval, audit trails, and safe execution. The design prioritizes tenant isolation, asynchronous scalability, auditability, deterministic recovery, measurable AI quality, and local demonstrability.

## Components

| Layer | Responsibility |
|---|---|
| Next.js frontend | Authenticated operator/user workflow, safe rendering, API correlation. |
| FastAPI API | Authentication boundary, validation, idempotency, orchestration, stable contracts. |
| Domain service | Agentic AI and human-in-the-loop automation invariants independent of cloud SDKs. |
| Worker/event bus | Long-running and retryable processing with dead-letter and replay. |
| Model adapter | Provider-neutral inference interface, deadlines, fallback, token/cost/safety policy. |
| Data adapters | Object, relational/document, vector/feature stores with tenant-aware keys. |
| Telemetry | OpenTelemetry traces, structured logs, RED and domain-quality metrics. |

## AWS production topology

Bedrock, ECS Fargate, Step Functions, EventBridge, SQS, DynamoDB, KMS, CloudWatch. Use Route 53/CloudFront/WAF and ALB/API Gateway at ingress as appropriate; private subnets/endpoints, workload roles, KMS, centralized CloudTrail/Config/Security Hub, ECR and GitHub OIDC CI.

## Azure production topology

Azure OpenAI, Container Apps, Durable Functions, Service Bus, Cosmos DB, Key Vault, Azure Monitor. Use Front Door/WAF or API Management at ingress; private endpoints/VNet integration, managed identities, Key Vault, Defender for Cloud, ACR and federated CI.

## Data flow

1. Client authenticates and submits a bounded request with a correlation/idempotency key.
2. API validates tenant, policy, payload, quota, and records workflow state.
3. Immediate work executes under a deadline; long work is queued and acknowledged.
4. Worker calls managed AI/data services through private authenticated adapters.
5. Results and provenance are persisted atomically; events are emitted through an outbox or durable workflow.
6. UI polls/subscribes for state and displays citations/explanations/review controls as applicable.
7. Quality, latency, cost, safety, and business signals feed dashboards and release gates.

## Scale and consistency

Stateless API instances scale horizontally. Durable workflow state is keyed by tenant and resource ID. Consumers are at-least-once and idempotent. Database writes use conditional/versioned updates. Queue concurrency is bounded by downstream model/database capacity. Cache keys include tenant, model/config version, and authorization dimensions.

## Failure modes

| Failure | Response |
|---|---|
| Model timeout/rate limit | Bounded retry with jitter, fallback or queued retry, never infinite retry. |
| Search/database unavailable | Fail closed for authorization, return typed degraded state, circuit-break and alarm. |
| Duplicate event/request | Idempotency record and conditional write return prior outcome. |
| Poison message | Attempt cap, dead-letter, operator review, safe redrive. |
| Bad model/prompt release | Canary quality/safety/cost gates, version pinning, instant traffic rollback. |
| Zone loss | Multi-zone managed services and stateless redistribution. |
| Region loss | Restore/warm standby according to tested workload RTO/RPO. |

## Architecture decisions

- Local deterministic adapters make tests repeatable; production adapters implement the same interfaces.
- Asynchronous processing separates user latency from expensive AI work.
- Human approval is required where confidence or consequence crosses policy thresholds.
- AWS and Azure are deployment targets, not simultaneously required dependencies; avoid a lowest-common-denominator runtime.
