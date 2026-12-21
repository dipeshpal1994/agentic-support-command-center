# API Cookbook: Agentic Support Command Center

## Contract principles

Use resource-oriented nouns, versioned paths, bounded Pydantic inputs, stable error envelopes and explicit status codes. Require `content-type: application/json` and `x-api-key` locally; production uses OIDC access tokens plus server-side RBAC/ABAC. Return and accept `x-request-id` for correlation. Never use browser-visible variables as secrets.

## First checks

```bash
export API_URL=http://localhost:8000
export API_KEY=local-development-key
curl -fsS "$API_URL/health/live" | jq .
curl -fsS "$API_URL/health/ready" | jq .
curl -fsS "$API_URL/openapi.json" > /tmp/openapi.json
```

Use the exact successful domain sequence in `GETTING_STARTED.md`. The business flow is `case creation → classification → plan → tool selection → policy check → approval gate → execution → audit → resolution`.

## Failure recipes

```bash
# Missing authentication: expect 401
curl -i -X POST "$API_URL/v1/unknown" -H 'content-type: application/json' -d '{}'

# Invalid JSON shape: use a real route and expect 422
curl -i -X POST "$API_URL/v1/REPLACE_WITH_ROUTE"   -H "x-api-key: $API_KEY" -H 'content-type: application/json' -d '{}'

# Capture headers, body, timing and request ID
curl -sS -D /tmp/headers -o /tmp/body -w 'status=%{http_code} total=%{time_total}
'   "$API_URL/health/ready"
```

## Production additions

Add pagination cursors, filtering/sorting allowlists, idempotency keys for mutations, `ETag`/optimistic concurrency where users edit state, RFC 7807-style errors, documented rate-limit headers and asynchronous job status resources. Do not leak stack traces, provider bodies or record existence across tenants.

## Compatibility

Prefer additive fields. Treat removing/renaming fields, narrowing enums, changing nullability or semantics as breaking. Generate clients from reviewed OpenAPI, maintain consumer contract tests, announce deprecation with telemetry and sunset dates, and run old/new schemas during migrations.

## Security tests

Test absent/expired/wrong-audience tokens, role and tenant boundaries, object-level authorization, oversized bodies, content-type confusion, injection strings, replayed idempotency keys, rate limiting and redaction. The API must preserve: a consequential tool can never execute without deterministic policy authorization and required human approval.
