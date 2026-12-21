# API Contract

Base URL: `/`; interactive OpenAPI: `/docs`.

## Common behavior

- `/health/live` proves the process is alive; `/health/ready` proves it may receive traffic.
- `/v1/*` requires `x-api-key` in the local demo. Production replaces this with OIDC/OAuth2 and workload identity.
- JSON bodies are schema validated. Unknown or invalid values return `422`.
- Every response carries `x-request-id`; callers may provide one for correlation.
- Errors use a stable `detail` and must not expose stack traces, prompts, secrets, SQL, or provider internals.
- Idempotent production mutations accept an idempotency key and return the recorded prior result on retry.

## Primary local workflow

`POST /v1/cases`

```json
{"customer_id":"cust-42","subject":"Refund delayed","description":"Refund has not arrived after 10 days","priority":"high"}
```

The frontend uses this endpoint for a fast demonstration. See FastAPI OpenAPI for every project-specific endpoint and schema.

## Production API additions

- OAuth2 scopes and tenant claims with resource authorization.
- Pagination and filtering for collections.
- Async operation resource with `queued/running/review/completed/failed/cancelled` states.
- Signed direct object uploads for large files/audio rather than proxying through the API.
- Optimistic concurrency/version fields and idempotency keys.
- Webhook/SSE notification signed and replay-protected where needed.
- Rate-limit and operation-cost response headers without exposing internal security details.
