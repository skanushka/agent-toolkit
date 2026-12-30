---
name: api-contract-auditor
description: Audits REST (OpenAPI), GraphQL, and gRPC (Protobuf) contracts for breaking changes, RFC 9457 error consistency, pagination bounds, idempotency, rate limits, and BOLA authorization risks. Use when reviewing API schemas, changing endpoints/protos, checking backward compatibility, or auditing API design quality.
---

# API Contract Auditor

Protect external and internal consumers from silent breaking changes, inconsistent error shapes, unbounded abuse vectors, and authorization blind spots across REST, GraphQL, and gRPC.

## Step 1: Classify Breaking vs. Additive Changes

Compare base vs. proposed contract (`oasdiff`, `buf breaking`, `graphql-inspector`, or diff inspection):

| Protocol | **Breaking (Forbidden inside same major version)** | **Safe (Additive)** |
|----------|----------------------------------------------------|---------------------|
| **REST / OpenAPI** | Removing/renaming path or field; flipping optional -> required request or non-null -> null response; tightening enum/max/regex; changing status codes or field semantics | New endpoint; optional request field with server default; new response field; relaxing validation |
| **gRPC / Protobuf** | Changing or reusing a field number; changing wire type; removing `required` semantics; renaming RPC service/method | New optional field with fresh tag; new RPC; marking old field `deprecated = true` + reserving removed tags (`reserved`) |
| **GraphQL** | Removing/renaming type, field, or arg; changing nullable -> non-null return or optional -> required arg | New nullable field/type; new optional arg; `@deprecated(reason: "...")` |

## Step 2: Audit Production Quality & Safety Checklist

- **Error Consistency (REST):** RFC 9457 `application/problem+json` (`type`, `title`, `status`, `detail`, `instance`, field-level errors). Flag HTTP `200` error envelopes (`{ "ok": false }`) and leaked stack traces.
- **Pagination Bounds:** Every list endpoint/query enforces a default and strict **maximum** `limit`, preferring opaque **cursor pagination** (`nextCursor`) for large/mutable datasets.
- **Idempotency & Retries:** Non-idempotent mutations with side effects (payments, orders, job dispatch) support `Idempotency-Key` with defined conflict/replay semantics.
- **Rate Limits & Abuse:** Standard `429` with `Retry-After` / `RateLimit-*` headers; GraphQL enforces **depth + complexity limits** and **DataLoader** batching against N+1 DoS; gRPC propagates deadlines.
- **Security & BOLA/IDOR:** Every object-ID lookup checks caller ownership/permission server-side; request DTOs reject unexpected/privileged fields (mass assignment); no tokens, secrets, or PII in URL query strings.
- **Deprecation Lifecycle:** Removed features go through explicit deprecation (`Deprecation`/`Sunset` headers, OpenAPI `deprecated: true`), telemetry tracking, and a communicated sunset window.

## Step 3: Recommended Automated Checks

```bash
# REST / OpenAPI
npx @stoplight/spectral-cli lint openapi.yaml
oasdiff breaking base-openapi.yaml new-openapi.yaml

# gRPC / Protobuf
buf lint && buf breaking --against '.git#branch=main'

# GraphQL
npx @graphql-inspector/cli diff base.graphql new.graphql
```

## Step 4: Output Contract Audit Report

```markdown
## API Contract Audit: <Spec / Service Name>
- **Protocol:** REST (OpenAPI) | GraphQL | gRPC
- **Compatibility Verdict:** **SAFE (Additive)** | **BREAKING (Major Version Required)**

### Breaking Changes
| Location | Change | Consumer Impact | Non-Breaking Alternative |
|----------|--------|-----------------|--------------------------|

### Design, Reliability & Security Findings
| Severity | Category | Endpoint / Field | Issue & Minimal Fix |
|----------|----------|------------------|---------------------|
```

## Anti-Patterns to Avoid

- Treating "we updated our frontend in the same PR" as proof an API change isn't breaking (mobile apps, cached clients, webhooks, and partner integrations lag behind).
- Reusing a deleted protobuf field number (silently corrupts wire decoding for older clients).
- Exposing raw ORM entities directly as OpenAPI schemas (couples DB migrations to public contracts and invites mass assignment).
- Returning vague `400 Bad Request` / `500 Internal Server Error` with no structured error code or actionable message.

## Verification

1. Run automated contract diff/lint tools when installed (`oasdiff`, `spectral`, `buf lint`, `buf breaking`, `graphql-inspector`).
2. Confirm every breaking change either uses an additive expand-and-contract path or bumps the major version with migration docs.
3. Confirm pagination bounds, error format, idempotency, and object-level authz checks cover all new/modified endpoints.
