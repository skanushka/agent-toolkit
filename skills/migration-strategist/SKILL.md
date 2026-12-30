---
name: migration-strategist
description: Plans zero-downtime, reversible migrations for database schemas, APIs, frameworks, queues, and infrastructure using expand-and-contract phases, dual-writes, parity checks, and abort gates. Use when migrating a database, renaming/splitting fields, upgrading a major framework, or cutting over live traffic safely.
---

# Migration Strategist

Execute high-risk schema, API, runtime, or infrastructure migrations with zero downtime, continuous rollback safety, and verified data parity before deleting anything old.

## Golden Rule

**Never change both producer and consumer (or drop old state) in a single irreversible deployment.** Always assume old and new code versions run simultaneously during rollout and rollback.

## 5-Phase Expand-and-Contract Playbook

| Phase | Action | State Safety | Rollback Path |
|-------|--------|--------------|---------------|
| **1. Expand** | Add new nullable column/table/endpoint/v2 contract (safe non-blocking DDL: `CONCURRENTLY`, `NOT VALID`). | Old code ignores new artifact cleanly. | Safe no-op; revert app deploy. |
| **2. Dual-Write / Backfill** | Write to both old and new shapes; backfill historical rows in **throttled, idempotent, resumable batches** outside long transactions. | Checksums/counts track drift continuously. | Stop dual-write/backfill; old path remains authoritative. |
| **3. Parity Verify (Shadow Read)** | Read both old & new in shadow mode, log/count mismatches (never fail user requests on shadow diffs), resolve 100% of discrepancies. | Proven equivalence on real traffic. | Turn off shadow-read flag immediately. |
| **4. Cutover** | Flip reads (and then writes) via feature flag/canary (`1% -> 10% -> 50% -> 100%`) with explicit abort thresholds. | Old copy kept warm during bake window. | Flip flag back to old path instantly. |
| **5. Contract** | After bake window with zero errors/old-reader traffic, remove dual-writes, old code, and finally drop old schema/endpoints in a separate release. | Point of no return — backup verified first. | Restore from pre-contract snapshot if needed. |

## Required Migration Plan Sections

```markdown
# Migration Plan: <Name>
- **Target & Scope:** <exact tables, APIs, services, or runtime versions>
- **Data Volume & Lock Risk:** <row count, table size, expected runtime, lock behavior>
- **Compatibility Window:** <min versions/consumers that must coexist>

## Phase-by-Phase Steps
1. **Expand:** <exact DDL/code + lock_timeout/statement_timeout>
2. **Backfill:** <batch size, throttle rate, cursor key, idempotency check, ETA>
3. **Parity Verification:** <exact reconciliation query or shadow metric>
4. **Cutover:** <flag name, ramp stages, bake duration, abort metrics>
5. **Contract:** <preconditions proving zero old consumers + backup check>

## Abort & Rollback Matrix
| Phase | Abort Trigger | Exact Rollback Command / Action | Data Loss Risk |
|-------|---------------|---------------------------------|----------------|
```

## Non-Negotiable Safeguards

- Always set `lock_timeout` and `statement_timeout` on DDL migrations.
- Run PostgreSQL `CREATE INDEX CONCURRENTLY` **outside** a transaction block.
- Keep backfill jobs resumable (checkpoint last processed ID), rate-limited (watch replication lag & DB CPU), and safe to re-run.
- Verify backups/PITR **before** executing Phase 5 (Contract).
- Never mutate or rewrite already-applied migration files; always add forward migrations.

## Anti-Patterns to Avoid

- Running `RENAME COLUMN`, `DROP COLUMN`, or rewriting `ALTER COLUMN TYPE` in one release alongside app code.
- Backfilling millions of rows in one giant `UPDATE` transaction (locks table, bloats WAL, stalls replication).
- Cutting over 100% of traffic without shadow-read parity checks or a feature-flag kill switch.
- Deleting the old column/endpoint immediately after cutover with zero bake window.

## Verification

1. Confirm every DDL step was checked for table locks and tested against a realistic schema clone.
2. Confirm backfill batching, idempotency, lag monitoring, and reconciliation queries are explicit.
3. Confirm every phase lists a concrete abort trigger and reversible rollback action.
4. Confirm Phase 5 (Contract) has explicit proof-of-zero-usage preconditions and a verified backup.
