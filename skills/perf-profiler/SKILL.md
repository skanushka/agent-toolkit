---
name: perf-profiler
description: Drives evidence-first performance optimization using reproducible benchmarks, baseline profiling (CPU/heap/EXPLAIN/traces), Amdahl's Law bottleneck targeting, and before/after proof. Use when investigating slow endpoints, high CPU/memory usage, query latency, bundle bloat, or performance regressions.
---

# Performance Profiler

Optimize only what measurements prove is actually slow. One targeted 10x fix on the dominant bottleneck beats twenty speculative micro-optimizations.

## Rule Zero: Measure Before Touching Code

Never accept "this looks slow" as justification for adding caching, complexity, or unsafe optimizations. Establish a repeatable baseline first.

## Workflow

### 1. Define the Target & Workload
- Specify the exact metric and SLA/goal (e.g., *"POST /search p95 from 820ms -> < 200ms at 100 RPS"*, *"RSS under 512MB"*, *"LCP < 2.5s"*).
- Fix a **realistic, repeatable workload** (representative data volume, cardinality, warm vs. cold cache, concurrency level) — tiny toy datasets hide real bottlenecks (`O(n^2)`, missing indexes, GC pressure).

### 2. Capture Baseline Profile
Pick the right instrument for the suspected layer:
- **Distributed / request latency:** OpenTelemetry / trace waterfall (split network vs. DB vs. serialization vs. CPU).
- **Database:** `EXPLAIN (ANALYZE, BUFFERS)` (Postgres) / slow-query log — check seq scans, row misestimates, temp disk spills, N+1 count.
- **CPU / allocations / GC:** Go `pprof`, Python `py-spy`/`memray`, Node `--prof`/clinic/heap snapshot, Java JFR/async-profiler, Rust `perf`/`flamegraph`.
- **Frontend:** Chrome DevTools Performance trace, bundle analyzer, Lighthouse / Web Vitals (`LCP`, `INP`, `CLS`).

### 3. Apply Amdahl's Law
Rank top time/memory consumers by **% of total wall time or allocation volume**:
- Optimize the **#1 dominant term** first. Cutting a 3% helper in half saves only 1.5%; removing an N+1 query taking 72% saves ~60%.
- Check algorithmic & I/O fixes before micro-optimizing code:
  1. Remove unnecessary work / N+1 / duplicate calls / over-fetching
  2. Fix algorithm or data structure (`O(n^2) -> O(n log n)` / `O(n)`)
  3. Add proper DB index / batching / streaming / pagination
  4. Add bounded caching (only with clear invalidation & hit-rate target)
  5. Micro-optimize allocations / hot loops (last resort, benchmarked)

### 4. Change One Variable & Re-Measure
- Apply the minimal fix addressing the dominant bottleneck.
- Re-run the **exact same benchmark** under comparable conditions (note warm-up runs, variance, and sample count).
- Verify **zero correctness regressions** (existing tests + edge cases). If adding cache, test invalidation, cold-start, and thundering-herd behavior.

## Results Report Format

```markdown
## Performance Report: <Target>
- **Workload & Environment:** <data size, concurrency, hardware/runtime>
- **Dominant Bottleneck:** <what profile showed, % of total, file:line or query>
- **Change Made:** <minimal fix + why it beats alternatives>

| Metric | Before | After | Delta |
|--------|--------|-------|-------|
| p50 / p95 / p99 | ... | ... | ... |
| Throughput / Memory / Queries | ... | ... | ... |

- **Trade-Offs / Risks:** <cache staleness, write amplification of new index, complexity>
- **Regression Guard:** <benchmark test, query plan check, or SLO alert>
```

## Anti-Patterns to Avoid

- Adding Redis/in-memory caching to mask a missing index or trivial N+1 query.
- Benchmarking cold 10-row dev datasets and extrapolating linearly to production.
- Chasing 1% micro-optimizations while 80% of latency sits in one unindexed DB call.
- Comparing incompatible before/after runs (different load, warm vs. cold cache, debug vs. release build).
- Keeping a complex optimization that delivers negligible (<5%) measured gain.

## Verification

1. Confirm a reproducible baseline and dominant bottleneck profile were captured **before** editing.
2. Confirm before/after numbers use identical workloads, units, and build modes (e.g., release mode).
3. Confirm correctness tests pass and trade-offs (index write cost, memory, cache invalidation) are noted.
