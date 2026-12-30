---
name: incident-postmortem
description: Builds blameless, evidence-backed incident postmortems with a UTC timeline, quantified SLO/user impact, contributing-factor analysis, and owned preventive action items. Use when writing a postmortem, reviewing a production outage, documenting a SEV incident, or extracting lessons from a failure.
---

# Incident Postmortem

Turn production failures into durable reliability improvements through honest, blameless, timeline-verified analysis — never blame individuals or stop at "human error."

## Blameless Principles

- **Assume people acted reasonably** given the information, tooling, and incentives available at the time.
- Treat *"engineer ran wrong command"* or *"missed a config line"* as a **symptom**, not a root cause. Ask: *what guardrail, default, or feedback loop was missing that allowed a single mistake to cause an outage?*
- Base every claim on verified evidence (logs, metrics, alerts, deploy SHAs, chat timestamps). Mark gaps clearly as `[TO VERIFY]` rather than fabricating times or numbers.

## Required Postmortem Structure

```markdown
# Incident Postmortem: <Short Descriptive Title>
- **Severity:** SEV-1 | SEV-2 | SEV-3
- **Status:** Draft | In Review | Complete
- **Incident Lead / Participants:** <roles/names>
- **Start / Mitigation / Resolution (UTC):** <YYYY-MM-DD HH:MM UTC>
- **Total Duration / Time to Detect (TTD) / Time to Mitigate (TTM):** <minutes>

## 1. Executive Summary
3–5 sentences: what broke, who was impacted, how it was mitigated, and the primary systemic fix.

## 2. Impact
- **User / Business Impact:** affected workflows, error counts, % of traffic, failed orders/jobs.
- **SLO / Error Budget Impact:** % of monthly error budget consumed.
- **Blast Radius:** affected regions, tenants, services, data loss/corruption status (confirm explicitly: yes/no + verification).

## 3. Timeline (UTC)
| Time (UTC) | Event / Action | Source (Alert / Log / Deploy / Comms) |
|------------|----------------|---------------------------------------|
| HH:MM | First anomaly / deploy / trigger | ... |
| HH:MM | Alert fired / customer report | ... |
| HH:MM | Mitigation started / rollback | ... |
| HH:MM | Service recovered & verified | ... |

## 4. Contributing Factors
- **Trigger:** Immediate change or event that initiated the incident.
- **Underlying Systemic Factors:** Missing validation, absent timeout/circuit breaker, lock contention, blind spot in alerts, unclear runbook, etc.
- **Detection & Mitigation Gaps:** Why didn't we catch it sooner or recover faster?

## 5. What Went Well / What Got Lucky
Concrete positives worth preserving (fast canary rollback, clear comms, accurate dashboard) and near-misses worth addressing.

## 6. Action Items
| Priority | Action Item | Type (Prevent / Detect / Mitigate) | Owner | Target Date | Verification Criteria |
|----------|-------------|------------------------------------|-------|-------------|-----------------------|
| P0 | ... | Prevent | @role | YYYY-MM-DD | Test/alert/drill proving fixed |
```

## Action Item Quality Rules

- Every P0/P1 action item must be **specific, owned, time-bound, and verifiable** (no *"Be more careful"* or *"Improve monitoring"*).
- Balance across **Prevent** (guardrails, code fix, tests), **Detect** (SLI/alert), and **Mitigate** (runbook, flag, automated rollback).
- Cap the list to the **highest-leverage 3–7 actions** so items actually ship instead of rotting in a backlog.

## Anti-Patterns to Avoid

- Naming/shaming individuals or listing "operator error" as the final root cause.
- Leaving timelines vague ("around noon", mixed local timezones instead of UTC).
- Creating 25 low-priority wish-list tickets instead of 3–7 concrete reliability fixes.
- Skipping explicit verification of whether data loss or silent corruption occurred.

## Verification

1. Confirm all timestamps are chronological, consistent UTC, and tied to verified sources or flagged `[TO VERIFY]`.
2. Confirm impact covers user experience, duration (TTD/TTM), error budget, and data-integrity status.
3. Confirm every action item has priority, type, owner, due date, and concrete verification criteria.
