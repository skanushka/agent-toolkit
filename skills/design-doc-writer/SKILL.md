---
name: design-doc-writer
description: Writes concise, review-ready Technical Design Documents (RFCs) grounded in real codebase inspection, with Mermaid diagrams, API/data contracts, risks, rollout, and observability. Use when asked to write a design doc, RFC, technical proposal, or engineering spec.
---

# Design Doc Writer

Produce sharp, evidence-backed Technical Design Documents (RFCs) that reviewers can read in 10 minutes, challenge precisely, and execute without guesswork.

## Pre-Writing Rules

1. **Inspect the codebase first.** Never invent file paths, table names, endpoints, or existing behaviors. Cite verified paths and symbols directly.
2. **Keep it crisp.** Aim for 1–3 screens of dense, structured content — cut corporate fluff and narrate only decisions that matter.
3. **Separate facts from proposals and open questions.** Label unverified assumptions explicitly with `[ASSUMPTION]` or put them in Open Questions.

## Required RFC Structure

```markdown
# RFC: <Concise Title>
- **Status:** Draft | In Review | Approved | Superseded
- **Author / Reviewers:** <names or roles>
- **Target Date / Tracking:** <issue/milestone links>

## 1. Context & Problem Statement
What is broken, missing, or costly today? Include concrete metrics, incident links, or user pain.

## 2. Goals & Non-Goals
- **Goals:** Observable outcomes this design guarantees.
- **Non-Goals:** Explicitly out-of-scope work to prevent scope creep.

## 3. Proposed Design
High-level approach in 1–2 paragraphs, followed by a Mermaid diagram if component interactions or state flows benefit from visualization.

### Key Components & Changes
| Component / File | Change Summary | Owner |
|------------------|----------------|-------|

## 4. API & Data Contracts
Exact request/response schemas, error codes (e.g., RFC 9457), events, or SQL DDL changes. Highlight backward compatibility.

## 5. Alternatives Considered
| Option | Why Rejected / Trade-Off |
|--------|--------------------------|

## 6. Security, Privacy & Compliance
Authn/authz checks (IDOR/tenant isolation), secret handling, PII classification/retention, abuse/rate-limit controls.

## 7. Reliability, Rollout & Rollback
- **Migration strategy:** Expand-and-contract steps (if stateful).
- **Rollout plan:** Feature flag / canary / percentage stages + abort thresholds.
- **Rollback plan:** Exact steps to revert safely without data loss.
- **Failure handling:** Timeouts, retries, idempotency, DLQ/fallbacks.

## 8. Observability
Key SLIs, metrics (bounded labels), structured log events, trace spans, and paging alerts/runbook links.

## 9. Testing Strategy
Unit, integration (real DB/Testcontainers), contract, load, and security test cases verifying goals.

## 10. Open Questions & Decisions Needed
Numbered list of unresolved items with a recommended default and owner.
```

## Review Quality Checklist

Before delivering the RFC, self-review like a skeptical staff engineer:
- Could an engineer start implementing cleanly from this doc without a follow-up guessing session?
- Are all breaking changes, migrations, and rollback paths honest and concrete?
- Is there at least one simpler alternative addressed fairly in Section 5?
- Does every Mermaid diagram match the exact names in Sections 3 and 4?

## Anti-Patterns to Avoid

- Padding sections with generic boilerplate ("We will follow security best practices and add logging").
- Hand-waving schemas as "add necessary columns" instead of writing exact types, constraints, and nullability.
- Omitting Non-Goals (invites unbounded review churn and scope creep).
- Leaving rollback as "revert the PR" when schema mutations or async messages are involved.

## Verification

1. Verify every cited file path, class, table, or endpoint exists in the current repository.
2. Confirm all 10 RFC sections are present and tailored (no placeholder text or vague TBDs).
3. Confirm Mermaid diagram syntax uses supported types (`flowchart`, `sequenceDiagram`, `stateDiagram-v2`, `erDiagram`) with quoted special-character labels.
