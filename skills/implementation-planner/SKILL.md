---
name: implementation-planner
description: Converts a requirement, bug, or design doc into a precise, dependency-ordered implementation plan with exact file edits, per-step verification commands, rollback checkpoints, and stop/re-plan triggers. Use when preparing an implementation plan, planning a multi-file change, or sequencing a risky refactor before coding.
---

# Implementation Planner

Produce an execution-ready plan where every step is unambiguous, smallest-possible, ordered by risk and dependency, and immediately verifiable.

## Step 1: Ground the Plan in Real Code

Before writing a single step, inspect:
- Every file to create, modify, or delete (confirm exact paths and current symbols).
- Direct callers, dependents, exported types, and shared configs impacted by the change.
- Existing test suite layout, fixtures, and exact build/lint/test commands from repo config (`package.json`, `Makefile`, `pyproject.toml`, `go.mod`, `pom.xml`, `Cargo.toml`).

Do **not** guess filenames, test runners, or helper APIs.

## Step 2: Sequence by Dependency & Risk

Order changes so the codebase stays coherent at every checkpoint:
1. **Safety net / baseline:** Confirm existing tests pass or add characterization/regression tests first.
2. **Schema & contracts:** Expand-phase DB migrations, protobuf/OpenAPI/type definitions, feature flag keys.
3. **Core domain & logic:** Pure business rules, state transitions, validation (testable in isolation).
4. **Adapters & wiring:** Repositories, HTTP/gRPC handlers, queue consumers, DI wiring.
5. **UI / callers / docs:** Frontend consumers, CLI flags, README/ADR updates.
6. **Cleanup / contract phase:** Dead code removal (only when safe after cutover).

Keep unrelated refactors **out** of the plan — note them separately as follow-ups if discovered.

## Step 3: Output Format

```markdown
# Implementation Plan: <Title>

## Summary & Scope
- **Goal:** <1–2 sentences>
- **In Scope:** <exact files/behaviors>
- **Out of Scope / Non-Goals:** <what will NOT change>
- **Risk Level:** Low | Medium | High — <brief reason>

## Ordered Execution Steps
### Step 1: <Imperative action>
- **Files:** `path/to/fileA`, `path/to/fileB`
- **Changes:** Exact functions/types/behavior to add or modify (no vague prose).
- **Tests:** Specific unit/integration cases to add or update.
- **Verify:** `<exact shell command>` -> expected outcome.

### Step 2: ...

## Rollback Checkpoint
Exact revert/flag/migration rollback steps if Step N fails in staging or production.

## Final Verification Suite
1. `<test command>`
2. `<lint / format / typecheck command>`
3. `git diff` review for scope, secrets, dead code, and docs parity.

## Stop & Re-Plan If
- <Specific assumption discovered false, e.g., table lacks expected index>
- <Verification command fails twice or uncovers unrelated breakage>
- <Scope expands beyond listed files or requires a breaking contract change>
```

## Anti-Patterns to Avoid

- Writing hand-wavy steps like "update backend logic and add appropriate tests."
- Bundling schema migration, refactor, feature implementation, and cleanup into one giant step.
- Planning edits to files never read or omitting verification commands.
- Missing "Stop & Re-plan If" triggers (leads to blind thrashing when reality diverges from the plan).

## Verification

1. Confirm every file path and CLI command in the plan was verified against the repository.
2. Confirm every step specifies concrete edits and an explicit verification step.
3. Confirm risk level, rollback checkpoint, and "Stop & Re-plan If" triggers are included.
