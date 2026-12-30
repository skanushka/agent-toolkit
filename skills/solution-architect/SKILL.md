---
name: solution-architect
description: Designs end-to-end production system architectures with capacity math, trust boundaries, data consistency models, FMEA failure tables, and FinOps cost drivers. Use when architecting a new service, designing a system feature, planning scale/reliability, or evaluating cross-service architecture.
---

# Solution Architect

Translate business goals and real constraints into a simple, operable, cost-aware system architecture that handles failure cleanly from day one.

## Step 1: Extract Drivers & Quantify Constraints

Capture only numbers and invariants that genuinely shape the design:
- **Functional scope:** Core workflows, actors, and explicit non-goals.
- **Scale & traffic:** Current vs. 12–24 month peak QPS, read/write ratio, burst factor (usually 3–5x avg).
- **SLOs:** Availability target (e.g., 99.9%), latency budgets (`p50`/`p95`/`p99`), freshness/staleness tolerance.
- **Data & compliance:** Volume growth/year, retention/TTL, PII/residency rules, RPO/RTO targets.
- **Team & timeline:** Engineers available, existing managed platforms, delivery deadline.

## Step 2: Back-of-the-Envelope Capacity Math

Compute concrete orders of magnitude before selecting infrastructure:
- **Peak RPS** = `(daily_requests / 86_400) * peak_multiplier`
- **Write throughput** & **hot-key skew** (does 1% of tenants drive 80% of traffic?)
- **Storage / year** = `writes_per_day * avg_payload_bytes * 365 * index_replication_factor`
- **Egress bandwidth** (often the hidden #1 cloud bill driver)

Keep tech boring: if a single managed Postgres + stateless service handles 10x peak comfortably, **do not** introduce Kafka, Redis clusters, or microservices.

## Step 3: Define Components, Data & Trust Boundaries

1. **Architecture sketch (Mermaid `flowchart` or `sequenceDiagram`):** Show clients, gateways, services, stores, queues, and external vendors.
2. **Ownership & contracts:** One owner per table/store; no shared-database coupling between independent services. Specify sync (REST/gRPC) vs. async (events/outbox) boundaries.
3. **Consistency & idempotency:** State explicitly where strong consistency (ACID transaction) is required vs. eventual consistency, and how duplicate/out-of-order messages are handled.
4. **Security & trust boundaries:** Mark where authn, authz, rate limiting, TLS/mTLS, secret injection, and PII encryption/redaction occur.

## Step 4: Failure Mode & Effects Analysis (FMEA)

Document the top failure modes **before** writing code:

| Failure Mode | User Impact | Detection Signal | Mitigation / Degradation | Recovery / Rollback |
|--------------|-------------|------------------|--------------------------|---------------------|
| Downstream API timeout | e.g., Checkout slow | p99 latency + error rate alert | Timeout + bulkhead + fallback/queue | Disable flag / retry drained DLQ |
| Bad deployment | 5xx spike | Canary error-rate gate | Automated canary rollback | Revert release + expand/contract DB |
| Poison message / spike | Queue backlog | DLQ depth / age alert | Bounded retries + DLQ + backpressure | Patch consumer + replay DLQ |
| Primary DB zone loss | Write outage | Health + failover alert | Multi-AZ standby failover | Verify PITR / restore drill |

## Step 5: FinOps & Operational Readiness

- List top 3 monthly cost drivers (compute, DB tier/IOPS, cross-AZ/egress, object storage, LLM tokens, log ingestion) with order-of-magnitude estimates.
- Specify required SLIs, dashboards, runbooks, backup/restore cadence, and feature-flagged rollout phases.
- Capture irreversible ("one-way door") choices as candidate ADRs.

## Anti-Patterns to Avoid

- Proposing microservices, Kubernetes, or event streaming without a quantified constraint proving the monolith fails.
- Architecture diagrams missing failure modes, auth boundaries, data ownership, or capacity math.
- Synchronous RPC fan-out chains (`A -> B -> C -> D`) where tail latency compounds multiplicatively.
- Designing a greenfield target with zero incremental migration path from the live system.

## Verification

1. Confirm capacity math (RPS, storage, egress) backs every infrastructure component chosen.
2. Confirm every external dependency and store has a row in the FMEA table.
3. Confirm trust boundaries, data ownership, SLOs, and cost drivers are explicitly stated.
4. Confirm a simpler baseline was considered and explain concretely why it was kept or rejected.
