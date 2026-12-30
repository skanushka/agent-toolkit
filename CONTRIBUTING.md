# Contributing to Agent Toolkit

Contributions that add sharp rules, unique procedure-driven skills, or reliable zero-dependency hooks are welcome.

## Before You Start

1. Read [GUIDELINES.md](./GUIDELINES.md) for format, portability, and size-budget standards.
2. Start from the matching template:
   - Rules: [templates/rule-template.md](./templates/rule-template.md)
   - Skills: [templates/skill-template.md](./templates/skill-template.md)
   - Hooks: [templates/hook-template.sh](./templates/hook-template.sh)
3. Check the existing pillar READMEs ([rules](./rules/README.md), [skills](./skills/README.md), [hooks](./hooks/README.md)) to avoid duplicating an existing entry.

## Workflow

1. Create a branch from `main` (e.g., `feat/add-swift-rule`, `feat/add-rfc-reviewer-skill`, `fix/secret-guard-pattern`).
2. Implement your change following [GUIDELINES.md](./GUIDELINES.md).
3. Update the relevant pillar README (`rules/README.md`, `skills/README.md`, or `hooks/README.md`) and update root [README.md](./README.md) counts if totals change.
4. For new hooks, add stdin/stdout allow+deny assertions in `scripts/validate.sh` and wire into `hooks/presets/` if appropriate.
5. Run the full verification suite:

   ```bash
   ./scripts/validate.sh
   ```

## PR Checklist

- [ ] Meets line-count, frontmatter, and portability standards in [GUIDELINES.md](./GUIDELINES.md).
- [ ] Matching pillar README updated (`rules/README.md`, `skills/README.md`, or `hooks/README.md`).
- [ ] `./scripts/validate.sh` exits 0 with zero errors (including hook tests and all 6 install targets).
- [ ] Commit messages follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
- [ ] No hardcoded secrets, company-specific identifiers, or stray files.
