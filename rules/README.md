# Engineering Rules

A curated library of **23 modular engineering rules** stored in universal Markdown (`.md`) with clean YAML frontmatter. Every rule is kept strictly between **50 and 165 lines** to protect AI context budgets.

## Scoping Model

- **Always-on (`alwaysApply: true`):** Only [`core/engineering-standards.md`](core/engineering-standards.md) loads unconditionally.
- **Glob-scoped:** Language, API, database, IaC, CI/CD, testing, and docs rules activate only when matching files are touched.
- **On-demand:** Cross-cutting domain and workflow rules load when relevant to the task.

## Quick Install

```bash
# Install all rules for your tool
./scripts/install.sh --tool cursor      --type rules --target /path/to/repo
./scripts/install.sh --tool claude      --type rules --target /path/to/repo
./scripts/install.sh --tool antigravity --type rules --target /path/to/repo
./scripts/install.sh --tool windsurf    --type rules --target /path/to/repo
./scripts/install.sh --tool copilot     --type rules --target /path/to/repo
./scripts/install.sh --tool agents-md   --type rules --target /path/to/repo

# Install one category (core | languages | domains | workflows)
./scripts/install.sh --tool cursor --type rules --category languages --target /path/to/repo

# Install a hand-picked subset
./scripts/install.sh --tool claude --type rules \
  --rules engineering-standards,typescript-nodejs,api-design,security,testing \
  --target /path/to/repo
```

## Catalog (23 Rules)

### Core (`rules/core/`)

| Rule | Apply | Description |
|------|-------|-------------|
| [`engineering-standards.md`](core/engineering-standards.md) | **Always** | Baseline priorities (correctness > security > reliability > maintainability > simplicity), minimal diffs, error handling, and verification discipline. |
| [`structured-reasoning.md`](core/structured-reasoning.md) | On demand | Complexity-gated reasoning protocol for ambiguous, multi-file, architectural, or high-risk tasks. |

### Languages & UI (`rules/languages/`)

| Rule | Globs | Description |
|------|-------|-------------|
| [`java.md`](languages/java.md) | `**/*.java` | Java 21+ LTS: records, sealed types, pattern matching, virtual threads, import hygiene, Lombok/JPA safety, JUnit 5 + AssertJ. |
| [`go.md`](languages/go.md) | `**/*.go`, `**/go.mod` | Go 1.22+: `%w` error wrapping, `context.Context`, `log/slog`, `errgroup` concurrency safety, table-driven tests with `-race`. |
| [`python.md`](languages/python.md) | `**/*.py`, `**/pyproject.toml` | Python 3.12+: modern typing, `uv` + `ruff` + `pyright`/`mypy`, Pydantic v2 boundaries, `asyncio.TaskGroup`, `pytest`. |
| [`typescript-nodejs.md`](languages/typescript-nodejs.md) | `**/*.ts`, `**/*.tsx`, `**/*.mts`, `**/*.cts`, `package.json`, `tsconfig.json` | TypeScript 5.x strict mode & Node.js 22+ LTS: zero `any`, Zod/Valibot boundary parsing, native ESM, `AbortSignal.timeout`, graceful shutdown. |
| [`rust.md`](languages/rust.md) | `**/*.rs`, `Cargo.toml` | Idiomatic Rust: borrowing over cloning, `thiserror`/`anyhow`, panic-free production paths, Tokio async lock safety, `clippy -D warnings`. |
| [`frontend-ui.md`](languages/frontend-ui.md) | `**/*.{tsx,jsx,vue,svelte,css,scss,html}` | React 19 / Vue 3 / semantic HTML first, WCAG 2.2 AA accessibility, Core Web Vitals (`LCP`, `INP`, `CLS`), server vs. client state, Testing Library + Playwright. |

### Domains (`rules/domains/`)

| Rule | Scoping | Description |
|------|---------|-------------|
| [`backend-architecture.md`](domains/backend-architecture.md) | On demand | Module boundaries, timeouts, bounded retries with jitter, idempotency keys, transactional outbox, graceful degradation. |
| [`solutions-architecture.md`](domains/solutions-architecture.md) | On demand | Constraint-first design, boring technology default, trade-off matrices, ADRs, failure modeling, FinOps awareness. |
| [`api-design.md`](domains/api-design.md) | OpenAPI, Swagger, `.proto`, `.graphql` | REST resource modeling, RFC 9457 Problem Details, cursor pagination, backward compatibility, GraphQL DataLoader/depth limits, gRPC rules. |
| [`database.md`](domains/database.md) | `*.sql`, `migrations/**`, `prisma/schema.prisma` | Parameterized SQL, expand-and-contract zero-downtime migrations, concurrent indexes, `EXPLAIN ANALYZE`, transaction isolation. |
| [`security.md`](domains/security.md) | On demand | OWASP Top 10 / ASVS: server-side authn/authz (IDOR prevention), injection/SSRF/XSS defenses, secrets, Argon2id/AES-256-GCM, supply chain. |
| [`cloud-architecture.md`](domains/cloud-architecture.md) | On demand | AWS/GCP/Azure: least-privilege IAM, OIDC workload identity, private networking, multi-AZ RTO/RPO, tagging and FinOps guardrails. |
| [`cicd-kubernetes.md`](domains/cicd-kubernetes.md) | GitHub Actions, GitLab CI, K8s/Helm | SHA-pinned actions, OIDC deploys, script-injection defense, K8s probes, resource bounds, hardened non-root `securityContext`, GitOps. |
| [`infrastructure-as-code.md`](domains/infrastructure-as-code.md) | `*.tf`, `*.tfvars`, `Dockerfile*`, Compose | Terraform/OpenTofu remote locked state, pinned versions, plan-before-apply; multi-stage minimal non-root Docker builds. |
| [`observability-sre.md`](domains/observability-sre.md) | On demand | OpenTelemetry traces/metrics/logs, PII-safe structured JSON logging, RED/USE metrics, cardinality caps, SLOs, symptom-based alerts. |
| [`ai-llm-engineering.md`](domains/ai-llm-engineering.md) | On demand | Evals-first development, validated structured outputs, prompt-injection & tool-use least privilege, fallbacks, token caps, PII scrubbing. |

### Workflows (`rules/workflows/`)

| Rule | Scoping | Description |
|------|---------|-------------|
| [`code-review.md`](workflows/code-review.md) | On demand | Severity-tagged reviews (`[blocker]`, `[major]`, `[suggestion]`, `[nit]`, `[question]`), risk-ordered inspection, concrete fixes. |
| [`testing.md`](workflows/testing.md) | `*test*`, `*spec*`, `__tests__/**` | Behavior-focused assertions, deterministic unit tests, Testcontainers integration tests, mandatory regression tests, AAA pattern. |
| [`debugging-rca.md`](workflows/debugging-rca.md) | On demand | Reproduce -> Minimize -> Hypothesize -> Instrument -> Fix root cause -> Regression test loop. Bans shotgun edits. |
| [`git-workflow.md`](workflows/git-workflow.md) | On demand | Conventional Commits, atomic reviewable commits, focused PRs with verification evidence, safe branch operations. |
| [`documentation.md`](workflows/documentation.md) | `**/*.md`, `docs/**` | Docs-as-code updates, concise READMEs, ADRs, why-focused comments, and verified runnable examples. |

## Adding a Rule

Use [templates/rule-template.md](../templates/rule-template.md), follow [GUIDELINES.md](../GUIDELINES.md), add a row above, and run `./scripts/validate.sh`.
