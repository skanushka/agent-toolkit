---
name: documentation
description: Technical documentation standards covering docs-as-code, concise READMEs, ADRs, why-focused code comments, and verified runnable examples.
category: workflows
globs:
  - "**/*.md"
  - "**/docs/**"
alwaysApply: false
tags: [documentation, readme, adr, markdown]
---

# Technical Documentation

Write crisp, accurate, scannable documentation that lives alongside the code it describes and earns its maintenance cost.

## Docs-as-Code Principles

- **Update docs in the same PR** as behavior, CLI flag, API contract, config key, or operational changes. Stale docs are worse than missing docs because they actively mislead readers.
- Write for the reader's next action: lead with the answer, command, or contract — not backstory or marketing fluff.
- Prefer **single source of truth**: link to authoritative schemas, OpenAPI specs, or config files rather than duplicating tables that drift out of sync.
- Delete obsolete docs aggressively or mark superseded ADRs/guides clearly with a link to their replacement.

## README Essentials

A repository or service README should answer these questions concisely in order:
1. **What & Why** (1–3 sentences — problem solved and who it's for).
2. **Quick Start** (exact copy-pasteable commands from clone to running/verified state).
3. **Configuration / Usage** (required env vars, CLI options, common workflows).
4. **Architecture / Layout** (short directory map or diagram only if non-obvious).
5. **Development & Testing** (how to run tests, linters, and contribute).

## Architecture Decision Records (ADRs)

Create a lightweight ADR in `docs/adr/NNNN-short-title.md` for significant, hard-to-reverse decisions:
- **Status:** Proposed | Accepted | Superseded by ADR-XXXX
- **Context:** Forces, constraints, and problem statement
- **Decision:** Clear choice made
- **Alternatives Considered:** Brief comparison and why rejected
- **Consequences:** Both positive outcomes and accepted trade-offs/risks

## Code Comments & API Docs

- Explain **why** (invariants, non-obvious edge cases, external quirk links, performance trade-offs) — never narrate what clean code already expresses.
- Document public API contracts: parameters, return values, error conditions, units, nullability, concurrency guarantees, and side effects.
- **Verify every code snippet and command** against real files/tools in the repository; mark illustrative pseudocode explicitly if it cannot be run verbatim.

## Clarity & Formatting

- Use active voice, imperative instructions, descriptive headings, and short paragraphs/lists for scannability.
- Keep line lengths and markdown lint clean; include language tags on every fenced code block.
- Use Mermaid diagrams only when a relationship or sequence is meaningfully clearer visually than in 3 bullets — and validate syntax renders cleanly.

## Anti-Patterns to Avoid

- Writing verbose prose walls, filler intros, or speculative roadmaps that quickly rot.
- Leaving outdated CLI flags, broken relative links, dead file paths, or fictional config examples in READMEs.
- Adding comments like `// increment counter` or restating method signatures in Javadoc/docstrings.
- Creating duplicate wiki pages disconnected from the repository and PR review cycle.
- Editing ADRs silently to rewrite history instead of creating a superseding ADR.

## Verification

1. Confirm all referenced file paths, CLI commands, flags, and relative links resolve accurately.
2. Verify runnable quick-start commands or snippets match current repository behavior.
3. Confirm fenced code blocks have language tags and tables/diagrams render cleanly.
4. Check that outdated docs affected by the change were updated or removed in the same diff.
