---
name: dependency-supply-chain-auditor
description: Audits dependencies, lockfiles, CVEs, licenses, SBOMs, CI actions, and container images by separating reachable production risk from dev-only noise and planning safe minimal upgrades. Use when auditing vulnerabilities, reviewing new packages, investigating CVEs, checking licenses, or hardening software supply chain.
---

# Dependency & Supply-Chain Auditor

Cut real supply-chain exposure without drowning teams in noisy, unreachable scanner alerts or breaking builds with reckless major-version upgrades.

## Step 1: Inventory & Scan

Inspect the repo's exact dependency surface across code, containers, and CI:
- **App dependencies & lockfiles:** `npm audit` / `pnpm audit`, `pip-audit`, `govulncheck`, `cargo audit`, `mvn dependency-check` / `trivy fs .`.
- **Container images & OS layers:** `trivy image <img>` / `grype <img>`.
- **CI/CD actions & images:** Check `.github/workflows/*.yml` and `.gitlab-ci.yml` for mutable tags (`@main`, `:latest`) instead of 40-char commit SHAs or SHA256 digests.
- **SBOM generation** *(for releases)*: `syft` / `cdxgen` (CycloneDX or SPDX).

## Step 2: Triage by Real Exploitability (Not Raw CVSS Alone)

Classify every finding using **reachability + exposure**:

| Priority | Criteria | Action |
|----------|----------|--------|
| **P0 — Immediate** | Exploitable / KEV / Critical CVE in a **reachable production path** (especially unauth input, auth, deserialization, crypto, RCE) | Upgrade/patch/mitigate immediately; rotate secrets if compromised |
| **P1 — Scheduled** | High CVE in runtime dependency, even if partially mitigated | Pin patched version in next planned release |
| **P2 — Hygiene** | Moderate/Low CVE, dev/test-only tool, unreachable code path (e.g., `govulncheck` uncalled symbol) | Batch with routine dependency updates or document accepted exception with expiry |
| **P3 — False Positive** | Explicitly non-applicable (wrong OS/runtime/feature flag off) | Document VEX/suppression rationale + review date — never silently ignore |

## Step 3: Evaluate New or Suspicious Packages

Before approving any newly added dependency:
- **Necessity:** Could 15 lines of stdlib replace an entire dependency tree?
- **Trust & provenance:** Check exact package spelling (typosquatting), maintainer activity, recent ownership transfer, open-source security scorecards, and transitive dependency count.
- **License compatibility:** Flag copyleft licenses (`GPL`, `AGPL`, `SSPL`) or non-commercial restrictions against the project's license (`MIT`, `Apache-2.0`, `BSD`).
- **Install scripts & pinning:** Audit `postinstall` hooks / native binaries, ensure lockfile integrity hashes are committed, and keep versions pinned.

## Step 4: Output Remediation Plan

```markdown
## Supply-Chain Audit: <Repo / Image>
- **Tools Run:** <exact scanner commands & date>
- **Summary:** P0: `<N>` | P1: `<N>` | P2: `<N>` | Unpinned CI/Images: `<N>`

### Actionable Upgrades & Fixes
| Priority | Package / Action | Current -> Target | Reachable? | License | Risk / Breaking Note |
|----------|------------------|-------------------|------------|---------|----------------------|

### Accepted Exceptions / Suppressions (With Expiry)
- `<CVE / Package>` — <Why unreachable/unexploitable + review date>
```

## Anti-Patterns to Avoid

- Running blind `npm audit fix --force` (introduces breaking major upgrades across unrelated packages).
- Treating 100 dev-only transitive alerts identically to 1 reachable unauthenticated RCE in production.
- Using floating GitHub Action tags (`@v4`, `@main`) or `:latest` base images in release pipelines.
- Adding a heavy third-party package for a trivial 5-line helper function.

## Verification

1. Confirm lockfiles stay intact and committed after minimal targeted upgrades.
2. Confirm full test suite + build pass after every dependency bump.
3. Re-run the scanner and verify P0/P1 counts dropped as reported (with zero silent blanket ignores).
