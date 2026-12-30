---
name: cicd-kubernetes
description: CI/CD pipeline (GitHub Actions, GitLab CI) and Kubernetes/Helm standards covering pinned actions, OIDC deploys, probes, resource bounds, and hardened securityContext.
category: domains
globs:
  - "**/.gitlab-ci.yml"
  - "**/.github/workflows/*.{yml,yaml}"
  - "**/k8s/**/*.{yml,yaml}"
  - "**/helm/**/*.{yml,yaml}"
  - "**/Chart.yaml"
alwaysApply: false
tags: [cicd, kubernetes, helm, github-actions, gitlab]
---

# CI/CD & Kubernetes

Build fast, reproducible, supply-chain-hardened CI/CD pipelines and resilient, least-privilege Kubernetes workloads.

## CI/CD Pipelines (GitHub Actions / GitLab CI)

- **Pin third-party actions and container images:** Pin GitHub Actions to full 40-char commit SHAs (with version comments) and CI base images to explicit tags/digests — never floating `:latest` or mutable `@main`.
- **Least-privilege permissions:** Declare minimal `permissions:` at workflow/job level (default `contents: read`). Authenticate to cloud providers using **OIDC federation**, never long-lived static credentials.
- **Fast-feedback stage ordering:** Fail fast with cheap checks (lint, format, type-check, unit tests) before slow builds, integration suites, image scans, and deploys.
- Cache package downloads deterministically using lockfile hashes, set explicit job `timeout-minutes` / `timeout`, and cancel obsolete branch runs via `concurrency:`.
- **Prevent script injection** in GitHub Actions: pass untrusted event values (`github.event.issue.title`, branch names) via `env:`, never direct `${{ ... }}` interpolation inside `run:`.
- Separate build/test from deploy jobs, require protected environments/approvals for production, and generate SBOM/vulnerability scans on released artifacts.

## Kubernetes & Helm Standards

- **Never deploy `:latest` images**; deploy immutable version tags or SHA256 digests (`image: repo/app@sha256:...`).
- **Always set `requests` and `limits`** for CPU and memory (verify carefully: memory limits prevent OOM cascade; size CPU limits thoughtfully to avoid latency throttling if cluster policy allows).
- Configure all three probes intentionally:
  - `startupProbe` for slow-starting containers (prevents premature restarts)
  - `readinessProbe` (traffic gate; checks critical local readiness, avoids fragile cascading checks)
  - `livenessProbe` (restart trigger; lightweight, must **not** restart pods just because an external DB flickered)
- **Harden `securityContext`:** `runAsNonRoot: true`, explicit non-zero UID, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true` (with `emptyDir` for `/tmp`), `capabilities.drop: ["ALL"]`, and `automountServiceAccountToken: false` unless the pod calls the K8s API.
- Ensure high availability for critical services: `replicas >= 2`, `PodDisruptionBudget`, topology spread/anti-affinity across zones, and `terminationGracePeriodSeconds` aligned with application shutdown drain.
- Prefer GitOps (Argo CD / Flux) with dry-run/schema validation over ad-hoc manual `kubectl apply`.

## Pattern (Hardened Pod Security Context)

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: ["ALL"]
```

## Anti-Patterns to Avoid

- Interpolating `${{ github.event.pull_request.title }}` directly inside a bash `run:` step (arbitrary command injection).
- Granting `permissions: write-all` or running CI with `privileged: true` containers.
- Liveness probes hitting downstream third-party APIs or heavy DB queries (triggers cluster-wide restart storms).
- Running Kubernetes containers as root, missing `resources`, or storing plaintext secrets in ConfigMaps / Helm values committed to Git.
- Using `kubectl` pipelines without concurrency locking, rollout timeouts, or rollback steps.

## Verification

1. Validate workflow syntax (`actionlint` / GitLab CI Lint) and confirm all third-party actions/images are pinned.
2. Validate Kubernetes/Helm manifests (`helm template` + `helm lint` + `kubeconform` or `kubectl apply --dry-run=client`).
3. Confirm hardened `securityContext`, resource requests/limits, probes, and zero hardcoded secrets.
4. Check pipeline timeouts, concurrency cancellation, and least-privilege `permissions:` blocks.
