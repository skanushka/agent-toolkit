---
name: observability-sre
description: Observability and SRE standards covering OpenTelemetry signals, structured PII-safe logging, RED/USE metrics, cardinality control, SLOs, and actionable alerting.
category: domains
alwaysApply: false
tags: [observability, sre, opentelemetry, logging, slo]
---

# Observability & SRE

Instrument systems so engineers can diagnose novel production failures quickly from signals alone — without guesswork, log spam, or alert fatigue.

## The Three Correlated Signals (OpenTelemetry)

- Instrument services with **OpenTelemetry** (traces, metrics, logs) and propagate W3C `traceparent` context across HTTP, gRPC, and async queue boundaries.
- Attach correlation identifiers (`trace_id`, `span_id`, `request_id`) to structured logs so jumping from an alert -> metric -> trace -> log line takes one step.
- Name spans and metrics consistently following OpenTelemetry semantic conventions (e.g., `http.server.request.duration`).

## Structured Logging

- Emit **structured JSON logs** in production with consistent fields (`timestamp`, `level`, `service`, `env`, `trace_id`, `event`, contextual attributes).
- Use log levels intentionally:
  - `ERROR`: unexpected failure requiring investigation or breaking an operation contract (not expected 4xx user validation errors).
  - `WARN`: degraded state, retry triggered, fallback used, or approaching limit.
  - `INFO`: meaningful business/lifecycle events (startup, shutdown, state transition).
  - `DEBUG`: high-volume diagnostic detail (disabled by default in production).
- **Never log secrets, tokens, auth headers, passwords, full credit cards, or unredacted PII.** Redact centrally in logging middleware/serializers.
- Avoid logging the same error at every stack layer; log once with full context at the boundary handling it.

## Metrics & Cardinality Control

- Track **RED** for services (**R**ate, **E**rrors, **D**uration histograms — prefer p50/p95/p99 over misleading averages) and **USE** for infrastructure (**U**tilization, **S**aturation, **E**rrors).
- **Strictly guard label cardinality.** Keep metric labels bounded (method, route template `/users/:id`, status class, error code). **Never** put `user_id`, `request_id`, raw URLs with IDs, emails, or stack traces into metric labels.
- Add explicit timeouts and queue-depth/saturation metrics on thread pools, DB connection pools, and background workers.

## SLIs, SLOs & Actionable Alerting

- Define user-facing **SLIs** (availability, latency, freshness, correctness) and realistic **SLOs** backed by **error budgets** to guide release velocity vs. reliability work.
- **Alert on symptoms, not causes:** page humans only when user-visible SLO burn rate or critical capacity is immediately threatened — route non-urgent conditions to tickets/dashboards.
- Every paging alert must include: impact summary, dashboard link, and a concise **runbook** URL with first diagnostic steps.
- Tune alert thresholds and `for:` windows to eliminate flapping; silence or delete noisy alerts nobody acts on.

## Anti-Patterns to Avoid

- Unbounded metric labels (`http_requests_total{path="/users/12345", user="alice@example.com"}`) that blow up TSDB memory and billing.
- Paging on-call for high CPU at 03:00 when user latency and error rates are completely healthy.
- Using averages (`avg(latency)`) instead of histograms/percentiles (`p95`/`p99`), hiding tail-latency outages.
- Logging inside tight loops per item or dumping full HTTP request/response bodies containing tokens/PII.
- Shipping a new critical feature with zero metrics, traces, or failure-path visibility.

## Verification

1. Confirm new external calls and critical flows emit metrics/spans with propagated trace context.
2. Inspect sample log output to verify JSON structure, appropriate levels, and zero leaked PII or secrets.
3. Verify every new metric label has strictly bounded cardinality.
4. Confirm any new paging alert reflects user impact and links to a valid dashboard and runbook.
