---
name: task-breakdown
description: Decomposes epics, specs, or RFCs into atomic, vertically sliced, independently mergeable tasks with a dependency DAG, parallel tracks, model-tier sizing, and testable acceptance criteria. Use when breaking down a feature or epic into tickets, subtasks, PR slices, or sprint work.
---

# Task Breakdown

Turn a large initiative into small, reviewable, vertically sliced tasks that teams or parallel AI agents can execute cleanly with zero hidden blockers.

## Slicing Principles

1. **Prefer vertical slices over horizontal layers.** Instead of *"Build all DB tables"* -> *"Build all APIs"* -> *"Build all UI"*, deliver thin end-to-end capabilities (e.g., *"Create draft order end-to-end with test"* -> *"Submit & charge order"*).
2. **Right-size for one focused PR:** Each task should be independently reviewable, deployable (behind a flag if incomplete), and verifiable — typically 1 logical change touching a tight file cluster.
3. **Explicit contracts first:** Put shared schemas, interfaces, migrations, or API contracts in Task 1 so downstream tasks unlock in parallel.
4. **No phantom tasks:** Every task must produce a tangible, testable artifact (code + tests, migration, benchmark, config, or doc) — avoid vague tasks like *"Investigate stuff"* unless time-boxed as an explicit Spike with a written deliverable.

## Step 1: Identify Dependencies & Parallel Tracks

Map tasks into a dependency DAG (include a Mermaid `flowchart LR` for 5+ tasks):
- Highlight the **critical path** (longest sequential chain determining total lead time).
- Group independent downstream tasks into **parallel tracks** with disjoint file ownership.
- Call out external blockers (infra provisioning, security review, third-party API keys) explicitly.

## Step 2: Emit Atomic Task Cards

Use this compact card for every task:

```markdown
### T<N>: <Imperative title>
- **Size / Model Tier:** S (Tier 1) | M (Tier 2) | L (Tier 3) — <score/risk note>
- **Depends On:** None | T1, T2
- **Parallelizable With:** <task IDs or "None">
- **Owned Scope:** <packages/files/modules>
- **Deliverable:** Concrete change produced (1–2 lines).
- **Acceptance Criteria:**
  - [ ] Verifiable behavior 1 (including key edge/error case)
  - [ ] Tests/checks passing: `<command>`
```

## Step 3: Check Completeness Against the Spec

Verify that the union of tasks covers every non-functional requirement that is easy to drop:
- Expand/contract migrations & rollback safety (not just new schema)
- Authn/authz, input validation, and rate limiting
- Observability (metrics, structured logs, alerts/runbook)
- Feature flag gating & cleanup task after rollout
- Documentation / API spec updates

## Summary Table

Always finish with a scannable overview table:

| ID | Task | Depends On | Size | Tier | Critical Path? |
|----|------|------------|------|------|----------------|

## Anti-Patterns to Avoid

- Horizontal silos that produce nothing testable until the final integration week.
- Monster tasks mixing schema, API, UI, migration, and observability into one PR.
- Missing dependency edges (two "parallel" tasks silently editing the same migration/config file).
- Unverifiable acceptance criteria like *"Works well"*, *"Clean code"*, or *"Ready for prod"*.
- Forgetting rollout, monitoring, and flag-cleanup tasks.

## Verification

1. Confirm the dependency DAG has zero cycles and identifies the critical path.
2. Confirm every task maps to a testable acceptance criterion and explicit scope.
3. Confirm no two "parallel" tasks overlap on the same owned files or shared contract.
4. Confirm security, migration, observability, and cleanup slices are accounted for.
