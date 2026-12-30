---
name: codebase-archaeologist
description: Maps unfamiliar or legacy codebases rapidly by tracing entry points, architecture, state ownership, implicit invariants, coupling hotspots, and safe-change boundaries with verified file citations. Use when onboarding to a repo, exploring an unknown module, assessing legacy code before a refactor, or mapping dependencies.
---

# Codebase Archaeologist

Build an accurate, evidence-backed mental map of an unfamiliar or legacy codebase quickly so downstream planning and edits stay safe and surgical.

## Exploration Sequence

### 1. Orientation (Top-Level Signals)
- List repository structure (depth 2–3, excluding vendored/build dirs).
- Read key manifests and entry docs: `README.md`, `AGENTS.md`, `package.json` / `go.mod` / `pyproject.toml` / `pom.xml` / `Cargo.toml`, `Makefile`, CI workflows (`.github/workflows/`, `.gitlab-ci.yml`).
- Extract exact build, test, lint, typecheck, and local-run commands.
- Check recent `git log -n 20 --oneline` to spot active areas, naming conventions, and recent migrations.

### 2. Trace Real Execution Paths
- Locate true entry points (HTTP servers, CLI commands, queue consumers, cron jobs, main UI bundles).
- Follow 1–2 core user flows end-to-end: `entry -> routing/middleware -> orchestration -> domain -> persistence/external I/O`.
- Identify how config, secrets, authn/authz, errors, logging, and transactions are wired globally.

### 3. Map State Ownership & Implicit Invariants
- Identify every stateful store (DB tables, Redis caches, local files, queues, client stores) and which modules own writes vs. reads.
- Surface **hidden contracts**: naming conventions, reflection/code-gen hooks, feature flags, dual-write paths, cron side effects, and backwards-compatibility shims.
- Flag areas where comments/docs contradict actual code behavior (trust the code and runtime config).

### 4. Identify Hotspots & Safe-Change Boundaries
- Note high-churn or high-coupling files, circular dependencies, missing test coverage, and brittle legacy adapters.
- Distinguish **safe seams** (pure logic, well-tested modules, clear interfaces) from **danger zones** (shared mutable globals, untyped dynamic dispatch, untested migrations, reflection magic).

## Output Format

```markdown
## Codebase Map: <Repo or Module Name>

### Build, Test & Run Commands
- **Install:** `<cmd>`
- **Test:** `<cmd>`
- **Lint / Typecheck:** `<cmd>`

### Runtime Architecture & Flow
<Short summary + Mermaid flowchart if non-obvious>

### Key Directory & Module Responsibilities
| Path | Responsibility | Notes / Coupling |
|------|----------------|------------------|

### Data & External Integrations
| Store / Service | Owner Module | Access Pattern / Gotchas |
|-----------------|--------------|--------------------------|

### Implicit Invariants & Danger Zones
- <Verified invariant or risk with `file:line` citation>

### Recommended First Edits / Safe Seams
- <Where to plug in changes cleanly with minimal blast radius>
```

## Anti-Patterns to Avoid

- Reading every file sequentially instead of following manifests, entry points, and call graphs.
- Describing inferred behavior as fact without citing verified file paths and line numbers.
- Trusting outdated README diagrams over actual source code and CI configs.
- Dumping raw directory listings without explaining responsibilities, state ownership, or risks.

## Verification

1. Confirm every file path, command, symbol, and integration in the map was directly read or executed.
2. Confirm both read/write state ownership and test coverage gaps are explicitly noted.
3. Confirm hidden gotchas (code-gen, reflection, env wiring, CI checks) are surfaced.
