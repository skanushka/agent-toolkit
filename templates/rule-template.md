---
name: your-rule-name
description: One crisp sentence describing when an AI agent should load and apply this rule.
category: domains
# Include `globs` only when this rule applies to specific file patterns; omit otherwise.
globs:
  - "**/*.ext"
alwaysApply: false
tags: [tag1, tag2, tag3]
---

# Rule Title

State the engineering goal in 1–2 direct sentences. Avoid roleplay filler or vague slogans.

## Core Standards

- Lead with concrete, verifiable directives — what the agent must do and why.
- Prefer non-obvious, opinionated best practices where LLMs commonly drift or cut corners.
- Keep each bullet concise and actionable.

## Key Constraints & Edge Cases

- Document security, reliability, compatibility, or performance constraints specific to this domain.
- Call out version baselines explicitly (e.g., Java 21+, Go 1.22+, Python 3.12+).

## Idiomatic Pattern

```text
Include one short, high-signal example only if code communicates the rule better than prose.
```

## Anti-Patterns to Avoid

- List 3–5 specific mistakes AI agents repeatedly make in this domain.
- Explain briefly why each anti-pattern fails in production.
- Avoid duplicating generic advice already covered in `rules/core/engineering-standards.md`.

## Verification

1. List the exact command, linter, or check to run before finishing.
2. Specify what edge case or failure mode to confirm in tests or inspection.
3. Keep verification concrete enough that an agent can actually execute or inspect it.
