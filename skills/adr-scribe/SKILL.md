---
name: adr-scribe
description: Creates, formats, and maintains Architecture Decision Records (ADRs) under docs/adr/ with sequential numbering, trade-off analysis, consequences, and superseding links. Use when recording an architectural decision, creating an ADR, documenting a technical trade-off, or superseding an older decision.
---

# ADR Scribe

Keep architectural history crisp, searchable, honest about trade-offs, and linked cleanly so future engineers understand *why* key constraints exist before reversing them.

## When to Write an ADR

Write an ADR for **hard-to-reverse ("one-way door") or cross-cutting decisions**:
- Choosing or replacing a database, broker, framework, language, or cloud primitive.
- Defining service boundaries, API versioning schemes, or auth/security models.
- Accepting a major technical trade-off or intentional deviation from repository standards.

Skip ADRs for trivial local refactors, routine dependency patches, or easily reversible implementation details.

## Workflow

1. **Scan existing ADRs first:** Inspect `docs/adr/` (or `adr/` / `docs/decisions/` — follow existing repo convention). Determine the next sequential 4-digit ID (e.g., `0007`), existing markdown style, and whether any prior ADR overlaps or is being replaced.
2. **Draft concisely (<= 1 page):** Capture the decision and honest trade-offs — not a full design spec or tutorial.
3. **Wire superseding links cleanly:** Never rewrite an accepted ADR's decision silently. When replacing ADR `0003` with `0007`:
   - In `0007`: set `Supersedes: ADR-0003`.
   - In `0003`: update `Status` to `Superseded by [ADR-0007](./0007-new-title.md)` while preserving original context intact.
4. **Update ADR index** (`docs/adr/README.md`) if one exists in the repository.

## Standard ADR Template (`docs/adr/NNNN-kebab-title.md`)

```markdown
# ADR-NNNN: <Short Imperative Decision Title>

- **Status:** Proposed | Accepted | Deprecated | Superseded by [ADR-XXXX](./XXXX-title.md)
- **Date:** YYYY-MM-DD
- **Deciders:** <roles or team>
- **Related:** <RFC/issue links, or "Supersedes [ADR-YYYY](./YYYY-title.md)">

## Context
What forces, constraints, business drivers, and technical facts make a decision necessary now? (Keep neutral and factual.)

## Decision
We will <clear, active-voice choice>.

## Alternatives Considered
| Option | Pros | Cons / Why Rejected |
|--------|------|---------------------|
| Option A (chosen) | ... | ... |
| Option B (simpler baseline) | ... | ... |
| Option C | ... | ... |

## Consequences
### Positive
- <Concrete benefit enabled by this decision>

### Negative / Trade-Offs
- <Honest cost, operational burden, or constraint we accept>

### Revisit Trigger
- <Specific metric, scale threshold, or event that warrants re-evaluating this decision>
```

## Anti-Patterns to Avoid

- Hiding real downsides in Consequences (every architectural choice costs something).
- Writing a 10-page tutorial or pasting implementation code inside an ADR (link to RFC/code instead).
- Editing an `Accepted` ADR silently to change what was originally decided instead of creating a superseding ADR.
- Recording "obvious" local choices as ADRs, burying genuinely important decisions in noise.
- Leaving `Status: Proposed` forever after the decision has already shipped to production.

## Verification

1. Confirm numbering does not collide with existing files in `docs/adr/` (or repo convention directory).
2. Confirm Alternatives Considered includes a simpler baseline and Consequences lists real trade-offs.
3. Confirm any superseded ADR has bidirectional links (`Supersedes` <-> `Superseded by`) and preserves its original text.
4. Confirm ADR index (if present) and relative markdown links resolve cleanly.
