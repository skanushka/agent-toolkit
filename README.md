# Agent Toolkit

[![Validate Agent Toolkit](https://github.com/skanushka/agent-toolkit/actions/workflows/validate.yml/badge.svg)](https://github.com/skanushka/agent-toolkit/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Rules](https://img.shields.io/badge/rules-23-brightgreen.svg)](./rules/README.md)
[![Skills](https://img.shields.io/badge/skills-24-purple.svg)](./skills/README.md)
[![Hooks](https://img.shields.io/badge/hooks-6-orange.svg)](./hooks/README.md)

A curated, MIT-licensed, multi-agent engineering toolkit combining **23 lean engineering rules**, **24 procedure-driven skills**, and **6 zero-dependency lifecycle hooks** — authored once in portable formats and installable into **Antigravity**, **Claude Code**, **Cursor**, **Windsurf**, **GitHub Copilot**, and **`AGENTS.md`**.

## Three Pillars: When to Use What

| Pillar | Directory | Count | Purpose | How It Loads |
|--------|-----------|-------|---------|--------------|
| **Rules** | [`rules/`](./rules/README.md) | **23** | Coding standards, language idioms, domain invariants, and guardrails | Always-on (1 rule), glob-scoped, or on demand |
| **Skills** | [`skills/`](./skills/README.md) | **24** | Multi-step workflows, scoring rubrics, templates, and orchestrators | Progressive disclosure (`description` -> full `SKILL.md`) |
| **Hooks** | [`hooks/`](./hooks/README.md) | **6** | Deterministic shell guardrails, auto-formatting, and lifecycle checks | Event-driven (`SessionStart`, `PreToolUse`, `PostToolUse`, `Stop`) |

## Quick Start

```bash
git clone https://github.com/skanushka/agent-toolkit.git
cd agent-toolkit

# Browse all rules, skills, and hooks
./scripts/install.sh --list

# Install the full toolkit (rules + skills + hooks)
./scripts/install.sh --tool antigravity --target /path/to/your-project
./scripts/install.sh --tool claude      --target /path/to/your-project
./scripts/install.sh --tool cursor      --target /path/to/your-project
./scripts/install.sh --tool windsurf    --target /path/to/your-project
./scripts/install.sh --tool copilot     --target /path/to/your-project
./scripts/install.sh --tool agents-md   --target /path/to/your-project

# Install just one pillar
./scripts/install.sh --tool claude --type rules  --category languages --target .
./scripts/install.sh --tool claude --type skills --skills subagent-orchestrator,deep-investigate --target .
./scripts/install.sh --tool antigravity --type hooks --target .
```

### Tool Installation Layout

| Tool | `--tool` | Rules | Skills | Hooks |
|------|----------|-------|--------|-------|
| **Antigravity** | `antigravity` | `.agent/rules/*.md` | `.agent/skills/*/SKILL.md` | `.agent/hooks/scripts/*.sh` + `.agent/hooks.json` |
| **Claude Code** | `claude` | `.claude/rules/*.md` | `.claude/skills/*/SKILL.md` | `.claude/hooks/scripts/*.sh` + `hooks.settings.example.json` |
| **Cursor** | `cursor` | `.cursor/rules/*.mdc` | `.cursor/skills/*/SKILL.md` | `.cursor/hooks/scripts/*.sh` |
| **Windsurf** | `windsurf` | `.windsurf/rules/*.md` | `.windsurf/skills/*/SKILL.md` | `.windsurf/hooks/scripts/*.sh` |
| **GitHub Copilot** | `copilot` | `.github/copilot-instructions.md` | `.github/skills/*/SKILL.md` | `.github/hooks/scripts/*.sh` |
| **Universal** | `agents-md` | `AGENTS.md` | `.agents/skills/*/SKILL.md` | `.agents/hooks/scripts/*.sh` |

## Highlights

### [Rules (`rules/README.md`)](./rules/README.md) — 23 Rules
- **Core (2):** `engineering-standards` (the only `alwaysApply: true` rule), `structured-reasoning`
- **Languages & UI (6):** `java` (21+ LTS), `go` (1.22+), `python` (3.12+), `typescript-nodejs` (TS 5.x / Node 22+), `rust`, `frontend-ui` (React 19 / Vue 3 / WCAG 2.2 AA)
- **Domains (10):** `backend-architecture`, `solutions-architecture`, `api-design` (RFC 9457), `database`, `security` (OWASP/ASVS), `cloud-architecture`, `cicd-kubernetes`, `infrastructure-as-code`, `observability-sre`, `ai-llm-engineering`
- **Workflows (5):** `code-review`, `testing`, `debugging-rca`, `git-workflow`, `documentation`

### [Skills (`skills/README.md`)](./skills/README.md) — 24 Skills
- **Orchestration & Planning:** [`subagent-orchestrator`](./skills/subagent-orchestrator/SKILL.md) (5-dimension scoring -> Tier 1/2/3 model routing), [`implementation-planner`](./skills/implementation-planner/SKILL.md), [`task-breakdown`](./skills/task-breakdown/SKILL.md), [`test-strategy-architect`](./skills/test-strategy-architect/SKILL.md), [`release-notes-writer`](./skills/release-notes-writer/SKILL.md)
- **Architecture, Design & AI:** [`brainstorm-solutions`](./skills/brainstorm-solutions/SKILL.md), [`solution-architect`](./skills/solution-architect/SKILL.md), [`design-doc-writer`](./skills/design-doc-writer/SKILL.md), [`adr-scribe`](./skills/adr-scribe/SKILL.md), [`ai-eval-architect`](./skills/ai-eval-architect/SKILL.md), [`finops-cost-optimizer`](./skills/finops-cost-optimizer/SKILL.md)
- **Code Quality, Security & Audits:** [`zero-defect-reviewer`](./skills/zero-defect-reviewer/SKILL.md) (6-pillar MR/PR scorecard), [`security-auditor`](./skills/security-auditor/SKILL.md) (STRIDE + OWASP Web/API/LLM), [`api-contract-auditor`](./skills/api-contract-auditor/SKILL.md), [`dependency-supply-chain-auditor`](./skills/dependency-supply-chain-auditor/SKILL.md), [`refactor-surgeon`](./skills/refactor-surgeon/SKILL.md)
- **Diagnostics, Performance & Ops:** [`deep-investigate`](./skills/deep-investigate/SKILL.md), [`network-diagnostics`](./skills/network-diagnostics/SKILL.md), [`ci-cd-doctor`](./skills/ci-cd-doctor/SKILL.md), [`sql-query-tuner`](./skills/sql-query-tuner/SKILL.md), [`codebase-archaeologist`](./skills/codebase-archaeologist/SKILL.md), [`migration-strategist`](./skills/migration-strategist/SKILL.md), [`incident-postmortem`](./skills/incident-postmortem/SKILL.md), [`perf-profiler`](./skills/perf-profiler/SKILL.md)

### [Hooks (`hooks/README.md`)](./hooks/README.md) — 6 Hooks
- **PreToolUse Guards:** [`secret-guard.sh`](./hooks/scripts/secret-guard.sh), [`destructive-command-guard.sh`](./hooks/scripts/destructive-command-guard.sh), [`protected-files-guard.sh`](./hooks/scripts/protected-files-guard.sh)
- **PostToolUse / Lifecycle:** [`auto-format.sh`](./hooks/scripts/auto-format.sh), [`session-context.sh`](./hooks/scripts/session-context.sh), [`completion-gate.sh`](./hooks/scripts/completion-gate.sh)
- Ready-to-use configs: [`antigravity.hooks.json`](./hooks/presets/antigravity.hooks.json) and [`claude.settings.json`](./hooks/presets/claude.settings.json)

## Repository Structure

```text
.
├── .github/workflows/validate.yml
├── rules/         # 23 modular engineering rules + rules/README.md
│   ├── core/
│   ├── languages/
│   ├── domains/
│   └── workflows/
├── skills/        # 24 procedure-driven skills + skills/README.md
├── hooks/         # 6 zero-dependency shell hooks, 2 presets + hooks/README.md
│   ├── presets/
│   └── scripts/
├── scripts/
│   ├── install.sh     # Unified multi-tool installer (rules, skills, hooks)
│   └── validate.sh    # Schema, link, syntax, JSON, hook, and install smoke tests
├── templates/
│   ├── rule-template.md
│   ├── skill-template.md
│   └── hook-template.sh
├── CONTRIBUTING.md
├── GUIDELINES.md
├── LICENSE
└── README.md
```

## Contributing & Validation

Read [GUIDELINES.md](./GUIDELINES.md) for authoring standards and [CONTRIBUTING.md](./CONTRIBUTING.md) for the PR workflow. Run the full verification suite locally:

```bash
./scripts/validate.sh
```

## License

Released under the [MIT License](./LICENSE).
