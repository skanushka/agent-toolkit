---
name: zero-defect-reviewer
description: Reviews pull requests, merge requests, and git diffs across six scored engineering pillars to enforce zero-defect, clean, secure, and maintainable code. Use when reviewing an MR/PR, auditing a diff before merge, checking clean code standards, or running a structured production-readiness review.
---

# Zero-Defect Pillar Reviewer

Audit every changed hunk systematically across six engineering pillars so real defects, security holes, reliability hazards, and maintainability traps are caught **before** merge — never buried under style nitpicks.

## Step 1: Gather Full Diff Context

- Inspect the complete diff (`git diff <base>...HEAD` or MR diff API), commit messages, linked spec/ticket, and CI status.
- Read surrounding caller and test files when a diff hunk touches contracts, shared helpers, auth, concurrency, or schemas. Never review a hunk in isolation when behavior depends on callers.
- Flag any **out-of-scope changes**, untracked debug artifacts, or suppressed checks immediately.

## Step 2: Score the 6 Engineering Pillars

Evaluate each pillar as **PASS** (no defects), **WARN** (non-blocking gaps), or **FAIL** (blocking defect found):

| Pillar | What to Inspect Closely |
|--------|-------------------------|
| **1. Correctness & Edge Cases** | Off-by-one, null/empty/zero values, timezone/DST/encoding edges, error propagation, state-machine invariants, broken contracts, partial failure handling. |
| **2. Security & Privacy** | Server-side authn + object-level authz (IDOR/BOLA), input validation, SQL/command/XSS/SSRF/path-traversal sinks, hardcoded or logged secrets/PII, unsafe deserialization, weak crypto, CSRF/CORS. |
| **3. Reliability & SRE** | External I/O timeouts, idempotent retries with backoff+jitter, bounded queues/memory/concurrency, no DB transactions held across network calls, race conditions, resource leaks, graceful shutdown, rollback safety. |
| **4. Clean Code & Maintainability** | Single responsibility, shallow nesting, zero duplicated business rules, minimal diff scope, no dead code/TODOs/commented blocks, clear names, clean top-level imports, no unnecessary abstractions. |
| **5. Data & Performance** | Zero-downtime expand-and-contract migrations, concurrent index builds, `lock_timeout`, N+1 queries, unbounded result sets (`LIMIT`/cursor), hot-loop allocations, missing indexes, write amplification. |
| **6. Tests & Observability** | Deterministic behavior-focused unit tests, real-DB integration tests where SQL matters, regression test for bug fixes, error/auth-failure tests, structured logs with correlation IDs (no PII), bounded metric labels. |

## Step 3: Tag Findings by Severity

Prefix **every** finding with an exact tag and include concrete failure impact + minimal fix:

- **`[blocker]`** — Must fix before merge (bug, security flaw, data loss, breaking contract, migration lock, failing CI).
- **`[major]`** — Strong risk (missing critical test, reliability gap, missing timeout, severe maintainability debt).
- **`[suggestion]`** — Meaningful improvement worth taking or explicitly deferring.
- **`[nit]`** — Minor polish; explicitly non-blocking (skip formatting already handled by linters).
- **`[question]`** — Clarification request where context is missing.

## Output Format

```markdown
## Zero-Defect Review Summary
- **Scope:** `<N files, +X/-Y lines>` | **Verdict:** **APPROVE** | **APPROVE WITH COMMENTS** | **REQUEST CHANGES**

### Pillar Scorecard
| Pillar | Status | Key Note |
|--------|--------|----------|
| 1. Correctness & Edge Cases | PASS / WARN / FAIL | ... |
| 2. Security & Privacy | PASS / WARN / FAIL | ... |
| 3. Reliability & SRE | PASS / WARN / FAIL | ... |
| 4. Clean Code & Maintainability | PASS / WARN / FAIL | ... |
| 5. Data & Performance | PASS / WARN / FAIL | ... |
| 6. Tests & Observability | PASS / WARN / FAIL | ... |

### Findings
1. **`[blocker]`** `path/to/file:42` — **<Concise title>**
   - **Impact:** <Concrete failure or exploit scenario>
   - **Fix:** <Minimal drop-in snippet or exact change>

### Strengths & Follow-Ups
- <1–2 genuine positives worth preserving; optional non-blocking follow-ups>
```

## Anti-Patterns to Avoid

- Rubber-stamping `"LGTM"` on a diff touching auth, migrations, concurrency, or payment paths without inspecting callers and tests.
- Listing formatting/import-order nits while missing an IDOR, N+1 query, or missing timeout.
- Writing vague comments (*"clean this up"*, *"add better error handling"*) with no impact or suggested fix.
- Marking personal style preferences as `[blocker]`.
- Claiming CI or tests passed without actually verifying output.

## Verification

1. Confirm all 6 pillars were explicitly scored and backed by inspected diff hunks.
2. Confirm every finding cites exact `file:line`, severity tag, concrete failure impact, and minimal fix.
3. Confirm final verdict matches findings (`REQUEST CHANGES` if any `[blocker]` remains unresolved).
