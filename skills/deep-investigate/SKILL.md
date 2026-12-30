---
name: deep-investigate
description: Performs systematic root-cause investigation for complex bugs, outages, flaky tests, and regressions using reproduction, diff/log inspection, falsifiable hypotheses, and targeted instrumentation. Use when investigating a bug, tracing unexpected behavior, diagnosing a production error, or performing root-cause analysis.
---

# Deep Investigate

Find the real root cause strictly from observed evidence — never by guessing, silencing errors, or applying shotgun edits.

## Investigation Loop

### 1. Capture & Reproduce
- Collect exact error text, stack trace, HTTP status, input payload, timestamp, environment, and git commit SHA.
- Reproduce reliably with the smallest possible command or test case. If intermittent, measure failure rate (e.g., `3/20` runs) and check timing/concurrency/state leaks.

### 2. Inspect Evidence Before Theorizing
- Check recent changes first: `git log -n 15 --oneline`, `git diff`, dependency lockfile bumps, env/config diffs.
- Trace the actual execution path end-to-end across caller -> validation -> domain -> storage/network -> response. Cite verified `file:line` references.
- Inspect logs, metrics, traces, and DB plans around the failing flow before inventing exotic theories.

### 3. Minimize & Bisect
- Strip unrelated inputs, middleware, or fixtures until only the minimal trigger remains.
- When the breaking change is unknown in history, run `git bisect` (or binary-search commits/modules) with the minimal repro command.

### 4. Rank Falsifiable Hypotheses

Maintain a short hypothesis table before touching production code:

| Rank | Hypothesis | Confirming Evidence | Refuting Evidence | Status |
|------|------------|---------------------|-------------------|--------|
| 1 | Most likely cause | What proves it true? | What rules it out? | Testing |
| 2 | Next likely cause | ... | ... | Queued |
| 3 | Environmental / data cause | ... | ... | Queued |

Test **one** hypothesis at a time with targeted, minimal instrumentation (structured log, debugger, focused assertion, SQL `EXPLAIN`).

### 5. Fix the Root Cause & Audit Siblings
- Fix the **origin** of the invalid state or contract violation — not a downstream symptom patch.
- Remove every temporary debug log, probe, or scratch file.
- Search sibling callers/endpoints/modules for the same bug class and note or fix them intentionally.
- Add a focused **regression test** that fails before the fix and passes after.

## Two-Strike Reset Rule

If your top two hypotheses are refuted or two fix attempts fail: **stop patching**, re-read the exact error and execution path from scratch, and check overlooked assumptions (wrong branch/build artifact, stale cache, env mismatch, wrong config file, shadowed variable, race condition).

## Investigation Report Format

```markdown
## Investigation Summary
- **Symptom:** <exact observed failure>
- **Repro:** `<exact command>`
- **Root Cause:** <verified cause with file:line references>
- **Evidence:** <log/trace/test output proving the cause>
- **Fix & Prevention:** <minimal fix + regression test + sibling audit>
- **Follow-Ups:** <hardening/observability gaps discovered>
```

## Anti-Patterns to Avoid

- Applying blind `try/catch`, null guards, or retries to make symptoms vanish without knowing why.
- Changing multiple unrelated lines simultaneously during debugging.
- Leaving temporary debug prints or commented experiments in the diff.
- Blaming a framework, compiler, or third-party bug without isolating a minimal repro proving it.

## Verification

1. Confirm the minimal repro **fails** without the fix and **passes** with it.
2. Confirm temporary instrumentation is completely removed from `git diff`.
3. Confirm the regression test and surrounding suite pass.
4. Confirm every root-cause claim cites verified runtime evidence or `file:line` references.
