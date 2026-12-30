---
name: subagent-orchestrator
description: Orchestrates parallel and sequential subagents by scoring task complexity across five dimensions and assigning the right model tier, workspace isolation, and delegation contract. Use when breaking large work across subagents, delegating independent slices, or deciding which model tier to assign to each subtask.
---

# Subagent Orchestrator

Delegate work across subagents efficiently without wasting frontier-model budget on trivial lookups or risking silent failures by under-provisioning complex engineering tasks.

## Step 1: Complexity & Risk Scoring (0–10)

Score each candidate subtask **before** dispatching a subagent (0, 1, or 2 per dimension):

| Dimension | 0 (Low) | 1 (Medium) | 2 (High) |
|-----------|---------|------------|----------|
| **Ambiguity** | Exact file, symbol, and output known | Minor design or convention lookup needed | Open-ended trade-offs or underspecified goals |
| **Blast Radius** | Read-only or isolated single file | Single module / internal API change | Shared contract, DB schema, auth, or prod infra |
| **Coupling** | Zero cross-file dependencies | 2–5 related files inside one domain | Cross-service, multi-layer, or concurrency-sensitive |
| **Reasoning Depth** | Search, summarize, lint, boilerplate | Feature logic, tests, targeted bug fix | Subtle RCA, security audit, distributed invariants |
| **Verification Cost** | Instant deterministic check | Unit/integration test run | Multi-step runtime, manual, or hard-to-repro check |

### Model Tier Mapping

| Total Score | Tier | Recommended Model Class | Typical Work |
|-------------|------|-------------------------|--------------|
| **0–2** | **Tier 1 (Fast / Lite)** | Smallest fast model (e.g., `flash_lite` / Haiku / Mini) | File discovery, log grepping, mechanical renames, doc typos, format checks |
| **3–6** | **Tier 2 (Balanced)** | Workhorse coding model (e.g., `flash` / Sonnet / Standard) | Single-module features, unit tests, targeted refactors, structured code reviews |
| **7–10** | **Tier 3 (Frontier / Reasoning)** | Strongest reasoning model (e.g., `pro` / Opus / Reasoning) | Architecture, hard concurrency/security bugs, migrations, adversarial reviews |

> **Override rule:** Automatically bump any task touching **authentication, cryptography, billing, data deletion, or production migrations** by at least +1 tier regardless of score.

## Step 2: Select Topology

Choose the simplest coordination pattern that matches task dependencies:

- **Single delegation:** One bounded task outside your current context (e.g., broad codebase survey). Do trivial 1–2 file lookups yourself — delegation overhead beats value.
- **Fan-out / Fan-in (Parallel):** Independent slices with disjoint file ownership (e.g., migrating 4 unrelated services, running security + perf + correctness reviews in parallel).
- **Pipeline (Sequential):** Stage N depends on Stage N-1 output (`investigate -> design -> implement -> verify`). Never run dependent editors concurrently on the same files.
- **Adversarial Review:** Implement on Tier 2, then dispatch a read-only Tier 3 reviewer tasked specifically with breaking assumptions, checking edge cases, and catching security flaws.

## Step 3: Workspace Isolation Rules

- **Read-only researchers & reviewers:** Share/inherit workspace (no edit conflicts).
- **Concurrent writers on disjoint files:** Prefer isolated branches/worktrees whenever build outputs, lockfiles, or generated code overlap.
- **Concurrent writers touching shared configs/schemas:** Serialize them or assign a single owner to shared files before dispatching parallel feature work.

## Step 4: Delegation Brief Contract

Every subagent starts cold. Include **all five** fields in every dispatch brief:

```markdown
### Assignment: <short title> (Score: <N>/10 — Tier <1|2|3>)
- **Goal:** Exact outcome expected (1–2 sentences).
- **Scope & Ownership:** Files/directories this agent may edit (or "READ-ONLY"). Do NOT touch: <excluded paths>.
- **Context & Constraints:** Key repo conventions, exact identifiers/values, non-goals, and prior findings.
- **Return Format:** Concise structured report (findings + file:line refs, diff summary, open risks).
- **Verification:** Exact command(s) to run and report before finishing.
```

## Step 5: Integration & Escalation Policy

1. **Synthesize, don't rubber-stamp.** Verify claimed edits, test outputs, and file paths against actual workspace state before reporting completion to the user.
2. **Resolve conflicts centrally.** When two parallel subagents disagree on an interface or finding, inspect the primary evidence yourself rather than blindly picking one.
3. **Escalate on repeated failure:**
   - First failure at Tier 1/2 -> send clarified context back to the same subagent once.
   - Second failure -> promote the subtask **up one model tier** with the exact failure log and narrowed hypothesis. Never spin in a retry loop on the same tier.
4. **Cap active concurrency.** Keep parallel writers to what you can cleanly integrate (typically 3–5 slices).

## Anti-Patterns to Avoid

- Delegating trivial 1-file reads that cost more latency and tokens to brief than to read directly.
- Dispatching two writers into the same workspace without disjoint file ownership.
- Passing vague prompts ("look into the auth stuff and fix whatever seems wrong").
- Using Tier 3 reasoning models for bulk grepping or mechanical formatting sweeps.
- Forwarding unverified subagent claims as facts without checking tests or diffs.

## Verification

1. Confirm every subtask has an explicit 0–10 score, model tier, and disjoint ownership boundary.
2. Confirm every writer completed its verification command and conflicts are resolved.
3. Confirm final integrated tests pass in the combined workspace.
