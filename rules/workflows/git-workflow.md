---
name: git-workflow
description: Git hygiene standards covering Conventional Commits, atomic commits, focused pull requests, verification evidence, and safe branch operations.
category: workflows
alwaysApply: false
tags: [git, commits, pull-requests, workflow]
---

# Git Workflow, Commits & Pull Requests

Keep repository history clean, bisect-friendly, reviewable, and safe for teams to collaborate on.

## Conventional Commits

Use concise, imperative commit subjects following **Conventional Commits**:

```text
<type>(<optional-scope>): <imperative summary>
```

- Common types: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`, `revert`.
- Mark breaking changes with `!` (`feat(api)!: switch pagination to cursor tokens`) and a `BREAKING CHANGE:` footer describing migration.
- Keep the subject line <= 72 characters, no trailing period. Use the body to explain **why** the change is needed, trade-offs, and linked issue/ADR references — not a line-by-line narration of the diff.

## Commit Hygiene

- **Atomic commits:** Each commit should represent one logical, working change that builds and passes tests. Separate mechanical refactors or formatting sweeps from behavioral changes.
- **Inspect before staging:** Check `git status` and `git diff --staged` before committing so debug prints, scratch files, `.env` files, build artifacts, or unintended edits never sneak in.
- Prefer explicit file paths (`git add path/to/file`) over blind `git add -A` / `git add .` when unrelated changes may exist.
- Never commit secrets, credentials, private keys, database dumps, or large unapproved binaries.

## Branch & History Safety

- Never force-push (`git push --force`) or rewrite history on shared/default branches (`main`, `master`, `release/*`). When updating your own feature branch, prefer `--force-with-lease`.
- Never run destructive commands (`git reset --hard`, `git clean -fd`, `git checkout -- .`) that discard uncommitted work unless explicitly requested and confirmed.
- Keep feature branches short-lived and rebased/updated cleanly to minimize merge conflicts.

## Focused Pull Requests

- Aim for small, cohesive PRs reviewers can read thoroughly in one sitting. Split large initiatives behind feature flags or stacked PRs.
- Include a crisp PR description covering:
  - **What & Why:** Problem solved and key design decisions (link issues/ADRs).
  - **Risk & Rollout:** Breaking changes, migrations, feature flags, rollback plan.
  - **Verification:** Exact commands/tests run and their results (plus screenshots for UI changes).
- Address review feedback in clear follow-up commits (or clean fixups before squash-merge) and avoid mixing unrelated cleanup into PR updates.

## Anti-Patterns to Avoid

- Commit messages like `"fix"`, `"wip"`, `"update"`, `"changes"`, or `"address review comments"`.
- Giant monolithic commits mixing dependency upgrades, formatting, refactoring, and a bug fix.
- Committing broken intermediate states with failing tests or merge conflict markers.
- Using `--no-verify` to bypass pre-commit hooks or CI gates without explicit justification.
- Silently amending or force-pushing commits on a branch collaborators are actively pulling.

## Verification

1. Run `git status` and `git diff --staged` to confirm only intended files and clean hunks are included.
2. Confirm commit subjects follow Conventional Commits and accurately describe the change.
3. Confirm tests/linters pass for the committed state before opening or updating a PR.
4. Confirm zero secrets, `.env` files, or stray scratch files appear in the commit diff.
