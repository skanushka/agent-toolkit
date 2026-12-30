# Agent Skills

A collection of **24 high-leverage, procedure-driven skills** (`skills/<name>/SKILL.md`) designed for progressive disclosure — agents only see each skill's name and `description` until the task matches, then load the full workflow on demand.

Every skill focuses on structured engineering judgment (scoring rubrics, trade-off matrices, diagnostic playbooks, templates, and verification gates) — no generic Q&A filler.

## Quick Install

```bash
# Install all 24 skills
./scripts/install.sh --tool antigravity --type skills --target /path/to/repo
./scripts/install.sh --tool claude      --type skills --target /path/to/repo
./scripts/install.sh --tool cursor      --type skills --target /path/to/repo
./scripts/install.sh --tool windsurf    --type skills --target /path/to/repo
./scripts/install.sh --tool copilot     --type skills --target /path/to/repo
./scripts/install.sh --tool agents-md   --type skills --target /path/to/repo

# Install selected skills only
./scripts/install.sh --tool claude --type skills \
  --skills subagent-orchestrator,zero-defect-reviewer,security-auditor,network-diagnostics \
  --target /path/to/repo
```

## Catalog (24 Skills)

### Orchestration & Planning

| Skill | What It Does |
|-------|--------------|
| [`subagent-orchestrator`](subagent-orchestrator/SKILL.md) | Scores subtasks (0–10) across 5 dimensions (ambiguity, blast radius, coupling, reasoning depth, verification cost) to assign **Tier 1 / Tier 2 / Tier 3** models, topology, workspace isolation, and strict delegation briefs. |
| [`implementation-planner`](implementation-planner/SKILL.md) | Converts requirements or RFCs into dependency-ordered execution plans with exact file edits, per-step verify commands, rollback checkpoints, and stop/re-plan triggers. |
| [`task-breakdown`](task-breakdown/SKILL.md) | Slices epics into atomic, vertically sliced single-PR tasks with a dependency DAG, parallel tracks, model-tier sizing, and testable acceptance criteria. |
| [`test-strategy-architect`](test-strategy-architect/SKILL.md) | Maps high-risk invariants to the cheapest reliable layer (unit, Testcontainers integration, contract, Playwright E2E) and eliminates flaky coverage theater. |
| [`release-notes-writer`](release-notes-writer/SKILL.md) | Reads git commit ranges, diffs, migrations, and config changes to draft audience-ready release notes and `CHANGELOG.md` entries with zero fabricated claims. |

### Architecture, Design & AI Systems

| Skill | What It Does |
|-------|--------------|
| [`brainstorm-solutions`](brainstorm-solutions/SKILL.md) | Runs divergent-to-convergent ideation across 3–5 distinct archetypes (minimalist, boring baseline, incremental, high-leverage), scores trade-offs, kills weak options, and recommends one path. |
| [`solution-architect`](solution-architect/SKILL.md) | Translates constraints into architecture with back-of-the-envelope capacity math, trust boundaries, consistency models, FMEA failure tables, and FinOps cost drivers. |
| [`design-doc-writer`](design-doc-writer/SKILL.md) | Generates concise, codebase-verified 10-section RFCs with Mermaid diagrams, API/data contracts, alternatives, security, rollout/rollback, and observability. |
| [`adr-scribe`](adr-scribe/SKILL.md) | Curates `docs/adr/NNNN-title.md` Architecture Decision Records with sequential numbering, trade-off tables, revisit triggers, and bidirectional superseding links. |
| [`ai-eval-architect`](ai-eval-architect/SKILL.md) | Builds production LLM/agent evaluation suites with stratified golden + adversarial datasets, deterministic vs. calibrated judge graders, and latency/cost release gates. |
| [`finops-cost-optimizer`](finops-cost-optimizer/SKILL.md) | Identifies cloud, Kubernetes, observability, and LLM token cost savings ranked by monthly dollar impact versus reliability risk. |

### Code Quality, Security & Audits

| Skill | What It Does |
|-------|--------------|
| [`zero-defect-reviewer`](zero-defect-reviewer/SKILL.md) | Reviews PRs/MRs and diffs across **6 scored pillars** (Correctness, Security, Reliability, Clean Code, Data & Perf, Tests & Observability) with severity tags, concrete fixes, and merge verdict. |
| [`security-auditor`](security-auditor/SKILL.md) | Runs STRIDE threat modeling and source-to-sink audits across OWASP Web, API, and LLM Top 10 risks with exploit scenarios, minimal fixes, and negative regression tests. |
| [`api-contract-auditor`](api-contract-auditor/SKILL.md) | Audits REST/OpenAPI, GraphQL, and gRPC/Protobuf schemas for breaking changes, RFC 9457 errors, cursor pagination, idempotency, rate limits, and BOLA/authz coverage. |
| [`dependency-supply-chain-auditor`](dependency-supply-chain-auditor/SKILL.md) | Triages lockfile CVEs, container images, licenses, SBOMs, and CI action pinning by **real production reachability** rather than noisy raw alert counts. |
| [`refactor-surgeon`](refactor-surgeon/SKILL.md) | Refactors complex/legacy modules with zero behavioral drift using characterization tests, Extract Pure Core, Branch by Abstraction, and Strangler Fig steps. |

### Diagnostics, Performance & Operations

| Skill | What It Does |
|-------|--------------|
| [`deep-investigate`](deep-investigate/SKILL.md) | Executes disciplined root-cause analysis: reproduce -> inspect diffs/logs -> minimize/bisect -> ranked falsifiable hypotheses -> targeted instrumentation -> fix + sibling audit. |
| [`network-diagnostics`](network-diagnostics/SKILL.md) | Runs bottom-up layered diagnostics across L3 routing/MTU, DNS, TCP ports, TLS/mTLS certs, HTTP/gRPC/CORS/proxies, and Kubernetes networking. |
| [`ci-cd-doctor`](ci-cd-doctor/SKILL.md) | Isolates the first root error in failing GitHub Actions / GitLab CI / container builds, classifies cause, reproduces locally, and hardens determinism. |
| [`sql-query-tuner`](sql-query-tuner/SKILL.md) | Tunes slow SQL with `EXPLAIN (ANALYZE, BUFFERS)`, ESR composite/partial/covering indexes, lock analysis, N+1 elimination, and before/after proof. |
| [`codebase-archaeologist`](codebase-archaeologist/SKILL.md) | Maps unfamiliar or legacy repos rapidly: manifests, entry points, execution flows, read/write state ownership, implicit invariants, and safe-change seams. |
| [`migration-strategist`](migration-strategist/SKILL.md) | Plans zero-downtime expand-and-contract migrations with throttled idempotent backfills, shadow-read parity checks, canary abort gates, and rollback matrix. |
| [`incident-postmortem`](incident-postmortem/SKILL.md) | Builds blameless postmortems with UTC timelines, quantified user/SLO/error-budget impact, systemic contributing factors, and owned P0/P1 action items. |
| [`perf-profiler`](perf-profiler/SKILL.md) | Drives evidence-first optimization using realistic baselines, CPU/heap/`EXPLAIN`/trace profiling, Amdahl's Law targeting, and before/after proof. |

## Recommended Skill Pipelines

```text
# New feature from idea to ship
codebase-archaeologist -> brainstorm-solutions -> solution-architect
  -> design-doc-writer -> adr-scribe -> implementation-planner
  -> task-breakdown -> subagent-orchestrator -> zero-defect-reviewer
  -> release-notes-writer

# Security, quality & production readiness audit
security-auditor + api-contract-auditor + dependency-supply-chain-auditor
  + test-strategy-architect -> zero-defect-reviewer

# Incidents & deep troubleshooting
network-diagnostics / ci-cd-doctor / deep-investigate
  -> sql-query-tuner / perf-profiler / migration-strategist
  -> incident-postmortem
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
