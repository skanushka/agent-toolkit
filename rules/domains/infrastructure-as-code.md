---
name: infrastructure-as-code
description: Terraform/OpenTofu and Docker/Compose standards covering remote locked state, pinned providers, multi-stage minimal images, and non-root containers.
category: domains
globs:
  - "**/*.tf"
  - "**/*.tfvars"
  - "**/Dockerfile*"
  - "**/docker-compose*.{yml,yaml}"
  - "**/compose*.{yml,yaml}"
alwaysApply: false
tags: [terraform, opentofu, docker, iac, containers]
---

# Infrastructure as Code & Containers (Terraform / Docker)

Keep infrastructure declarative, reproducible, minimal, and free of drift or baked-in secrets.

## Terraform / OpenTofu

- **Remote, encrypted, locked state:** Store state in an encrypted backend with versioning and locking (e.g., S3 + native lockfile/DynamoDB, GCS, Terraform Cloud). Never commit `*.tfstate` files.
- **Pin versions explicitly:** Constrain `required_version`, provider versions (`~>`), and module versions (tags or commit SHAs for external modules). Commit `.terraform.lock.hcl`.
- **Keep state blasts small:** Split state by lifecycle and environment (`networking`, `data`, `apps`) rather than one monolithic state covering the whole company.
- **Plan before apply:** Always generate and review `plan` output (in PR CI for shared envs) before `apply`. Never run blind `-auto-approve` against production.
- **No secrets in plain `.tfvars` or state literals:** Mark sensitive variables/outputs `sensitive = true`, remember `sensitive` still stores values in state, and prefer referencing secret managers or ephemeral/write-only attributes (Terraform 1.10+/1.11+) when available.
- Use `prevent_destroy = true` on stateful resources (databases, buckets, KMS keys) and explicit `tags`/`labels` via provider `default_tags`.
- Prefer `for_each` over `count` for keyed resources so removing one item does not destroy and recreate subsequent indexes.

## Dockerfiles

- Use **multi-stage builds** to keep compilers, package managers, and source caches out of the runtime image.
- Base runtime images on minimal, maintained images (**distroless**, `debian-slim`, or pinned Alpine where musl compatibility is verified) pinned by version **and digest** for production.
- Run as a dedicated **non-root `USER`** (never leave production containers running as UID 0).
- Maintain a tight `.dockerignore` (exclude `.git`, `node_modules`, `.venv`, `.env*`, test artifacts, docs) to prevent secret leaks and speed up build context transfers.
- Order layers for cache efficiency: copy lockfiles and install dependencies **before** copying application source code. Use BuildKit cache mounts (`--mount=type=cache`) and secret mounts (`--mount=type=secret`) — never pass secrets via `ARG`/`ENV`.
- Use **exec form** `ENTRYPOINT`/`CMD` (`["./app", "--serve"]`) so `SIGTERM` reaches PID 1 directly instead of being swallowed by `/bin/sh`.

## Docker Compose

- Pin image tags, avoid `privileged: true`, mount local volumes read-only (`:ro`) when write access is unnecessary, and define `healthcheck` + `depends_on: { condition: service_healthy }` for deterministic startup.
- Never commit real `.env` files; commit `.env.example` with placeholder values and bind dev ports to `127.0.0.1:` unless external access is explicitly required.

## Anti-Patterns to Avoid

- Using `count` on a list of subnets/buckets/users where reordering shifts indexes and causes destructive recreation.
- Passing API keys or private registry tokens via Dockerfile `ARG` / `ENV` (permanently leaked in image layer history).
- Installing `curl`, compilers, or debug tools into production runtime images, or using `FROM node:latest`.
- Using shell form `CMD app --flag` (breaks graceful `SIGTERM` shutdown in containers).
- Storing Terraform state locally or granting unrestricted `terraform destroy` pipelines.

## Verification

1. Terraform/OpenTofu: run `terraform fmt -check -recursive`, `terraform validate`, `tflint`/`checkov` (if configured), and review `terraform plan` carefully for unintended replacements/deletions.
2. Docker: lint with `hadolint` (if available), build the image, verify non-root UID (`docker run --rm --entrypoint id <img>`), and scan vulnerabilities (`trivy`/`grype`).
3. Confirm `.dockerignore` excludes `.env*` and `.git`, and zero secrets appear in layers or committed vars.
