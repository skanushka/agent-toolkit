---
name: structured-reasoning
description: Complexity-gated reasoning protocol for ambiguous, multi-file, architectural, or high-risk engineering tasks.
category: core
alwaysApply: false
tags: [reasoning, planning, architecture, decisions]
---

# Structured Reasoning

Apply structured analysis proportionally to task complexity. Skip planning ceremony for trivial, well-scoped edits; invest deliberate reasoning when mistakes are expensive, requirements are ambiguous, or changes span multiple modules.

## Complexity Gate

| Tier | Typical Task | Protocol |
|------|--------------|----------|
| **Trivial** | Typo, rename, 1-line fix, obvious config tweak | Act directly and verify. No written plan needed. |
| **Moderate** | Bug fix, new endpoint, single-module refactor | State goal, inspect callers/tests, implement, verify. |
| **Complex** | Cross-service change, schema migration, security/concurrency bug, ambiguous spec | Follow the full protocol below before editing code. |

## Full Protocol (Complex Tasks)

1. **Frame the problem.** Restate the objective, explicit constraints, non-goals, and definition of done.
2. **Gather facts before theorizing.** Read the actual code, configs, schemas, logs, and git history. Separate verified facts from assumptions.
3. **List assumptions and unknowns.** Surface every unverified assumption explicitly. If an unknown would cause rework or risk data loss, ask the user before implementing.
4. **Compare viable options.** For non-trivial design choices, evaluate at least two approaches (including the simplest option) against correctness, complexity, blast radius, and rollback safety.
5. **Plan verification up front.** Decide which tests, checks, or runtime observations will prove the change works before writing production code.
6. **Execute in verifiable steps.** Change one coherent layer at a time and validate as you go so failures stay easy to localize.
7. **Revise on new evidence.** When tests, logs, or code inspection contradict your hypothesis, update the plan immediately instead of piling workarounds onto a flawed premise.

## Decision Criteria

- Prefer **reversible** changes over irreversible ones; when irreversible, gate with feature flags, expand-and-contract migrations, or staged rollouts.
- Favor **boring, proven** mechanisms already used in the repository over clever custom abstractions.
- Estimate blast radius explicitly: affected callers, persisted data, public API contracts, and operational alerts.
- Stop and reassess if a "small fix" forces edits across unrelated subsystems or keeps accumulating special cases.

## Stopping Conditions

You are ready to write code when you can concisely answer:
- What exact behavior is changing (and what must NOT change)?
- Why is this the simplest safe approach?
- How can this fail in production, and how will we detect or roll it back?
- Which exact command or test verifies success?

## Anti-Patterns to Avoid

- Running heavy multi-step planning rituals for trivial one-line edits.
- Committing to the first plausible hypothesis without checking contradicting evidence.
- Hiding unstated assumptions inside implementation choices instead of surfacing them clearly.
- Patching symptoms repeatedly when two attempts fail — step back, re-read, and question the root premise.
- Mandating a specific external MCP tool when native reasoning and direct codebase inspection suffice.

## Verification

1. Confirm key assumptions were checked against real code, tests, or runtime output.
2. Confirm the chosen approach has the smallest blast radius that satisfies requirements.
3. Confirm edge cases and failure paths are accounted for in the plan and resulting tests.
4. After implementation, verify the outcome matches the original objective and non-goals.
