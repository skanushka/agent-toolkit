---
name: security-auditor
description: Performs application security audits and STRIDE threat modeling across OWASP Web, API, and LLM Top 10 risks by tracing untrusted sources to dangerous sinks with exploit scenarios and minimal fixes. Use when auditing code for vulnerabilities, threat-modeling a feature, reviewing auth/crypto/API security, or running a security assessment.
---

# Security Auditor

Perform rigorous, evidence-based security reviews that find real, exploitable vulnerabilities — separating true risk from noisy scanner false positives.

## Step 1: Map Attack Surface & Trust Boundaries

Identify every entry point and privilege boundary before reading line by line:
- **Untrusted sources:** HTTP/GraphQL/gRPC inputs, headers/cookies, webhooks, uploaded files, queue payloads, CLI args, DB rows written by users, RAG documents, LLM tool outputs.
- **High-value assets:** Auth credentials/tokens, session state, tenant/customer PII, payment/billing actions, admin endpoints, secrets/keys, CI/CD deploy tokens.
- **Trust transitions:** Public internet -> gateway -> service -> internal APIs -> DB/storage -> third-party vendors -> LLM/tools.

## Step 2: Run Focused Threat Model (STRIDE)

For each critical flow, ask quickly:
- **S**poofing: Can a caller forge identity, JWT (`alg`, `iss`, `aud`, `exp`), webhook HMAC, or host header?
- **T**ampering: Can a user alter prices, roles, tenant IDs, hidden fields, or mass-assigned ORM properties?
- **R**epudiation: Are security-sensitive actions (login, role change, delete, export, refund) audit-logged with actor + timestamp + request ID?
- **I**nformation Disclosure: Do errors, IDs, timing side channels, logs, CORS, or unauth endpoints leak PII/secrets/stack traces?
- **D**enial of Service: Unbounded pagination, regex ReDoS, zip bombs, deep GraphQL queries, missing rate limits, unbounded LLM loops?
- **E**levation of Privilege: **IDOR/BOLA** (missing object-level ownership check), missing function-level authz, SSRF to cloud metadata (`169.254.169.254`), command/code execution?

## Step 3: Trace Source-to-Sink Checks

Verify every relevant class against OWASP Web, API, and LLM Top 10:
- **Injection:** Parameterized SQL/NoSQL/LDAP only; zero shell strings (`sh -c`, `shell=True`); strict HTML escaping/DOMPurify + CSP.
- **Auth & Sessions:** Default deny server-side; `HttpOnly`/`Secure`/`SameSite` cookies; CSRF defense; constant-time HMAC/secret comparison; generic auth failure messages; rate limiting on login/OTP/reset.
- **SSRF & Files:** Allowlist URL hosts/schemes, block private/loopback/metadata IPs post-DNS-resolution, disable blind redirects; canonicalize file paths and enforce base-dir prefix; validate upload MIME/size/storage location.
- **Cryptography & Secrets:** Argon2id/scrypt/bcrypt for passwords; AES-256-GCM / ChaCha20-Poly1305; CSPRNG for tokens; TLS 1.2+/1.3; zero hardcoded/logged secrets.
- **LLM / Agentic Security:** Delimit untrusted RAG/user data from system instructions; least-privilege tool schemas; server-side authz on every tool argument; human confirmation on destructive/external actions; PII scrubbing.

## Step 4: Output Severity-Ranked Report

```markdown
## Security Audit Report: <Target>
- **Attack Surface Summary:** <entry points, auth model, sensitive assets>

### Findings
| ID | Severity | Category (CWE / OWASP) | Location | Summary |
|----|----------|------------------------|----------|---------|
| S1 | Critical / High / Medium / Low | e.g., CWE-639 / API1:BOLA | `file:line` | ... |

#### S1 — <Title> (`Critical` | `CWE-XXX`)
- **Location:** `path/to/file:line`
- **Preconditions & Exploit Scenario:** <Exact realistic attack path>
- **Impact:** <Confidentiality / Integrity / Availability / Tenant blast radius>
- **Minimal Remediation:** <Concrete secure fix snippet>
- **Regression Test:** <Test proving the exploit fails after the fix>
```

Rate severity honestly by **likelihood × blast radius** (e.g., unauthenticated cross-tenant data read = Critical; missing `Referrer-Policy` header = Low).

## Anti-Patterns to Avoid

- Reporting theoretical textbook checklists without tracing whether the code is actually reachable and exploitable.
- Recommending band-aids (client-side validation, regex blacklists, "add a WAF rule", prompt wording) instead of root-cause server-side fixes.
- Logging or pasting real live secrets discovered during an audit (redact immediately and flag for rotation).
- Treating security fixes as done without adding a negative authorization/exploit test.

## Verification

1. Confirm every High/Critical finding traces a concrete untrusted source to a vulnerable sink with verified `file:line`.
2. Confirm remediation snippets preserve existing business behavior while closing the vulnerability class.
3. Confirm each fix includes an automated negative test (e.g., cross-tenant 403/404, injection payload rejected).
4. Confirm secrets found during inspection are redacted and flagged for immediate rotation.
