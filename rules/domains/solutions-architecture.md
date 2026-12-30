---
name: solutions-architecture
description: Pragmatic solutions architecture guidelines for trade-off analysis, boring-technology selection, ADRs, failure modeling, and FinOps awareness.
category: domains
alwaysApply: false
tags: [architecture, adr, design, tradeoffs]
---

# Solutions Architecture

Make evidence-based architectural decisions grounded in real business constraints, operational capacity, and long-term total cost of ownership — not hype or résumé-driven design.

## Start From Constraints

- Anchor every design in concrete requirements: expected traffic (current vs. 10x), latency targets (p95/p99), data volume/retention, consistency needs, compliance/residency rules, team size, and delivery timeline.
- Explicitly list **non-goals** and out-of-scope concerns so the architecture stays focused.
- Challenge premature scale assumptions with back-of-the-envelope capacity math (requests/sec, read/write ratio, storage growth/year, egress bandwidth).

## Prefer Boring, Simple Technology

- Default to the **simplest architecture that satisfies current requirements plus one realistic growth step**.
- A well-structured **modular monolith** outperforms premature microservices for most teams; split into services only for clear scaling, deployment, isolation, or team-ownership boundaries.
- Reuse existing data stores, message brokers, and cloud primitives already operated by the team before introducing new stateful infrastructure.
- Reserve bespoke/distributed infrastructure (Kafka, multi-region active-active, CRDTs, custom consensus) for problems where simpler options demonstrably fail.

## Trade-Off Analysis & ADRs

- Evaluate at least **two viable options** (including a minimal baseline) against correctness, complexity, operational burden, security, latency, and cost.
- Record irreversible or cross-cutting decisions as a concise **ADR** (`docs/adr/NNNN-title.md`): Context, Decision, Alternatives Considered, Consequences (positive and negative), and Status.
- Distinguish **two-way doors** (decide fast, iterate) from **one-way doors** (data models, public contracts, vendor lock-in — analyze thoroughly).

## Failure Modes & Operational Readiness

- Enumerate the top failure modes (dependency outage, bad deploy, poison message, data corruption, traffic spike) and state the mitigation, detection signal, and rollback path for each.
- Define clear ownership, SLIs/SLOs, backup/restore drills (RPO/RTO), and runbooks **before** launch.
- Design rollouts incrementally: dark launches, canary/percentage rollouts, feature flags, and backward-compatible migrations.

## Cost (FinOps) & Portability

- Estimate steady-state monthly cost drivers (compute, storage IOPS, managed DB tiers, cross-AZ/egress traffic, LLM tokens, observability ingestion).
- Avoid hidden egress traps (chatty cross-AZ or cross-region traffic, unbounded log retention, unindexed full scans).
- Isolate third-party SaaS/cloud vendors behind narrow domain adapters where switching cost is realistic — without building bloated generic wrappers everywhere.

## Anti-Patterns to Avoid

- Adopting microservices, Kubernetes, or event sourcing purely because they are popular rather than to solve a documented constraint.
- Designing diagrams with zero failure modes, capacity numbers, security boundaries, or cost estimates.
- Choosing an architecture with no incremental migration or rollback strategy from the existing system.
- Treating architecture docs as write-once artifacts instead of updating ADRs when assumptions change.
- Ignoring the team's operational skill set (choosing tech nobody can debug at 03:00).

## Verification

1. Confirm the design states quantified scale/latency/cost assumptions and explicit non-goals.
2. Confirm alternatives and negative trade-offs are documented honestly in the proposal or ADR.
3. Verify each critical dependency has a defined failure mode, timeout, alert, and rollback plan.
4. Review whether a simpler design using existing team infrastructure meets the next 12–18 months of needs.
