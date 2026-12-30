---
name: ai-eval-architect
description: Designs production LLM and agent evaluation suites with versioned golden/adversarial datasets, deterministic vs. LLM-as-a-judge graders, regression gates, and cost/latency tracking. Use when building AI features, tuning prompts or RAG pipelines, comparing models, or replacing manual vibe-checks with rigorous evals.
---

# AI Eval Architect

Replace fragile manual prompt "vibe-checking" with repeatable, version-controlled evaluations that measure accuracy, safety, latency, and cost across every prompt, model, or retrieval change.

## Step 1: Define Failure Modes & Metrics

List the **3–6 concrete ways** this AI feature can fail in production before writing a single eval case:
- **Correctness / Groundedness:** Hallucinated facts, wrong tool arguments, missed constraints, unfaithful RAG citations.
- **Format / Contract:** Invalid JSON, missing fields, truncated output (`finish_reason == "length"`), refusal leakage.
- **Safety / Security:** Prompt injection compliance, leaked system prompt/PII, unauthorized tool call.
- **Efficiency:** Excessive tokens, runaway agent loops, unacceptable p95 latency or cost per request.

Assign each failure mode a **hard pass/fail metric** or continuous score (0–1) with a release threshold.

## Step 2: Build a Stratified Golden Dataset

Start lean (30–50 curated cases beats 500 noisy synthetic rows), committed in version control alongside the prompt:

| Bucket | Share | Purpose |
|--------|-------|---------|
| **Happy-path core** | ~40% | Representative real user requests and expected behaviors |
| **Edge & boundary cases** | ~25% | Empty/huge inputs, ambiguous requests, multilingual/special chars, missing context |
| **Adversarial & injection** | ~20% | Indirect prompt injection in RAG/docs, jailbreaks, unauthorized tool requests, PII bait |
| **Regressions (from prod)** | ~15% | Real anonymized failures converted into permanent guard tests |

Every case stores: `id`, `input` (and fixtures/mocked tool results), `expected` (answer criteria, required/forbidden facts, expected tool calls), `bucket`, and `severity`.

## Step 3: Choose the Cheapest Reliable Grader

Layer graders from **most deterministic to most subjective**:
1. **Deterministic checks (always first):** JSON Schema / Pydantic / Zod parse, regex, exact/normalized match, tool-name + argument assertions, forbidden-string / PII / canary-token checks, latency & token ceilings.
2. **Code-executed verification** (for code/SQL/config generation): compile, lint, run unit tests, execute SQL in sandbox.
3. **LLM-as-a-judge** *(only for subjective quality)*: use a concise binary/rubric prompt, fixed low temperature, explicit scoring criteria, **pairwise A/B with swapped order** (mitigates position bias), and **calibrate against 20+ human-labeled examples** before trusting it in CI.

## Step 4: Compare Variants Rigorously

Record every experiment in a reproducible comparison table:

```markdown
## Eval Run Comparison: <Feature>
| Variant (Model + Prompt Ver) | Pass Rate (Overall) | Adversarial Pass | Schema Valid | p95 Latency | Avg Cost / 1k Req | Verdict |
|------------------------------|---------------------|------------------|--------------|-------------|-------------------|---------|
| Baseline                     | ...%                | ...%             | ...%         | ... ms      | $...              | Ref     |
| Candidate                    | ...%                | ...%             | ...%         | ... ms      | $...              | Ship/Hold |
```

Always inspect **individual regressions** (cases that flipped `PASS -> FAIL`) even when the aggregate score increases.

## Anti-Patterns to Avoid

- Using the exact same model to grade its own open-ended output with vague *"Rate 1–10 how good this is"* prompts.
- Mixing train/tuning examples with your held-out regression eval set (overfitting prompts to test cases).
- Measuring only happy-path accuracy while ignoring prompt injection, truncation, latency, and cost/1k calls.
- Letting live non-deterministic external APIs make eval runs irreproducible (freeze/mock retrieval & tool fixtures).

## Verification

1. Confirm the dataset covers happy path, edge cases, adversarial/injection cases, and production regressions.
2. Confirm deterministic checks run before LLM-as-a-judge and any judge rubric is human-calibrated.
3. Confirm release gates track pass rate, adversarial safety, schema validity, p95 latency, and cost per 1k requests.
