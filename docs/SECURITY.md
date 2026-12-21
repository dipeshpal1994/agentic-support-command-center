# Security and Threat Model

## Assets

Customer content, identity/tenant mapping, prompts/model outputs, embeddings/features, workflow decisions, credentials, encryption keys, audit history, model artifacts, source/build artifacts, and backups.

## Threats and controls

| Threat | Controls |
|---|---|
| Cross-tenant access | Tenant derived from verified identity, repository predicates, tenant-aware cache/index keys, two-tenant tests. |
| Prompt/tool injection | Treat retrieved/user content as untrusted, tool allow-list and typed args, least privilege, approval for consequences. |
| Data exfiltration | Private endpoints, egress allow-list, service perimeters where available, DLP/classification, redacted telemetry. |
| Credential compromise | IAM roles/managed identities, federation, short-lived tokens, secret rotation, no static keys. |
| Malicious files/media | Direct quarantine upload, size/type checks, malware scan, safe parser sandbox, decompression limits. |
| Supply-chain compromise | Lock dependencies, scan/sign images, provenance, protected branches/environments, isolated CI identity. |
| Denial of service/cost attack | WAF, body/rate/concurrency/token limits, async queues, budgets/anomaly alerts, model quotas. |
| Unsafe/incorrect AI output | Grounding/evaluation, policy filters, confidence thresholds, human review, no silent autonomous consequence. |

## Data handling

Classify inputs/outputs; collect only needed data; define region, retention, deletion, legal hold, backup, and training-use policy. Encrypt in transit and at rest. Separate key administrators and data users. Redact or hash identifiers in metrics and avoid prompts/documents in default logs.

## Production identity

AWS uses workload IAM roles and GitHub OIDC; Azure uses managed identities and workload federation. Runtime, deployment, migration, backup, security, and human support identities are separate. Break-glass is time-bound, MFA-protected, audited, and tested.
