---
name: code-review
description: Pragmatic, high-signal code review standards using severity tags, prioritizing correctness and security over nits, and giving concrete suggested fixes.
category: workflows
alwaysApply: false
tags: [code-review, quality, feedback, pr]
---

# Code Review

Deliver thorough, objective, empathetic code reviews that catch real defects early, respect the author's time, and leave the codebase stronger without bikeshedding.

## Review Priority Order

Focus effort from highest risk downward — never drown critical defects in formatting comments:

1. **Correctness & Edge Cases:** Off-by-one errors, null/empty inputs, race conditions, broken state transitions, unhandled errors, subtle contract changes.
2. **Security & Privacy:** Missing server-side authn/authz (IDOR), injection sinks, leaked secrets/PII, unsafe deserialization, SSRF, weak crypto.
3. **Reliability & Data Safety:** Missing timeouts, non-idempotent retries, lock-heavy migrations, transaction leaks, unbounded memory/queries, missing rollback paths.
4. **Architecture & Maintainability:** Scope creep, leaky abstractions, unnecessary complexity, duplicated business rules, breaking API compatibility.
5. **Tests & Observability:** Missing tests for core behavior/failure paths, brittle mocks, missing structured logging/metrics for critical paths.
6. **Readability & Style:** Only flag style issues not already enforced by automated formatters/linters.

## Severity Tags

Prefix every review comment clearly so the author knows what blocks merging:

- **`[blocker]`** — Must fix before merge (bug, security flaw, data loss, broken contract, failing check).
- **`[major]`** — Strongly recommended fix (reliability gap, significant maintainability debt, missing critical test).
- **`[suggestion]`** — Optional improvement worth considering; author decides whether to take it or defer.
- **`[nit]`** — Minor polish or preference; explicitly non-blocking.
- **`[question]`** — Asking for context or rationale rather than asserting a flaw.

## Feedback Quality Standards

- **Critique the code, never the author.** Use direct, respectful, collaborative language ("This query runs inside the loop and will cause N+1 latency" — not "Why didn't you batch this?").
- **Include concrete fixes:** Whenever flagging an issue, explain **why it matters** (concrete failure scenario) and suggest the minimal fix or snippet.
- **Call out what's done well** briefly when genuinely notable (clean decomposition, great regression test, clear migration strategy).
- **Check diff scope:** Ensure unrelated refactors are split out or explicitly justified.
- Never approve code with unresolved `[blocker]` items or unverified claims about failing checks.

## Anti-Patterns to Avoid

- Leaving vague comments like "clean this up" or "this feels wrong" without explaining the risk or fix.
- Nitpicking formatting, import order, or bracket placement that belongs in CI linters/formatters.
- Rewriting the entire PR in review comments according to personal taste when the author's approach is sound.
- Skimming large diffs and rubber-stamping "LGTM" without checking error paths, migrations, or security boundaries.
- Turning minor preferences into blocking comments.

## Verification

1. Confirm every comment carries an accurate severity tag and explains concrete impact.
2. Confirm critical paths (authz, validation, error handling, migrations, concurrency, tests) were actually inspected.
3. End with a clear summary verdict: **Approve**, **Approve with comments**, or **Request changes** (listing exact blockers).
4. Re-verify addressed fixes directly against the updated diff rather than relying on author assurances alone.
