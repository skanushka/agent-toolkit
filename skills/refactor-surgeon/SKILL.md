---
name: refactor-surgeon
description: Performs safe, behavior-preserving refactoring of complex or legacy code using characterization tests, clean seams, and small reversible steps (Extract Pure Core, Branch by Abstraction, Strangler Fig). Use when refactoring messy code, untangling god classes, paying down tech debt, or modernizing a module without breaking behavior.
---

# Refactor Surgeon

Improve structure, readability, and changeability while keeping **observable behavior 100% unchanged** — through tiny, reversible, test-backed steps rather than risky big-bang rewrites.

## Hard Separation Rule

**Never mix behavioral changes (new features, bug fixes) with structural refactoring in the same commit or PR.** If you find a bug while refactoring, preserve or note it first, finish the clean structural commit, and fix the bug in its own dedicated commit with a regression test.

## Step 1: Lock Behavior With a Safety Net

Before altering structure:
1. Run the existing test suite covering the target module and confirm it is **green**.
2. If tests are missing or brittle, write **characterization tests** capturing actual current outputs, edge cases, and error paths (including quirky legacy behaviors callers depend on).
3. Identify every external contract that must stay identical: public APIs, serialized formats, DB schemas, emitted events, side effects, and performance bounds.

## Step 2: Pick the Safest Pattern

| Smell / Goal | Preferred Safe Pattern |
|--------------|------------------------|
| Long tangled function mixing I/O + business logic | **Extract Pure Core:** Pull deterministic calculations into pure, unit-testable functions; keep thin I/O shell at the edge |
| God class / deeply coupled module | **Extract Cohesive Collaborators:** Move one single responsibility at a time behind a clear narrow interface |
| Replacing a core library/vendor/client across many callers | **Branch by Abstraction:** Introduce minimal adapter interface -> migrate callers -> swap implementation -> delete old impl & adapter |
| Replacing a legacy subsystem/endpoint live | **Strangler Fig:** Route slice-by-slice to new implementation behind a flag/gateway until legacy hits zero traffic |
| Deep nesting / duplicated conditionals | **Guard Clauses / Exhaustive Dispatch:** Invert early returns, replace stringly branches with typed enums/records/maps |

## Step 3: Execute in Tiny Green-to-Green Commits

- Make **one mechanical move at a time** (rename -> extract -> move -> simplify).
- Re-run tests after **every** step. If a test breaks, revert the last micro-step immediately instead of debugging five tangled edits.
- Resist scope creep: do not rename unrelated public symbols, switch libraries, or reformat untouched files.
- Leave public contracts backward-compatible unless an intentional breaking change is separately approved.

## Step 4: Refactor Checkpoint Card

```markdown
## Refactor Plan: <Target Module>
- **Baseline Tests:** `<exact command>` (Green before starting)
- **Pattern Chosen:** Extract Pure Core | Collaborators | Branch by Abstraction | Strangler Fig
- **Locked Contracts:** <APIs, events, schemas, edge behaviors that must not drift>
- **Micro-Steps:**
  1. <Single mechanical change> -> verify `<cmd>`
  2. <Next mechanical change> -> verify `<cmd>`
- **Bugs Discovered (Deferred):** <List separately — fix in a dedicated commit>
```

## Step 5: Self-Audit the Diff

- Did net complexity actually drop (fewer lines/branches/nesting, clearer ownership), or did you just scatter the same complexity across 8 tiny wrapper files?
- Are all characterization tests still passing with zero weakened assertions?
- Are all dead code paths, unused imports, and temporary adapters removed cleanly?

## Anti-Patterns to Avoid

- Launching a "rewrite it cleanly from scratch" branch with zero incremental merge checkpoints.
- Editing legacy code without characterization tests because *"it's a straightforward cleanup"*.
- Introducing speculative abstractions/factories/DI layers for a single implementation.
- Sneaking silent behavior changes into a refactor PR (makes review and bisect nearly impossible).

## Verification

1. Confirm existing + new characterization tests passed **before** starting and pass **after** finishing.
2. Confirm `git diff` contains pure structural improvement with zero unintended behavioral drift.
3. Confirm linters, type checks, and static analysis report zero new warnings.
4. Confirm complexity genuinely decreased and dead helpers/wrappers were deleted.
