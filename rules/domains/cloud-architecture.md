---
name: cloud-architecture
description: Multi-cloud architecture guidelines (AWS, GCP, Azure) covering least-privilege IAM, workload identity, resilience/RTO-RPO, private networking, and FinOps guardrails.
category: domains
alwaysApply: false
tags: [cloud, aws, gcp, azure, iam, finops]
---

# Cloud Architecture (AWS / GCP / Azure)

Design cloud infrastructure that is secure by default, resilient to zone and dependency failures, cost-visible, and reproducible through code.

## Identity & Access (Least Privilege)

- **Prefer short-lived workload identity over static keys:** AWS IAM Roles / EKS Pod Identity / IRSA, GCP Workload Identity Federation, Azure Managed Identities, and OIDC for CI/CD. Never embed long-lived access keys in images, CI variables, or VMs.
- Scope IAM policies to the **exact actions and resource ARNs/IDs** needed. Eliminate wildcard `*` permissions on production roles.
- Enforce separation of accounts/projects/subscriptions across environments (`dev`, `staging`, `prod`) so a blast radius cannot cross into production.
- Require MFA/SSO and audited break-glass procedures for human production access; disable root/default service accounts.

## Network & Perimeter Security

- Place databases, caches, internal APIs, and worker nodes in **private subnets** with zero public IP addresses.
- Expose public ingress only through managed L7 load balancers / WAF / API gateways with TLS enforced and strict security groups / firewall rules (default deny egress where feasible).
- Use private service endpoints (VPC Endpoints, Private Service Connect, Private Link) to reach managed storage, queues, and secrets without traversing the public internet.
- Protect cloud metadata endpoints (enforce AWS **IMDSv2** hop limit = 1) to mitigate SSRF credential theft.

## Resilience, DR & Data Protection

- Match topology to explicit **RTO/RPO targets**: default to multi-AZ for stateful production workloads; adopt multi-region only when business continuity justifies the cost and replication complexity.
- Enable encryption at rest (KMS/CMEK where compliance requires) and automated, **tested** backups/PITR with cross-account/region copy for critical data.
- Design stateless compute tiers behind autoscaling groups/managed platforms with bounded min/max limits and graceful drain hooks.
- Use managed services (managed Postgres, object storage, serverless queues) where undifferentiated heavy lifting outweighs running self-hosted clusters.

## FinOps & Cost Guardrails

- Apply consistent resource **tagging/labeling** (`env`, `service`, `owner`, `cost-center`, `managed-by`) across all billable resources.
- Configure budget alerts and anomaly detection before launching new workloads.
- Set explicit lifecycle policies on object storage (tiering + expiration) and log groups (retention windows) so storage costs never grow unboundedly.
- Watch hidden cost multipliers: NAT gateway traffic, cross-AZ data transfer, idle load balancers, oversized reserved IOPS, and high-cardinality cloud metrics.

## Anti-Patterns to Avoid

- Long-lived static cloud access keys stored in GitHub/GitLab secrets when OIDC federation is available.
- Running production databases or internal caches in public subnets or with `0.0.0.0/0` ingress.
- Sharing one cloud account/VPC between dev experiments and production customer data.
- Untested backup policies ("backups are enabled" without ever verifying a restore drill).
- Manual console click-ops changes that drift from IaC and cannot be audited or recreated.

## Verification

1. Review IAM policies for least privilege (zero unnecessary `*` actions/resources, no static keys).
2. Confirm private data stores have no public exposure and TLS/encryption at rest are enabled.
3. Verify tagging, backup/retention settings, and estimated cost impact (including egress/NAT).
4. Confirm changes are codified in IaC and match target RTO/RPO requirements.
