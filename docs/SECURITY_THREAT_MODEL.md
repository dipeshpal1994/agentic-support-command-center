# Security Threat Model: Agentic Support Command Center

## Assets and trust boundaries

Protect identities, credentials, source data, generated outputs, model/provider access, indexes/features, audit records, cloud control planes, CI artifacts and customer availability. Boundaries exist at browser/API, API/provider, service/data store, queue/worker, CI/cloud and administrator/tenant interfaces.

## Threats and controls

- Spoofing: OIDC, MFA, workload identity, issuer/audience validation and short-lived credentials.
- Tampering: TLS, signed images, protected branches, immutable artifacts, checksums and audited writes.
- Repudiation: append-oriented audit events, synchronized time, actor/action/resource/result/request ID.
- Information disclosure: tenant-scoped queries, least privilege, encryption, redaction, private endpoints and egress rules.
- Denial of service/wallet: body bounds, rate/tenant quotas, budgets, timeouts, concurrency and token limits.
- Privilege escalation: server-side authorization, deny by default, separation of duties and approval gates.

AI threats include prompt injection, poisoned context/training data, insecure output handling, model extraction, sensitive disclosure and excessive agency. The required invariant is `a consequential tool can never execute without deterministic policy authorization and required human approval`. Enforce it after model output and immediately before every data/tool action.

## Secure delivery

Pin dependencies and lockfiles; scan source, secrets, dependencies, IaC, containers and licenses; generate SBOMs; sign artifacts; use ephemeral CI identity; protect environments with approvals; verify provenance at deployment. Rotate/revoke on suspected exposure and never paste secrets into tickets or prompts.

## Verification checklist

- object- and tenant-level authorization tests;
- secret rotation and access-denial tests;
- malicious input/prompt and output-escaping tests;
- network policy/private endpoint validation;
- backup confidentiality and restore authorization;
- audit completeness and tamper resistance;
- dependency/container remediation SLA;
- incident contacts, evidence retention and notification requirements.

Revisit the threat model for every new data source, tool, model, provider, public endpoint or role.
