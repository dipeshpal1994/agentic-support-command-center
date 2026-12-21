# AI/ML Engineering Guide: Agentic Support Command Center

The AI problem includes planning, tool selection, structured outputs, memory, policy boundaries and agent evaluation. Treat prompts, models, embeddings, feature definitions, thresholds and evaluation datasets as versioned release artifacts.

## Development lifecycle

1. Define business outcome, harm scenarios and abstention/human-review policy.
2. Build a representative, permissioned golden dataset with difficult and adversarial slices.
3. Establish a simple deterministic baseline.
4. Change one component at a time and record code/config/model/data versions.
5. Measure task success, tool accuracy, escalation precision, approval bypass rate, turns, latency and cost; report slices and confidence, not only averages.
6. Add schema validation, grounding/provenance and deterministic policy checks.
7. Run offline evaluation, red-team tests, latency/cost tests and human review.
8. Shadow or canary the candidate; compare against the champion.
9. Promote with approval and retain an immediate rollback selector.
10. Monitor online reliability, quality proxies, drift, safety and spend.

## Provider abstraction

Adapters own SDK authentication, model parameters, timeouts, retry classification, token accounting and raw response translation. Domain code consumes typed results. Capture provider/model version because “same prompt” is not reproducibility when the remote model changes.

## Structured outputs and safety

Constrain output with schemas and validate every field. Treat model output as untrusted input: escape display, allowlist tool arguments, authorize the resulting action, cap iterations/tokens and require approval for consequential effects. Defend against prompt injection at system, context, tool and output boundaries.

## Evaluation dataset design

Include ordinary, rare, multilingual, noisy, long, ambiguous, malicious and policy-sensitive examples. Label provenance and reviewer agreement. Keep a sealed regression set. Avoid training/evaluating on duplicates. Review false positives and false negatives by business cost.

## Monitoring and rollback

Track `task success, tool accuracy, escalation precision, approval bypass rate, turns, latency and cost` plus provider error rate, latency, tokens and cost. Quality labels may arrive late, so combine leading proxies with delayed ground truth. Roll back model/prompt/config independently from application code and preserve the inputs needed to reproduce a disputed decision within privacy rules.
