---
name: testing
description: Testing standards covering behavior-focused assertions, deterministic unit tests, Testcontainers integration tests, mandatory regression tests, and AAA structure.
category: workflows
globs:
  - "**/*test*"
  - "**/*spec*"
  - "**/__tests__/**"
alwaysApply: false
tags: [testing, tdd, integration, quality]
---

# Testing Standards

Write fast, deterministic, behavior-focused tests that give real confidence to refactor and catch regressions — not brittle coverage theater.

## Core Principles

- **Test behavior, not implementation details.** Assert observable outputs, state transitions, emitted events, and side effects at the public contract — avoid asserting private helper calls or exact internal call counts unless the call contract itself is the behavior.
- **Arrange-Act-Assert (AAA):** Keep each test focused on one coherent behavior with clear setup, a single action, and explicit assertions.
- **Deterministic & isolated:** Eliminate dependence on wall-clock time (inject clocks/fake timers), random seeds, network access, test ordering, or shared mutable globals.
- **Mandatory regression test for every bug fix:** Write a failing test reproducing the exact bug first, then apply the fix and verify it passes.
- Cover **happy paths, boundary values, empty/null inputs, error paths, and authorization failures** (not just the sunny-day flow).

## Balanced Test Pyramid

- **Unit tests:** Pure domain logic, calculations, validators, parsers, state machines. Fast (milliseconds), zero network/DB. Prefer lightweight fakes/stubs over heavy mock frameworks.
- **Integration tests:** Real SQL queries, migrations, repositories, serialization, HTTP middleware, and queue consumers using **Testcontainers** (or ephemeral real dependencies) so dialect and constraint bugs are caught.
- **Contract / E2E tests:** Keep small and focused on critical user journeys (signup, checkout, core CRUD, auth boundaries). Do not duplicate every unit-level permutation in slow browser tests.

## Avoiding the Mock-Everything Trap

- **Do not mock what you don't own carelessly** without contract/integration tests validating the real boundary.
- Avoid mocking data objects, DTOs, records, value types, or the system under test itself.
- Keep mock setup minimal and readable; if a test needs 40 lines of mocks to exercise 5 lines of logic, consider simplifying the production boundary design.

## Readability & Maintenance

- Name tests clearly for the scenario and expected outcome (e.g., `rejects_expired_token_with_401`).
- Use parameterized/table-driven tests for input matrices instead of copy-pasting test bodies.
- Use fresh temporary directories (`t.TempDir()`, `tmp_path`) and clean up resources automatically.
- **Never skip, delete, weaken, or comment out failing tests** to make CI green. Fix the bug or fix a genuinely obsolete test with explanation.

## Anti-Patterns to Avoid

- Flaky tests relying on `sleep(500)` instead of condition polling, deterministic clocks, or proper async awaiting.
- Asserting only "did not throw" or `expect(result).toBeDefined()` when exact values or invariants can be checked.
- Using H2/SQLite in-memory fakes to test Postgres-specific SQL, JSONB, partial indexes, or locking behavior.
- Testing getters/setters, framework internals, or trivial pass-through code purely to chase a coverage percentage.
- Tests that pass even when the production logic is deleted (tautological assertions or asserting mock return values).

## Verification

1. Run the new/modified tests (and confirm they run fast and cleanly in isolation).
2. For bug fixes, confirm the regression test failed before the fix and passes after.
3. Run concurrency/race detectors (`-race`, repeated runs) when testing async or parallel logic.
4. Check test output for skipped tests, warnings, unclosed handles, or lingering temp files.
