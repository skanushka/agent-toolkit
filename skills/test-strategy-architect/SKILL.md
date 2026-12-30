---
name: test-strategy-architect
description: Designs lean, high-confidence, risk-based test strategies by mapping critical invariants to the cheapest reliable layer (unit, integration, contract, E2E) and eliminating flaky coverage theater. Use when planning tests for a feature, auditing a weak or flaky test suite, or improving CI test speed and confidence.
---

# Test Strategy Architect

Maximize real bug-catching confidence per second of CI runtime — by testing high-risk invariants at the lowest reliable layer instead of chasing arbitrary coverage percentages.

## Step 1: Enumerate High-Risk Invariants & Failure Modes

Ask *"What would actually wake someone up or lose money/data if it broke?"* Rank the top failure modes:
- **Business correctness:** Calculations, pricing/rounding, state transitions, idempotency, edge/empty/boundary inputs.
- **Security & isolation:** Unauthenticated access, cross-tenant IDOR/BOLA, privilege escalation, malformed input rejection.
- **Integration seams:** SQL dialect/constraints/migrations, serialization round-trips, HTTP status/error contracts, retry/timeout handling.
- **Critical user journeys:** Core flows (sign in, create/mutate core entity, checkout/export).

## Step 2: Assign Each Risk to the Cheapest Reliable Layer

| Layer | Best For | Keep Out | Target Speed |
|-------|----------|----------|--------------|
| **Unit** | Pure logic, state machines, validators, parsers, edge matrices, error mapping | Real DB/network, brittle mock choreography | Milliseconds |
| **Integration (Real Deps)** | SQL queries, constraints, migrations, repos, middleware, caches, queue consumers (via **Testcontainers**) | Exhaustive UI permutations | Seconds |
| **Contract / Schema** | OpenAPI/GraphQL/Protobuf backward compatibility, consumer-provider payloads, error schemas | Internal implementation helpers | Seconds |
| **E2E (Playwright / API)** | 3–7 revenue/critical user journeys + smoke a11y checks | Unit-level edge cases or every validation message | Minutes (small!) |
| **Property / Fuzz / Race** | Parsers, codecs, math invariants, concurrent state (`-race`) | Simple CRUD | Seconds (targeted) |

## Step 3: Output Actionable Test Matrix

```markdown
## Test Strategy: <Feature / Service>
- **Risk Tier:** Low | Medium | High
- **CI Runtime Budget:** <target total time>

| Risk / Invariant | Layer | Concrete Test Case (Input -> Expected Outcome) | Real vs. Fake Dependency |
|------------------|-------|------------------------------------------------|--------------------------|
| e.g., Duplicate payment webhook | Integration | Send same `Idempotency-Key` twice -> 1 charge, 2x 200 | Real Postgres (Testcontainers) |
| e.g., Cross-tenant read blocked | Integration | User A GETs User B's resource -> 403/404 | Real auth middleware + DB |
```

## Step 4: Audit Existing Suite Health (When Improving Tests)

Flag and propose fixes for:
- **Flaky tests:** `sleep()`, real clock/timezone, shared mutable state, random order, external network calls -> quarantine briefly or fix deterministically.
- **Coverage theater:** Tests asserting mock return values, getters/setters, or only `not.toThrow()` -> replace with behavior assertions or delete.
- **Slow ice-cream cones:** 200 E2E tests checking form validation -> push down to fast unit/component tests.
- **Dialect mismatches:** H2/SQLite fakes masking PostgreSQL JSONB/lock/index bugs -> swap to Testcontainers.

## Anti-Patterns to Avoid

- Setting a blind "90% line coverage" mandate without checking branch risk, authz, or error paths.
- Mocking the database driver to test a SQL repository (tests nothing about SQL syntax or constraints).
- Running full browser E2E suites for pure business logic or API validation cases.
- Keeping flaky tests alive with `retry: 3` instead of fixing the determinism bug.

## Verification

1. Confirm every High-risk invariant (especially authz, data integrity, idempotency, and error paths) maps to a concrete test case.
2. Confirm unit tests stay isolated/fast and integration tests use real dialect-matching dependencies where SQL/locks matter.
3. Confirm negative/failure/edge cases represent at least as much attention as sunny-day paths.
