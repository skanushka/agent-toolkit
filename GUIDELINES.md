# Authoring Guidelines

Every component in **Agent Toolkit** — rules, skills, and hooks — must be **high-signal, lean, portable, and verifiable**. Context window tokens and tool latency are scarce budgets.

## Rules (`rules/<category>/<name>.md`)

- **Size budget:** **50–165 lines** (enforced by `scripts/validate.sh`). Aim for dense, non-obvious directives with zero roleplay filler.
- **`alwaysApply: true` cap:** At most **2** rules repository-wide (currently only `rules/core/engineering-standards.md`). Everything else uses `globs` or on-demand loading.
- **Required frontmatter:** `name` (matches filename stem), `description` (single crisp sentence), `category` (matches parent folder: `core|languages|domains|workflows`), optional `globs` YAML list, `alwaysApply` (`true|false`), `tags`.
- **Standard sections:** `# Title`, domain directives, optional short `## Idiomatic Pattern`, `## Anti-Patterns to Avoid`, `## Verification`.
- **Template:** [templates/rule-template.md](./templates/rule-template.md).

## Skills (`skills/<name>/SKILL.md`)

- **Size budget:** **60–165 lines** (enforced by `scripts/validate.sh`). Split rarely used deep references into sibling files if a skill grows past that.
- **Required frontmatter:** `name` (matches parent directory name) and `description` (third-person summary + **must contain `"Use when"`** with concrete triggers, because agents see only `name` + `description` before activating the skill).
- **Content standard:** Provide reusable **decision rubrics, scoring tables, ordered phases, copy-ready output templates, anti-patterns, and verification checks** — not generic essays or vague Q&A prompts.
- **Template:** [templates/skill-template.md](./templates/skill-template.md).

## Hooks (`hooks/scripts/<name>.sh`)

- **Zero external dependencies:** Write portable Bash 3.2+ (`#!/usr/bin/env bash`, `set -euo pipefail`) using only standard Unix tools (`grep`, `awk`, `sed`, `git`) so hooks work identically on macOS and Linux without `jq`, Node, or Python.
- **Executable bit:** Every script must be `chmod +x` and pass `bash -n`.
- **Strict JSON output:** Emit valid camelCase JSON on stdout:
  - `PreToolUse`: `{"decision":"allow"}` or `{"decision":"deny","reason":"..."}`
  - `PostToolUse`: `{}` (fail open so edits are never disrupted)
  - `SessionStart`: `{"additionalContext":"..."}` or `{}`
  - `Stop`: `{"systemMessage":"..."}` or `{}`
- **Escape hatches:** Blocking `PreToolUse` guards must expose a clear environment variable override (e.g., `AGENT_TOOLKIT_SKIP_*=1`) and avoid false positives on safe paths like `.env.example`.
- **Functional tests:** Add stdin/stdout assertions for every new hook in `scripts/validate.sh`.
- **Template:** [templates/hook-template.sh](./templates/hook-template.sh).

## Portability Rules

- No company-specific identifiers, ticket prefixes, or proprietary package names.
- No mandatory third-party MCP tool dependencies inside core rules/skills.
- Pin modern language/tool baselines (Java 21+, Go 1.22+, Python 3.12+, TS 5.x / Node 22+, React 19 / Vue 3).
- Update the matching pillar README (`rules/README.md`, `skills/README.md`, or `hooks/README.md`) whenever adding, renaming, or removing an item.
