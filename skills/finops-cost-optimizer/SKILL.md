---
name: finops-cost-optimizer
description: Identifies high-leverage cloud, Kubernetes, observability, and AI/LLM cost savings ranked by monthly dollar impact versus engineering risk and effort. Use when reducing cloud bills, optimizing AWS/GCP/Azure spend, cutting LLM token costs, curbing log/metric ingestion, or auditing architecture cost efficiency.
---

# FinOps Cost Optimizer

Cut real waste systematically from biggest bill line items downward — never degrade reliability, security, or latency blindly just to chase tiny compute savings.

## Step 1: Identify Top Cost Drivers (80/20 Rule)

Before suggesting optimizations, rank the top 5 spend categories (from billing exports, IaC, K8s specs, or usage estimates):
1. **Compute & Databases:** Overprovisioned instances, always-on non-prod envs, idle RDS/managed DB tiers, low-utilization K8s requests.
2. **Network & Data Transfer (Hidden #1 Trap):** NAT gateway processing, cross-AZ chatty RPC/Kafka traffic, public egress vs. CDN/VPC endpoints.
3. **Storage & Snapshots:** Unexpired object versions/multipart uploads, unattached EBS/disks, over-provisioned provisioned IOPS, stale backups.
4. **Observability Ingestion:** Verbose `INFO`/`DEBUG` logging in loops, full-body request logs, **high-cardinality metric labels**, 100% tracing of healthchecks, infinite retention.
5. **AI / LLM Spend:** Oversized frontier models used for simple routing/extraction, uncached static system/RAG prefixes, bloated context windows, missing `max_tokens` / loop caps.

## Step 2: Check Quick-Win Levers (High ROI, Low Risk)

| Domain | High-Leverage Lever | Risk |
|--------|---------------------|------|
| **Compute** | Right-size from p95 CPU/mem actuals; ARM/Graviton (`t4g`/`c7g`); scale-to-zero or scheduled sleep for `dev`/`staging` | Low |
| **Network** | Add Gateway VPC Endpoints (S3/DynamoDB/GCS) to bypass NAT; enable topology-aware routing to cut cross-AZ hops | Low |
| **Storage** | S3/GCS lifecycle rules (IA/Glacier/auto-delete temp); clean unattached disks/snapshots; gp2 -> gp3 EBS | Very Low |
| **Observability** | Drop healthcheck/bot traces; sample steady-state 200 OK traces (tail-sample errors 100%); cap log retention (`14–30d` hot); delete unused high-cardinality metrics | Low |
| **AI / LLM** | Tiered model routing (small fast model -> frontier only on hard cases); enable prompt caching for repeated prefixes; trim RAG chunks; batch non-realtime jobs | Low–Med |
| **Commitments** | Savings Plans / Reserved Instances / CUDs *only after* right-sizing steady baseline | Low (post-tuning) |

## Step 3: Inspect Concrete Signals First

- **Kubernetes / Containers:** Compare `resources.requests` vs. actual p95 CPU/memory usage (`kubectl top pods`, Prometheus metrics) — idle headroom often wastes 40–70%.
- **IaC / Cloud:** Check `terraform` / CloudFormation / console exports for NAT Gateways without VPC Endpoints, `gp2` disks, unattached volumes, and log groups missing `retention_in_days`.
- **LLM Endpoints:** Inspect token histograms (input vs. output), cache hit rate, model tier per route, and runaway retry/agent-step counts.

## Step 4: Output Prioritized Savings Plan

```markdown
## FinOps Optimization Plan: <Service / Account>
- **Baseline Monthly Spend (or Top Driver Estimate):** `$<X>/mo`

| Rank | Optimization | Layer | Est. Monthly Savings | Effort | Risk | Guardrail Metric |
|------|--------------|-------|----------------------|--------|------|------------------|
| 1 | ... | Network / DB / LLM / Logs | `$...` or `~X%` | S/M/L | Low/Med | e.g., p99 latency, error rate |

### Deferred / Rejected Ideas
- <Optimization skipped because reliability/migration risk exceeds savings>
```

Label rough estimates honestly as `[ESTIMATE]` whenever exact billing data is unavailable.

## Anti-Patterns to Avoid

- Buying Reserved Instances / Savings Plans on bloated, un-rightsized workloads (locks in waste).
- Eliminating error traces, security audit logs, or multi-AZ prod redundancy just to trim 5%.
- Optimizing $20/mo dev buckets while ignoring $8,000/mo NAT gateway egress or uncached frontier LLM calls.
- Deleting backups or lowering retention below compliance/audit requirements.

## Verification

1. Confirm each recommendation cites concrete config/IaC/usage evidence and pairs with a reliability guardrail metric (p99, error rate, eval score).
2. Confirm non-prod schedules, lifecycle rules, and VPC endpoints do not break disaster recovery or compliance retention.
3. Measure actual spend delta 7–30 days after applying top changes.
