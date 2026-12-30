---
name: security
description: Application and infrastructure security standards aligned with OWASP Top 10 and ASVS covering authn/authz, injection defense, secrets, cryptography, and supply chain.
category: domains
alwaysApply: false
tags: [security, owasp, auth, cryptography, appsec]
---

# Security Engineering (OWASP / ASVS)

Apply security by design and defense in depth. Treat every external boundary, user input, and third-party artifact as untrusted until verified.

## Authentication & Authorization

- Enforce **authentication and fine-grained authorization server-side** on every route, RPC, resolver, and background action. **Default deny.**
- Prevent **IDOR / BOLA**: verify the authenticated principal owns or has permission for the exact target object ID — never trust tenant IDs, roles, or prices supplied by the client.
- Use proven auth protocols/libraries (OAuth 2.1/OIDC with PKCE, WebAuthn/passkeys, vetted JWT libs with pinned algorithm allowlists and `iss`/`aud`/`exp` validation). Never roll custom auth or session token schemes.
- Store session cookies with `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`). Protect cookie-authenticated state-changing endpoints against CSRF.
- Rate-limit login, password reset, OTP, token refresh, and expensive public endpoints; return generic errors on auth failures to prevent account enumeration.

## Secrets & Sensitive Data

- **Never hardcode, commit, log, or paste secrets**, API keys, tokens, private keys, or raw credentials in source, tests, URLs, or error messages.
- Load secrets from environment/secret managers (Vault, AWS Secrets Manager, GCP Secret Manager, K8s External Secrets) with short TTLs and rotation paths.
- Minimize PII collection and retention; encrypt sensitive fields at rest, redact them in logs/traces, and classify endpoints returning PII.

## Injection & Boundary Defenses

- **SQL/NoSQL/LDAP:** Parameterized queries only; never concatenate input into query strings.
- **Command injection:** Avoid invoking shells (`sh -c`, `shell=True`). Pass argument arrays directly and validate allowed flags/values.
- **XSS:** Rely on framework output escaping. Sanitize any unavoidable rich HTML with a strict allowlist library (e.g., DOMPurify) and enforce a strict `Content-Security-Policy`.
- **SSRF:** When fetching user-supplied URLs, enforce `https://`, allowlist hosts/ports, resolve DNS and block private/loopback/link-local/metadata IPs (`169.254.169.254`, `10.0.0.0/8`, `127.0.0.0/8`, `::1`), and disable blind redirects.
- **Path traversal:** Canonicalize paths and verify the resolved path stays strictly within the intended base directory before reading/writing.
- **Deserialization:** Avoid unsafe deserializers (`pickle`, Java native serialization, `yaml.load`); parse strictly typed JSON schemas with size limits.

## Cryptography Defaults

- Hash passwords with **Argon2id** (preferred), `scrypt`, or `bcrypt` with appropriate work factors. Never use MD5, SHA-1, or plain SHA-256 for passwords.
- Use **AES-256-GCM** or **ChaCha20-Poly1305** for authenticated symmetric encryption, and TLS 1.3 (1.2 minimum) in transit.
- Generate tokens, salts, and nonces with CSPRNGs (`crypto/rand`, `secrets`, `node:crypto`, `SecureRandom`).
- Compare secrets, HMACs, and webhook signatures using **constant-time comparison** functions.

## Supply Chain & Headers

- Pin dependency versions with lockfiles, audit dependencies in CI, verify checksums/provenance, and remove unused packages.
- Set hardening headers: `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `frame-ancestors`, and explicit CORS allowlists (never `*` with credentials).

## Anti-Patterns to Avoid

- Disabling TLS certificate verification (`verify=False`, `rejectUnauthorized: false`) outside throwaway local debugging.
- Accepting JWTs without checking `alg` (allows `none` / HS256-RS256 confusion) or skipping signature verification.
- Using `Math.random()` / `random.random()` for tokens, reset codes, or IDs meant to be unguessable.
- Leaking stack traces, SQL errors, or internal hostnames in external HTTP responses.
- Granting wildcard IAM permissions (`*`) or exposing internal admin/debug endpoints publicly.

## Verification

1. Run repository secret scanning (e.g., `gitleaks`) and dependency/SAST scans when available.
2. Verify every new/changed endpoint has server-side authn, object-level authz, and input validation tests (including unauthorized/cross-tenant cases).
3. Check the diff for unsafe sinks (`exec`, `eval`, raw SQL, `innerHTML`, unvalidated redirects, disabled TLS).
4. Confirm zero secrets or PII appear in logs, error payloads, or committed fixtures.
