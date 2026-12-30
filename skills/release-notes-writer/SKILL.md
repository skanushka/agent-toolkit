---
name: release-notes-writer
description: Analyzes git commit ranges, diffs, migrations, config/env changes, and breaking changes to produce accurate, audience-ready release notes and CHANGELOG entries with zero fabricated claims. Use when preparing a release, drafting CHANGELOG.md, summarizing changes between tags, or writing upgrade guides.
---

# Release Notes Writer

Produce crisp, trustworthy, audience-focused release notes directly from real git history and diffs — highlighting breaking changes, upgrade steps, and security fixes first so operators never get surprised during deployment.

## Step 1: Collect Real Evidence (Never Guess)

Inspect the exact range between the previous tag/release and target ref:
```bash
git log --no-merges --oneline <prev-tag>..<target-ref>
git diff --stat <prev-tag>..<target-ref>
```
Specifically scan for **high-impact hidden changes** that commit subjects often omit:
- **Database / schema migrations:** New files under `migrations/`, `prisma/`, `flyway/`, `alembic/` (note expand vs. contract and lock risk).
- **Config & environment variables:** New/renamed/removed env keys, flags, defaults, Helm values, Terraform vars.
- **API / contract changes:** OpenAPI/Swagger, `.proto`, `.graphql`, CLI flag or exit-code changes.
- **Dependency & runtime bumps:** Major version upgrades or minimum runtime changes (Node/Go/Python/Java/Rust).
- **Security fixes:** CVEs, auth/validation hardening, secret handling changes.

## Step 2: Classify & Filter by Reader Value

- **Include:** User-visible features, breaking changes, required upgrade actions, bug fixes users could hit, security fixes, notable performance improvements, deprecations.
- **Group or omit noise:** Skip pure formatting, internal test tweaks, CI churn, and routine non-breaking bumps (unless explicitly requested for an internal audit log).
- Translate commit jargon into **impact language** (e.g., *"Fix timeout handling on payment webhook retries so transient 503s no longer duplicate charges"* instead of *"fix bug in webhook.go"*).

## Step 3: Output Format (Keep a Changelog Style)

```markdown
## [<version>] — YYYY-MM-DD

### Summary
<1–2 concise sentences capturing the headline theme of this release.>

### Breaking Changes
- **<Component/API>:** <What changed, why, and exact before -> after migration step.>

### Upgrade & Rollout Notes
- **Migrations:** <Exact migration step, lock risk, order of deploy.>
- **Config / Env:** <Added/changed/removed keys + defaults.>
- **Rollback:** <Safe revert note if applicable.>

### Added
- <Feature summary (commit/PR ref)>

### Fixed
- <Bug fix & user impact (commit/PR ref)>

### Security
- <Hardening/CVE fix — avoid leaking live exploit details if unpatched elsewhere>

### Deprecated
- <Deprecated API/flag + replacement + target removal version>
```

Omit empty sections cleanly instead of printing `"None"` everywhere (keep `Breaking Changes: None` only if operators explicitly expect confirmation).

## Anti-Patterns to Avoid

- Fabricating features, CVE numbers, or performance numbers not backed by the inspected git diff.
- Dumping raw `git log --oneline` commit lists full of `"wip"`, `"lint"`, and `"fix typo"`.
- Burying a breaking API change or required env variable under bullet 18 of "Other Changes".
- Forgetting to link/cite PR numbers or commit SHAs when traceable from git history.

## Verification

1. Confirm every single bullet traces directly to a real commit, diff hunk, or migration inside `<prev-tag>..<target-ref>`.
2. Confirm migrations, env/config changes, runtime bumps, and breaking changes were explicitly checked in the diff.
3. Confirm empty fluff sections are trimmed and upgrade steps are copy-pasteable and accurate.
