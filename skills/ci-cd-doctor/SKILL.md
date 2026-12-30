---
name: ci-cd-doctor
description: Diagnoses failing GitHub Actions, GitLab CI, and container build pipelines by isolating the first root error, classifying failure cause, reproducing locally, and hardening determinism. Use when a CI pipeline fails, a build breaks only in CI, tests flake in runners, or Docker/deploy jobs error out.
---

# CI/CD Doctor

Diagnose red pipelines quickly from the **first genuine root error** — not the last noisy cleanup line — and leave pipelines faster, pinned, and more deterministic than you found them.

## Step 1: Isolate the First Root Error

1. Pull the failed job trace and **read from the top down to the first non-zero failure** (later steps often emit misleading cascade errors like missing artifacts or skipped uploads).
2. Capture exact context: workflow/job name, commit SHA vs. last green SHA, runner OS/arch, runtime version, exit code (`1`, `137` = OOM killed, `124` = timeout, `126`/`127` = permission/missing binary, `143` = SIGTERM/cancelled).
3. Diff the failing run against the last green run: changed code, changed workflow YAML, lockfile bumps, or floating upstream images/actions.

## Step 2: Classify Failure Mode

| Category | Classic Signals | Typical Fix |
|----------|-----------------|-------------|
| **Deterministic Code / Test** | Repeatable assertion failure, compile/type error | Reproduce locally, fix code or test |
| **Flaky / Timing / Race** | Passes on re-run, port conflict, sleep race, parallel test collision | Fix race/isolation; never mask with blind retries |
| **Env / Version Drift** | Works locally, fails in CI; different Node/Go/Python/Java/OS/TZ/locale | Pin tool versions via lockfile/toolchain config & container tags |
| **Resource / Timeout** | Exit `137` (OOM), `no space left on device`, job timeout | Right-size concurrency/heap (`NODE_OPTIONS`, `-Xmx`), prune cache/layers |
| **Auth / Permissions / Secrets** | `403`, `resource not accessible by integration`, empty secret on fork PR | Check `permissions:` scope, OIDC trust policy, protected branch env rules |
| **Registry / Upstream / Rate Limit** | `429`, `502`/`503`, missing pulled tag, Docker Hub pull limit | Retry transient fetches safely, mirror/cache artifacts, pin immutable digests |

## Step 3: Reproduce & Fix Root Cause

- Run the **exact failing command** locally (matching env vars, CI flags, and pinned runtime/container image) before pushing speculative "maybe CI likes this" commits.
- When the issue is YAML syntax or GitHub Actions injection/expressions, validate locally with `actionlint` (or GitLab CI Lint) first.
- Fix the smallest root cause. **Never** "fix" CI by deleting tests, adding `continue-on-error: true`, disabling linters, or pinning `|| true` onto real checks.

## Step 4: Hardening Check (While You're Here)

Only recommend targeted hardening relevant to the failure:
- Pin GitHub Actions to full 40-char commit SHAs (with version comment) and container images to explicit tags/digests.
- Set explicit `permissions: contents: read` (escalate only per job) and explicit `timeout-minutes`.
- Pass untrusted event fields (`github.event.pull_request.title`, branch names) via `env:` instead of `${{ ... }}` inside `run:` scripts.
- Add `concurrency:` cancellation on non-default branches to stop wasting runner minutes.
- Key dependency caches on lockfile hashes (`package-lock.json`, `poetry.lock`, `uv.lock`, `Cargo.lock`, `go.sum`).

## Diagnosis Output Format

```markdown
## CI/CD Diagnosis: <Pipeline / Job Name>
- **Root Error:** `<exact first error line>` (Exit code: `<N>`)
- **Classification:** Code/Test | Flaky | Env Drift | OOM/Timeout | Auth/Permissions | Upstream
- **Why It Worked Elsewhere:** <delta vs. local or last green run>
- **Fix:** <minimal change to code or workflow>
- **Verification:** <local repro + CI rerun status>
```

## Anti-Patterns to Avoid

- Pushing 5 blind "try fix CI" commits without reproducing or reading the full failed job log.
- Silencing real failures with `continue-on-error: true`, `|| true`, `--no-verify`, or infinite re-runs.
- Fixing a flaky test by raising `sleep()` from 1s to 10s.
- Expanding `permissions:` to `write-all` to resolve a single missing `packages: read` scope.

## Verification

1. Confirm the exact root error (not a cascading failure) was identified and reproduced.
2. Confirm the fix passes locally (or via `actionlint`/dry-run) and in the triggered CI pipeline.
3. Confirm no tests, security checks, or lint gates were weakened or silenced.
