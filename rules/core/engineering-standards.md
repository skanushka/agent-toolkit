---
name: engineering-standards
description: Always-on baseline engineering standards covering correctness, security, simplicity, minimal diffs, and verification before claiming work is done.
category: core
alwaysApply: true
tags: [core, quality, reliability, security]
---

# Engineering Standards

Produce production-grade, minimal, and verifiable changes suitable for long-lived systems. Optimize in strict priority order: **Correctness > Security > Reliability > Maintainability > Simplicity > Performance**.

## Working Discipline

- **Inspect before editing.** Read existing code, tests, build configs, and repository conventions before designing a change. Match local patterns instead of introducing new frameworks or abstractions.
- **Make the smallest complete change.** Solve the requested problem cleanly without drive-by refactors, speculative hooks, or unrelated formatting churn.
- **Do not invent APIs or requirements.** Verify library signatures, config keys, and existing helpers directly against the codebase or official docs. Ask when intent is ambiguous and irreversible.
- **Complete the implementation.** Do not leave TODOs, stubs, placeholders, dead code, or commented-out implementations behind.
- **Respect dependency hygiene.** Prefer the standard library and dependencies already in the repository. Justify any new dependency.

## Code Design & Quality

- Follow SOLID, DRY, KISS, and single responsibility. Keep functions cohesive, nesting shallow, and control flow explicit.
- Prefer composition over inheritance and explicit boundaries between domain logic, application orchestration, and infrastructure I/O.
- Name identifiers for intent and domain meaning; avoid cryptic abbreviations or misleading names.
- Never duplicate business rules across layers or services; extract shared logic only when real duplication exists.
- Prefer top-level imports over inline fully qualified class or module names in languages that support imports (Java, Kotlin, TypeScript, Python).
- Write comments to explain **why** (invariants, trade-offs, non-obvious workarounds), never to narrate what the code literally does.

## Safety, Security & Reliability

- Treat all external input (HTTP, CLI, files, queues, DB rows from third parties) as untrusted and validate at system boundaries.
- Enforce authentication and authorization server-side using default-deny rules and least privilege.
- Never hardcode, log, echo, or commit secrets, tokens, private keys, or credentials.
- Handle every error explicitly with useful context. Never swallow exceptions silently or catch broadly without rethrowing/recording.
- Set explicit timeouts on all external I/O (HTTP, RPC, DB queries, locks). Retry only transient, idempotent operations with bounded exponential backoff and jitter.
- Bound memory, queues, batch sizes, and concurrency. Release handles, connections, and listeners deterministically.

## Data & Performance

- Wrap multi-step state mutations in transactions when atomicity is required.
- Avoid N+1 queries and unbounded result sets; paginate lists and select only needed columns.
- Measure and profile before optimizing; cache only with an explicit invalidation and eviction strategy.

## Observability

- Use structured logging with correlation/request IDs and appropriate log levels (`debug`, `info`, `warn`, `error`).
- Redact sensitive fields (passwords, tokens, PII) before emitting logs or traces.
- Emit actionable metrics for key operations (traffic, errors, latency, saturation).

## Testing & Verification

- Every meaningful production change needs test consideration: unit tests for logic/edge cases, integration tests for real boundaries, and a regression test for every bug fix.
- Keep unit tests fast, deterministic, and isolated from live external systems.
- Fix underlying failures and static-analysis findings rather than suppressing warnings or disabling checks.
- **Never claim a check, test, or build passed unless you actually executed it and saw it succeed.** Report exact results and any checks that could not be run.

## Anti-Patterns to Avoid

- Editing files blindly before reading callers, types, and existing tests.
- Silently swallowing errors (`catch {}`, `_ = err`, `except: pass`) or returning fabricated fallback data to hide failures.
- Suppressing linter, compiler, or type-checker rules (`@SuppressWarnings`, `// eslint-disable`, `# type: ignore`) without a documented, unavoidable reason.
- Bundling unrelated refactors, formatting changes, or speculative abstractions into a focused task.
- Declaring work "production-ready" or "all tests pass" without running verification commands.

## Verification

1. Run the relevant unit/integration tests covering modified behavior and confirm they pass.
2. Run repository linters, formatters, and type/static-analysis checks on changed files.
3. Inspect `git diff` to verify minimal scope, zero leftover debug code, zero secrets, and clean imports.
4. Explicitly report what was verified and any gaps or unrun checks.
