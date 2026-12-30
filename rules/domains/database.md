---
name: database
description: Relational database and migration standards covering parameterized SQL, expand-and-contract zero-downtime migrations, indexing, EXPLAIN ANALYZE, and transaction safety.
category: domains
globs:
  - "**/*.sql"
  - "**/migrations/**"
  - "**/prisma/schema.prisma"
alwaysApply: false
tags: [database, sql, postgres, migrations, performance]
---

# Database & Migrations

Design relational schemas and migrations that preserve data integrity, scale cleanly under production load, and deploy with zero downtime.

## Query Safety & Correctness

- **Always use parameterized queries / prepared statements.** Never interpolate or concatenate untrusted values into SQL strings (including dynamic `ORDER BY` or column names — use an explicit allowlist).
- Select explicit columns instead of `SELECT *` in application code so schema additions never break consumers or waste bandwidth/memory.
- Prevent N+1 queries by batching (`WHERE id = ANY($1)`), using appropriate joins, or DataLoader patterns.
- Bound every query returning multiple rows with `LIMIT`/cursor pagination and set sensible `statement_timeout` and `lock_timeout` values.
- Use exact numeric types (`NUMERIC(p, s)`) for money, `TIMESTAMPTZ` (UTC) for timestamps, and explicit `NOT NULL`, `FOREIGN KEY`, `UNIQUE`, and `CHECK` constraints to enforce invariants at the database layer.

## Zero-Downtime Migrations (Expand & Contract)

Never run destructive or lock-heavy DDL in a single release while old and new app versions run concurrently:

1. **Expand:** Add new columns as **nullable** (or with safe constant defaults that do not rewrite tables on Postgres 11+), add new tables/indexes.
2. **Backfill:** Populate existing rows in bounded, throttled batches (idempotent, resumable) outside long transactions.
3. **Switch:** Deploy app code writing both (or dual-reading with fallback), then switch reads to the new schema.
4. **Contract:** Drop old columns/constraints/tables only in a later release after zero references remain and backups are verified.

- Always build indexes without blocking writes (PostgreSQL: `CREATE INDEX CONCURRENTLY` outside a transaction block; MySQL: `ALGORITHM=INPLACE, LOCK=NONE` or online DDL tool).
- Prefer adding `CHECK` / `FOREIGN KEY` constraints as `NOT VALID` first, then `VALIDATE CONSTRAINT` separately so writes stay unblocked.
- Never edit or delete a migration that has already run in a shared environment — always add a new forward migration.

## Indexing & Performance

- Design **composite indexes** using the equality-first, range/sort-last rule (ESR): equality columns first, then `ORDER BY` / range columns.
- Use **partial indexes** (`WHERE status = 'pending'`) for skewed hot queues and **covering indexes** (`INCLUDE (...)`) for index-only scans on hot paths.
- Inspect actual plans with `EXPLAIN (ANALYZE, BUFFERS)` on realistic data volumes before adding speculative indexes — every index adds write amplification and vacuum/storage overhead.
- Avoid leading-wildcard `LIKE '%term%'` or wrapping indexed columns in functions (`LOWER(email)`) without a matching expression/trigram index.

## Transactions & Integrity

- Keep transactions small and deterministic; acquire row locks in a consistent order to prevent deadlocks.
- Choose isolation levels intentionally (`READ COMMITTED` default; `REPEATABLE READ` / `SERIALIZABLE` or `SELECT ... FOR UPDATE` when preventing lost updates or double-spends) and handle serialization retries.
- Decide explicitly between **soft deletes** (breaks naive unique constraints — use partial unique indexes `WHERE deleted_at IS NULL`) and **hard deletes + audit log** (simpler, GDPR-friendly).

## Anti-Patterns to Avoid

- Running `DROP COLUMN`, `RENAME COLUMN`, or `ALTER COLUMN TYPE` in the same deploy as code expecting the new schema.
- Running `CREATE INDEX` (non-concurrent) on a large active table in production.
- Storing unbounded JSON blobs or comma-separated lists for data you need to query, join, or constrain.
- Using application-level "check-then-insert" instead of a database `UNIQUE` constraint + upsert/conflict handling.
- Storing timestamps without timezone (`TIMESTAMP`) or money as `FLOAT`/`DOUBLE`.

## Verification

1. Test every migration forward on a realistic schema copy (and verify rollback/recovery strategy).
2. Confirm large-table index builds use non-blocking DDL and set `lock_timeout`.
3. Run `EXPLAIN (ANALYZE, BUFFERS)` on new or modified hot-path queries and check for unexpected sequential scans or sort spills.
4. Confirm zero string-interpolated SQL values exist in changed files.
