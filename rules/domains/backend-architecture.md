---
name: backend-architecture
description: Service and backend design standards covering module boundaries, idempotency, retries with jitter, transactional outbox, and graceful degradation.
category: domains
alwaysApply: false
tags: [backend, architecture, reliability, distributed-systems]
---

# Backend Architecture

Design backend services that stay modular under growth, tolerate partial failures gracefully, and protect data integrity under retries and concurrency.

## Boundaries & Modularity

- Separate **domain logic** (pure business rules, invariants, state transitions) from **application orchestration** (use cases, transactions) and **infrastructure adapters** (HTTP, SQL, queues, SDKs).
- Keep modules cohesive with explicit interfaces and DTO boundaries. Do not leak ORM entities, HTTP request objects, or third-party SDK types into domain logic.
- Do not share databases or tables directly across independent services; communicate via versioned APIs or events.
- Enforce configuration validation once at process startup and fail fast on missing or invalid settings.

## Resilience & Fault Isolation

- **Explicit timeouts everywhere:** Set connection, read, and total deadlines on every outbound HTTP, gRPC, DB, cache, and broker call. Never use infinite defaults.
- **Retry safely:** Retry only transient failures (network resets, HTTP `429`/`502`/`503`/`504`, lock conflicts) on **idempotent** operations using bounded exponential backoff with jitter. Honor `Retry-After` headers.
- **Circuit breakers & bulkheads:** Bound concurrent calls per downstream dependency so one slow vendor cannot exhaust thread pools or DB connections.
- **Graceful degradation:** Define explicit fallback behavior for non-critical dependencies (e.g., cached recommendations, skipped enrichment) rather than failing the core request.

## Data Consistency & Idempotency

- Make state-changing endpoints, webhooks, and message consumers **idempotent** using unique idempotency keys, deduplication tables, or natural unique constraints.
- Use the **transactional outbox** pattern whenever a service must both update a database and publish an event — never rely on dual-writes inside a request handler.
- Assume message brokers deliver **at-least-once** and potentially out of order; handle duplicates and stale versions cleanly (e.g., monotonic version/timestamp checks).
- Wrap multi-step local writes in transactions kept as short as possible — **never hold a DB transaction open while calling an external HTTP/RPC service**.

## Resource & Traffic Protection

- Bound request body sizes, pagination limits, batch sizes, in-memory caches, and background queues.
- Propagate cancellation signals (`ctx`, `AbortSignal`) end-to-end so aborted client requests stop wasting downstream compute.
- Implement health checks clearly: **liveness** (process not wedged) vs. **readiness** (able to serve traffic, critical dependencies reachable).
- Shut down gracefully on `SIGTERM`: stop accepting traffic, drain in-flight work within a bounded window, flush telemetry, and close pools cleanly.

## Anti-Patterns to Avoid

- Dual-writing to PostgreSQL and Kafka/SQS outside a transactional outbox (causes silent state drift on partial failure).
- Retrying non-idempotent `POST` requests without an idempotency key (causes duplicate charges or records).
- Holding database transactions open across slow third-party API calls or email sends.
- Unbounded `SELECT *` / in-memory queues / goroutine or promise fan-out per incoming batch.
- Tight synchronous RPC chains (A -> B -> C -> D) where latency compounds and a single hiccup cascades globally.

## Verification

1. Verify every new external I/O call specifies a timeout and appropriate retry/backoff policy.
2. Confirm mutation endpoints and queue consumers behave safely when invoked twice with the same key/message.
3. Check transaction boundaries to confirm zero outbound network calls execute inside open DB transactions.
4. Test failure paths (downstream timeout, HTTP 5xx, duplicate event) with integration or unit tests.
