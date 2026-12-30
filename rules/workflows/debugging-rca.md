---
name: debugging-rca
description: Disciplined debugging and root-cause analysis workflow (Reproduce, Minimize, Hypothesize, Instrument, Fix, Regression Test) that prevents shotgun edits.
category: workflows
alwaysApply: false
tags: [debugging, rca, troubleshooting, incident]
---

# Debugging & Root-Cause Analysis

Diagnose bugs systematically from evidence, never by randomly changing code and hoping tests turn green.

## The Disciplined Debugging Loop

1. **Reproduce reliably:** Gather the exact error message, stack trace, inputs, environment, and commit SHA. Confirm you can reproduce the failure deterministically (or measure its failure rate if intermittent).
2. **Check recent changes and logs first:** Inspect `git log`, `git diff`, config changes, dependency bumps, and structured logs/traces around the failing request or build before inventing complex theories.
3. **Minimize the repro:** Strip away unrelated callers, data, and layers until you have the smallest failing test case or script. Binary-search (`git bisect` or narrowing modules) when the trigger is unclear.
4. **Form explicit hypotheses:** Write down 1–3 ranked root-cause hypotheses **and** what observable evidence would confirm or refute each one.
5. **Instrument and verify:** Add targeted, temporary logging, debugger breakpoints, or focused assertions to test your top hypothesis. Read the actual runtime values — never assume.
6. **Fix the root cause:** Implement the smallest clean fix at the actual source of the bug, **not** a defensive patch hiding the symptom downstream. Remove all temporary debug instrumentation.
7. **Lock it in with a regression test:** Add a focused automated test that fails without the fix and passes with it. Check whether the same bug class exists in sibling code paths.

## Hard Rules

- **No shotgun debugging.** Change one variable at a time so you know which change produced the result.
- **Stop after two failed hypotheses.** Step back, re-read the error and full execution path from scratch, question unverified assumptions (wrong branch, stale build artifact, env mismatch, caching), and check docs/logs.
- **Preserve evidence for production incidents:** Capture timestamps, trace IDs, metrics screenshots, and exact commands before restarting or clearing broken state whenever safe to do so.
- **Document the root cause** concisely in the commit message / PR description / postmortem: *Symptom -> Root cause -> Fix -> Prevention*.

## Special Cases

- **Intermittent / flaky failures:** Suspect concurrency races, shared mutable state, unseeded randomness, clock skew, timezone/DST edges, resource exhaustion, or real network timing. Run under `-race`, stress loops, or deterministic clocks.
- **Performance regressions:** Profile first (CPU flamegraph, heap snapshot, `EXPLAIN ANALYZE`, trace waterfall) before optimizing. Compare before/after measurements on the same workload.
- **Environment-only bugs:** Diff runtime versions, env vars, lockfiles, container digests, OS/architecture, and feature flags between working and failing environments.

## Quick Triage Matrix

| Failure Signal | First Place to Check |
|----------------|----------------------|
| Sudden break after deploy | Recent `git diff`, config/env changes, DB migrations, dependency upgrades |
| Works locally, fails in CI/prod | Runtime versions, env vars, lockfiles, timezone/locale, resource limits |
| Timeout / hanging request | Pool exhaustion, deadlock, missing deadline, slow downstream trace span |
| Intermittent test failure | Shared state, clock/timer assumptions, async ordering, race detector |

## Anti-Patterns to Avoid

- Applying `try/catch` or null checks blindly to silence a crash without understanding why the unexpected state happened.
- Changing three files at once while guessing, then keeping accidental changes after the error disappears.
- Leaving `console.log`, `print()`, or commented-out experiments in the final diff.
- Stopping at "works on my machine" or "retrying fixed it" without identifying the root cause.
- Attributing failures to "compiler bug" or "framework bug" before verifying inputs, configs, and your own code.

## Verification

1. Confirm the original minimal repro fails before the fix and passes after.
2. Confirm all temporary debug logs/probes were removed from `git diff`.
3. Run the regression test plus the relevant surrounding test suite.
4. Check for identical bug patterns in nearby callers/modules and document root cause clearly in the final summary.
