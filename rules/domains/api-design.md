---
name: api-design
description: Contract-first API design standards for REST, GraphQL, and gRPC covering RFC 9457 errors, cursor pagination, versioning, idempotency, and backward compatibility.
category: domains
globs:
  - "**/openapi*.{yaml,yml,json}"
  - "**/swagger*.{yaml,yml,json}"
  - "**/*.proto"
  - "**/*.graphql"
  - "**/*.gql"
alwaysApply: false
tags: [api, rest, graphql, grpc, openapi]
---

# API Design (REST, GraphQL, gRPC)

Design predictable, self-describing, backward-compatible APIs that treat contracts as long-lived public commitments and fail with clear, actionable errors.

## REST APIs

- Model URLs around **plural nouns and resource hierarchies** (`/v1/orders/{orderId}/items`), using HTTP methods accurately (`GET` safe, `PUT`/`DELETE` idempotent, `POST` create/action, `PATCH` partial update).
- Use accurate status codes: `200`/`201` (with `Location` header)/`204`, `400` malformed syntax, `401` unauthenticated, `403` forbidden, `404` missing (or hidden for authorization), `409` conflict, `422` validation failure, `429` rate-limited (with `Retry-After`).
- Return errors using **RFC 9457 Problem Details** (`application/problem+json` with `type`, `title`, `status`, `detail`, `instance`, and optional structured field errors) — never ad-hoc `{ "error": "oops" }` strings or HTTP 200 error envelopes.
- Use **cursor-based pagination** (`cursor`, `limit` with enforced max) for large or fast-changing collections; return `{ items, nextCursor }`. Reserve offset pagination for tiny, static admin lists.
- Support an **`Idempotency-Key` header** on non-idempotent mutations where duplicate submission causes harm (payments, orders, job triggers).
- Emit standard rate-limit headers (`RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset` or `Retry-After`) and propagate trace/request IDs.

## Evolution & Backward Compatibility

- **Additive changes only** inside a major version: add optional request fields (with defaults) and new response fields. Never rename, delete, tighten validation on, or change the semantic type of existing fields.
- Clients must tolerate unknown response fields gracefully (tolerant reader).
- Use explicit deprecation (`Deprecation` / `Sunset` headers, OpenAPI `deprecated: true`) with migration guidance and usage metrics before removing endpoints.
- Prefer URL major versioning (`/v1/`, `/v2/`) for REST when a breaking change is truly unavoidable.

## GraphQL

- Batch and deduplicate field resolvers with **DataLoader** (or equivalent) to prevent N+1 queries.
- Enforce **query depth limits, complexity/cost limits, and persisted queries** (or allowlists) in production to block abusive nested queries.
- Design mutations around explicit input types and union/typed error payloads rather than throwing unstructured errors for expected business rejections.
- Never expose internal database IDs, raw SQL filters, or unrestricted pagination without max bounds.

## gRPC & Protobuf

- **Never reuse or renumber a removed protobuf field tag**; mark removed numbers and names with `reserved`.
- Prefer `optional` fields or explicit presence wrappers when distinguishing unset vs. zero value matters.
- Require callers to set **deadlines/timeouts** and honor `ctx.Done()` inside servers.
- Return canonical gRPC status codes (`INVALID_ARGUMENT`, `NOT_FOUND`, `ALREADY_EXISTS`, `FAILED_PRECONDITION`, `PERMISSION_DENIED`, `RESOURCE_EXHAUSTED`, `DEADLINE_EXCEEDED`).

## Anti-Patterns to Avoid

- Returning HTTP `200 OK` with `{ "success": false }` in REST APIs.
- Exposing internal ORM models directly as API request/response payloads (mass-assignment and schema-coupling risk).
- Unbounded list endpoints with no default or maximum `limit`.
- Breaking existing consumers by renaming JSON keys, flipping nullable <-> non-nullable, or reusing protobuf tags.
- Putting sensitive tokens, emails, or PII in URL query strings (leaks into access logs and referer headers).

## Verification

1. Lint API specs (`spectral` / `buf lint` / `graphql-inspector`) and run breaking-change checks (`oasdiff` / `buf breaking`) when available.
2. Confirm every list endpoint has a bounded limit and every error matches the standard schema.
3. Verify authorization is enforced on **every** resource ID lookup (no IDOR).
4. Confirm contract examples and OpenAPI/proto/GraphQL docs stay in sync with actual handlers.
