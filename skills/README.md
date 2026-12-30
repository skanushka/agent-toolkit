# Agent Skills

A collection of **12 high-leverage, procedure-driven skills** (`skills/<name>/SKILL.md`) designed for progressive disclosure — agents only see each skill's name and `description` until the task matches, then load the full workflow on demand.

Every skill focuses on structured engineering judgment (scoring rubrics, trade-off matrices, templates, and verification gates) — no generic Q&A filler.

## Quick Install

```bash
# Install all 12 skills
./scripts/install.sh --tool antigravity --type skills --target /path/to/repo
./scripts/install.sh --tool claude      --type skills --target /path/to/repo
./scripts/install.sh --tool cursor      --type skills --target /path/to/repo
./scripts/install.sh --tool windsurf    --type skills --target /path/to/repo
./scripts/install.sh --tool copilot     --type skills --target /path/to/repo
./scripts/install.sh --tool agents-md   --type skills --target /path/to/repo

# Install selected skills only
./scripts/install.sh --tool claude --type skills \
  --skills subagent-orchestrator,design-doc-writer,implementation-planner,deep-investigate \
  --target /path/to/repo
```

## Catalog (12 Skills)

| Skill | Category | What It Does |
|-------|----------|--------------|
| [`subagent-orchestrator`](subagent-orchestrator/SKILL.md) | Orchestration | Scores subtasks (0–10) across 5 dimensions (ambiguity, blast radius, coupling, reasoning depth, verification cost) to assign **Tier 1 / Tier 2 / Tier 3** models, topology, workspace isolation, and strict delegation briefs. |
| [`brainstorm-solutions`](brainstorm-solutions/SKILL.md) | Ideation | Runs divergent-to-convergent ideation across 3–5 distinct archetypes (minimalist, boring baseline, incremental, high-leverage), scores trade-offs, kills weak options, and recommends one path. |
| [`solution-architect`](solution-architect/SKILL.md) | Architecture | Translates constraints into architecture with back-of-the-envelope capacity math, trust boundaries, consistency models, FMEA failure tables, and FinOps cost drivers. |
| [`design-doc-writer`](design-doc-writer/SKILL.md) | Design | Generates concise, codebase-verified 10-section RFCs with Mermaid diagrams, API/data contracts, alternatives, security, rollout/rollback, and observability. |
| [`implementation-planner`](implementation-planner/SKILL.md) | Planning | Converts requirements or RFCs into dependency-ordered execution plans with exact file edits, per-step verify commands, rollback checkpoints, and stop/re-plan triggers. |
| [`task-breakdown`](task-breakdown/SKILL.md) | Planning | Slices epics into atomic, vertically sliced single-PR tasks with a dependency DAG, parallel tracks, model-tier sizing, and testable acceptance criteria. |
| [`deep-investigate`](deep-investigate/SKILL.md) | Diagnostics | Executes disciplined root-cause analysis: reproduce -> inspect diffs/logs -> minimize/bisect -> ranked falsifiable hypotheses -> targeted instrumentation -> fix + sibling audit. |
| [`codebase-archaeologist`](codebase-archaeologist/SKILL.md) | Discovery | Maps unfamiliar or legacy repos rapidly: manifests, entry points, execution flows, read/write state ownership, implicit invariants, and safe-change seams. |
| [`migration-strategist`](migration-strategist/SKILL.md) | Reliability | Plans zero-downtime expand-and-contract migrations with throttled idempotent backfills, shadow-read parity checks, canary abort gates, and rollback matrix. |
| [`incident-postmortem`](incident-postmortem/SKILL.md) | SRE | Builds blameless postmortems with UTC timelines, quantified user/SLO/error-budget impact, systemic contributing factors, and owned P0/P1 action items. |
| [`perf-profiler`](perf-profiler/SKILL.md) | Performance | Drives evidence-first optimization using realistic baselines, CPU/heap/`EXPLAIN`/trace profiling, Amdahl's Law targeting, and before/after proof. |
| [`adr-scribe`](adr-scribe/SKILL.md) | Governance | Curates `docs/adr/NNNN-title.md` Architecture Decision Records with sequential numbering, trade-off tables, revisit triggers, and bidirectional superseding links. |

## How Skills Pair Together (Example Pipeline)

```text
codebase-archaeologist -> brainstorm-solutions -> solution-architect
  -> design-doc-writer -> adr-scribe -> implementation-planner
  -> task-breakdown -> subagent-orchestrator
```

And for production debugging & operations:

```text
deep-investigate -> perf-profiler / migration-strategist -> incident-postmortem
```

## Subagent Model-Tier Cheat Sheet

From [`subagent-orchestrator`](subagent-orchestrator/SKILL.md):

| Complexity Score | Tier | Model Class | Examples |
|------------------|------|-------------|----------|
| **0–2 / 10** | Tier 1 (Fast / Lite) | Lightweight / fast model | Grepping, summaries, typos, simple lookups |
| **3–6 / 10** | Tier 2 (Balanced) | Workhorse coding model | Features, unit tests, targeted bug fixes, reviews |
| **7–10 / 10** | Tier 3 (Frontier / Reasoning) | Strongest reasoning model | Architecture, security/concurrency RCA, migrations |

Tasks touching **auth, crypto, billing, data deletion, or production migrations** automatically bump +1 tier.

## Adding a Skill

Start from [templates/skill-template.md](../templates/skill-template.md), include `"Use when ..."` trigger phrases in `description`, keep `SKILL.md` between **60 and 165 lines**, list it above, and run `./scripts/validate.sh`.
