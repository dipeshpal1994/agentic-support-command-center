# Testing and AI Evaluation: Agentic Support Command Center

## Testing strategy

Use a pyramid: many deterministic domain unit tests, API/component tests for contracts and middleware, fewer provider integration tests, and a small set of browser and deployed smoke tests. Separate software correctness from AI quality. A service may return HTTP 200 while producing an unacceptable answer or decision.

## Run the current suite

```bash
make test
make lint
make frontend-check
```

For one test use `.venv/bin/pytest backend/tests/test_api.py -k health -vv`. Add `--maxfail=1` for fast feedback. Do not make CI depend on live paid model calls; use fakes for pull requests and scheduled integration suites for real providers.

## Required test cases

- health and readiness semantics;
- missing, invalid and rotated credentials;
- valid request and stable response fields;
- Pydantic boundaries: empty, maximum length, numeric bounds and unknown enum;
- resource-not-found and invalid state transition;
- tenant/user authorization and cross-tenant denial;
- provider timeout, throttling, malformed output and partial failure;
- retry and idempotency behavior;
- log redaction and safe public errors;
- concurrency around duplicate submissions or approvals.

## Contract and integration testing

Persist an OpenAPI snapshot and review breaking changes. Test real cloud adapters in an isolated account/subscription with short-lived identity, synthetic data and strict budgets. Verify serialization, SDK timeouts, retry classifications, pagination, encryption and cleanup. Record provider model/version and region with every evaluation.

## Domain evaluation

The primary measures are task success, tool-selection accuracy, policy compliance, escalation precision, approval bypass rate, resolution time and cost per case. Create a versioned golden dataset containing representative normal cases, edge cases, adversarial inputs and expected outcomes. Include metadata for tenant, language, input class, difficulty and policy category so aggregate scores cannot hide a weak slice.

Evaluation procedure:

1. Freeze code, prompt, model, embedding, index/schema and dataset versions.
2. Run deterministic preprocessors and capture raw outputs securely.
3. Score objective fields programmatically.
4. Use calibrated human review for subjective dimensions.
5. Compare against the current production baseline, not only an absolute target.
6. Compute confidence intervals and slice results by risk-relevant cohorts.
7. Fail promotion when a critical safety or leakage test regresses.
8. Store the report as a release artifact and monitor the same metrics online where possible.

## Adversarial and safety evaluation

Test prompt injection, attempts to reveal system instructions, oversized inputs, Unicode tricks, malicious filenames/content, sensitive-data extraction, cross-tenant requests and repeated expensive calls. For consequential workflows, verify that the model cannot bypass deterministic authorization or human approval.

## Performance testing

Model capacity around open cases, agent turns, tool latency, concurrent workflows, approval backlog, retry volume and model token rate. Establish separate SLOs for API acceptance and asynchronous completion. Warm the service, run a steady baseline, ramp load, sustain expected peak, inject dependency latency, then allow recovery. Capture p50/p95/p99 latency, throughput, error rate, saturation, queue age, token usage and cost.

Example k6-style scenarios can be implemented later, but start with a reproducible curl timing:

```bash
curl -o /dev/null -sS -w 'status=%{http_code} total=%{time_total}
' \
  http://localhost:8000/health/ready
```

Never load-test a shared production endpoint without approval and rate safeguards.

## CI quality gates

Pull requests should gate on Ruff, pytest, coverage threshold, dependency audit, secret scan, TypeScript, frontend build, container scan, infrastructure format/validation and documentation-link checks. Main-branch promotion adds integration, migration, evaluation and smoke stages. Nightly jobs can run costly provider evaluations and drift analysis.

## Release evidence

For every model-facing release retain source revision, artifact digest, configuration, provider/model version, evaluation dataset version, metric report, approver, rollout time and rollback target. This converts “the AI looked good” into auditable engineering evidence.
