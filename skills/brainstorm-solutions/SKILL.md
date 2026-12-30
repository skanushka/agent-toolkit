---
name: brainstorm-solutions
description: Runs a structured divergent-to-convergent engineering brainstorm that generates distinct options, scores trade-offs, eliminates weak candidates, and recommends one path. Use when brainstorming approaches, exploring alternatives, comparing design options, or escaping tunnel vision before coding.
---

# Brainstorm Solutions

Generate genuinely distinct engineering options before locking into the first plausible idea, then converge decisively on one evidence-backed recommendation.

## Workflow

### 1. Frame the Problem & Constraints (Brief)

State in 4–6 bullets before generating ideas:
- **Outcome needed:** What observable problem disappears when this ships?
- **Hard constraints:** Latency, scale, deadline, compliance, team skills, existing stack.
- **Soft preferences:** Maintainability, extensibility, cost ceiling.
- **Non-goals:** What this solution explicitly does *not* need to solve.
- **Current state:** Relevant existing files, libraries, or bottlenecks observed in the repo.

### 2. Diverge — Generate 3–5 Distinct Archetypes

Force structural variety — never list minor parameter tweaks of the same idea:

1. **Minimalist / Deletion Option:** Can we solve this by removing code, reusing an existing feature, configuring a built-in, or doing nothing?
2. **Boring Baseline Option:** Standard, proven pattern using the exact stack and libraries the team already operates.
3. **Incremental / Hybrid Option:** Phased solution delivering 80% of the value in step 1 with a clean extension seam for step 2.
4. **High-Leverage / Structural Option:** Redesign the boundary, data model, or workflow to eliminate the entire class of problem long term.
5. **Contrarian / Buy-vs-Build Option** *(when applicable)*: Offload to a managed service/library, or invert the data flow (push vs. pull, batch vs. stream).

For each option, write: **How it works (2–3 lines)**, **Key strength**, **Biggest risk / failure mode**, and **What would make it wrong**.

### 3. Converge — Score on a Trade-Off Matrix

Rate each option `1` (poor) to `5` (strong) against the actual problem constraints:

| Option | Simplicity | Risk / Blast Radius | Reversibility | Time-to-Value | Long-Term TCO | Fit Score |
|--------|------------|---------------------|---------------|---------------|---------------|-----------|
| Minimalist | | | | | | |
| Boring Baseline | | | | | | |
| Incremental | | | | | | |
| High-Leverage | | | | | | |

Weight the dimensions that matter most to the stated constraints (e.g., reversibility and speed for experiments; risk and TCO for payment/core data paths).

### 4. Kill Weak Options Explicitly

Drop dominated options with a single crisp reason each (e.g., *"Violates p99 budget"*, *"Adds Kafka purely for 50 req/min"*, *"One-way door without proven demand"*).

### 5. Recommend One Clear Path

Deliver a decisive recommendation:
- **Chosen option** and **why it beats the runner-up**.
- **Accepted trade-off** (be honest about what you are giving up).
- **Kill/revisit trigger:** Concrete metric or condition that would cause switching to the runner-up later.
- **Smallest next validation step** (spike, benchmark, prototype, or design doc).

## Anti-Patterns to Avoid

- Listing three flavors of the exact same architecture to create an illusion of choice.
- Skipping the "do nothing / delete / reuse existing" baseline.
- Presenting a balanced pros/cons list with no clear recommendation or kill criteria.
- Ignoring operational burden (who debugs and upgrades this at 03:00?).
- Brainstorming in a vacuum without inspecting what already exists in the codebase.

## Verification

1. Confirm at least 3 structurally distinct options were evaluated (including a minimal/boring baseline).
2. Confirm every hard constraint was checked against the winning option.
3. Confirm one concrete recommendation, accepted trade-off, and next validation step are stated.
