---
name: sql-query-tuner
description: Diagnoses and optimizes slow SQL queries using EXPLAIN (ANALYZE, BUFFERS), ESR composite/partial/covering index design, lock analysis, N+1 elimination, and before/after proof. Use when tuning a slow query, designing database indexes, debugging high DB CPU/locks, or reading an EXPLAIN plan.
---

# SQL Query Tuner

Cut query latency and database load using real execution plans and buffer counts — never guesswork indexes that inflate write costs and still miss the planner.

## Step 1: Gather Real Plan & Context

- Run `EXPLAIN (ANALYZE, BUFFERS)` (PostgreSQL) or `EXPLAIN ANALYZE` (MySQL 8+) on **production-like data volume and skew** (toy 100-row tables lie because seq scans always win).
- Note exact table row counts, existing indexes (`\d+ <table>`), parameter selectivity, call frequency (`calls/sec`), and current latency (`p50`/`p95`/`p99`).
- **Safety:** Wrap mutating queries (`UPDATE`/`DELETE`) in `BEGIN; EXPLAIN (ANALYZE, BUFFERS) ...; ROLLBACK;` so real rows are never altered during analysis.

## Step 2: Diagnose Plan Red Flags

| Red Flag in Plan | What It Means | Primary Remedy |
|------------------|---------------|----------------|
| `Seq Scan` with high `Rows Removed by Filter` | Missing or unusable index (or non-sargable predicate) | Add targeted index; rewrite function-wrapped column predicates |
| Large `estimated rows` vs. `actual rows` gap (>10x) | Stale stats or correlated columns causing bad join choice | Run `ANALYZE <table>`; consider extended statistics (`CREATE STATISTICS`) |
| `Buffers: shared read` huge vs. `hit` | Cold working set or reading way too many heap pages | Narrow `SELECT` columns; add covering/partial index; batch queries |
| `Sort Method: external merge Disk` | `ORDER BY`/`GROUP BY` spilling past `work_mem` | Match index sort order to `ORDER BY`, or tighten `LIMIT`/pagination |
| `Nested Loop` with huge outer × inner | O(N×M) join explosion due to bad estimate or missing join-key index | Index FK/join key; fix stats so planner chooses Hash/Merge Join |
| `OFFSET 50000` scanning & discarding rows | Linear scan cost proportional to page depth | Switch to **keyset / cursor pagination** (`WHERE (created_at, id) < (...)`) |
| High latency **inside app**, fast query plan | **N+1 loop**, connection-pool wait, or lock wait | Batch with `ANY($1)` / join / DataLoader; check `pg_stat_activity` locks |

## Step 3: Design Indexes With the ESR Rule

For composite B-tree indexes, order columns strictly:
1. **E**quality predicates (`=`, `IN` on few values)
2. **S**ort columns (`ORDER BY`, matching direction `ASC`/`DESC`)
3. **R**ange predicates (`>`, `<`, `BETWEEN`)

Extra high-leverage options:
- **Partial index:** `CREATE INDEX CONCURRENTLY ... WHERE status = 'pending'` when queries target a tiny hot subset (keeps index small and writes cheap).
- **Covering index:** `INCLUDE (col1, col2)` to turn hot lookups into **Index Only Scans** (watch visibility-map hygiene).
- **Expression / Trigram index:** `LOWER(email)` or `pg_trgm` GIN only when leading-wildcard `LIKE '%foo%'` is truly unavoidable.

## Step 4: Check Write Amplification & Safe Rollout

- Every new index slows `INSERT`/`UPDATE`/`DELETE`, consumes RAM/disk, and adds VACUUM overhead. Drop duplicate or unused indexes (`pg_stat_user_indexes.idx_scan = 0`) where verified safe.
- Always create production indexes non-blocking: PostgreSQL **`CREATE INDEX CONCURRENTLY`** (outside a transaction block) with `lock_timeout` set.

## Optimization Report Format

```markdown
## SQL Tuning Report: `<query_name>`
- **Bottleneck:** <plan node, actual time, buffers, row skew>
- **Root Cause:** <missing ESR index / non-sargable filter / N+1 / offset scan / stale stats>
- **Change:** <exact SQL rewrite or `CREATE INDEX CONCURRENTLY` DDL>

| Metric | Before | After | Delta |
|--------|--------|-------|-------|
| Execution Time | ... ms | ... ms | ... |
| Shared Hit / Read Buffers | ... | ... | ... |
| Rows Scanned / Returned | ... | ... | ... |

- **Trade-Offs:** <index size, write overhead, migration locking note>
```

## Anti-Patterns to Avoid

- Adding an index on every column in `WHERE` independently without matching query ESR order.
- Wrapping indexed columns in functions (`WHERE DATE(created_at) = '2026-01-01'`) instead of range predicates (`>= '2026-01-01' AND < '2026-01-02'`).
- Running non-concurrent `CREATE INDEX` on a large active table in production.
- Using `EXPLAIN` (without `ANALYZE`) and claiming the query is now fast.

## Verification

1. Confirm `EXPLAIN (ANALYZE, BUFFERS)` shows reduced buffers, time, and rows removed on realistic volume.
2. Confirm query results remain **100% semantically identical** (including NULL handling, sort ties, and duplicates).
3. Confirm index DDL is non-blocking (`CONCURRENTLY`) and write amplification is acceptable.
