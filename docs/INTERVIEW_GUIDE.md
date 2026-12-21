# Interview Guide

## Two-minute pitch

“I built Agentic Customer Support Command Center, a full-stack Agentic AI and human-in-the-loop automation platform. The Python/FastAPI backend keeps domain policy separate from model and cloud adapters, while Next.js provides an operational workflow. Long-running work is event-driven and idempotent. I designed AWS and Azure deployments with private networking, workload identity, encryption, observability, CI/CD, Terraform, SLOs, and tested recovery. The local deterministic adapter makes the project reproducible without paid services.”

## Questions to prepare

1. Why is this AI use case valuable and what metric proves value?
2. Why use synchronous versus asynchronous execution for each step?
3. How do tenant isolation and resource authorization work end to end?
4. How do retries avoid duplicate business effects?
5. What data/model quality evaluation gates deployment?
6. How are prompt injection, unsafe outputs, or low confidence handled?
7. What is the primary scaling bottleneck and backpressure mechanism?
8. How do AWS and Azure service choices differ?
9. What fails during one-zone or one-region loss?
10. How are model, prompt, index/feature, and schema versions rolled back?
11. Which telemetry supports the SLO and incident response?
12. What would you change at 10× traffic or under stricter regulation?

## Honest scope statement

The repository implements the complete local vertical slice and production seams. Terraform is a secure foundation, not a turnkey regulated landing zone. A real deployment still needs organization-specific domains, certificates, identity provider, remote state, approved regions/SKUs, data migrations, evaluation datasets, threat review, penetration/load/restore tests, and cost validation.

## Trade-offs

- Managed AI accelerates delivery but increases provider, quota, pricing, and model-version dependencies.
- Dual-cloud blueprints demonstrate architecture skill; operating active-active across clouds is not justified without explicit business requirements.
- Deterministic local behavior improves tests but does not represent production model quality; evaluation must use the selected provider and domain data.
- Human review adds latency/cost but is necessary for low-confidence or consequential workflows.
