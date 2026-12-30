---
name: typescript-nodejs
description: Strict TypeScript 5.x and Node.js 22+ LTS standards covering type narrowing, runtime schema validation, native ESM, timeouts, and graceful shutdown.
category: languages
globs:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.mts"
  - "**/*.cts"
  - "**/package.json"
  - "**/tsconfig.json"
alwaysApply: false
tags: [typescript, nodejs, javascript, backend]
---

# TypeScript & Node.js (TS 5.x / Node 22+ LTS)

Write strict, runtime-validated TypeScript targeting Node.js 22+ LTS with native ESM, explicit error handling, and clean resource lifecycle management.

## Strict TypeScript

- Enable and respect strict compiler options: `strict: true`, `noUncheckedIndexedAccess: true`, `exactOptionalPropertyTypes: true`, `verbatimModuleSyntax: true`, and `noImplicitOverride: true`.
- **No `any`.** Use `unknown` for unverified values and narrow with type guards or schema parsers. Avoid non-null assertions (`!`) and unsafe `as` casts unless immediately justified by an invariant.
- Use `import type { Foo }` for type-only imports to keep emitted bundles clean and prevent runtime cycles.
- Model domain states with **discriminated unions** and enforce exhaustiveness with a `never` check helper.
- Use `satisfies` to validate object shapes against a type while preserving literal inference.

## Boundary Validation & Errors

- TypeScript types disappear at runtime. Validate **all** untrusted input (HTTP bodies, query params, env vars, JSON files, webhook payloads) using a schema library already in the repo (e.g., Zod, Valibot, TypeBox).
- Parse and validate environment variables once at startup; fail fast with a clear error listing missing/invalid keys.
- In `catch (err)`, treat `err` as `unknown` and narrow (`err instanceof Error`). Preserve cause chains with `new Error("context", { cause: err })`.
- Never return raw stack traces or internal DB errors in client responses.

## Node.js 22+ LTS Practices

- Prefer native ESM (`"type": "module"`), `node:`-prefixed built-in imports (`import { readFile } from "node:fs/promises"`), native `fetch`, and `node:crypto` / `node:test` where sufficient.
- Always pass timeouts to outbound network calls via `AbortSignal.timeout(ms)` (or combine with `AbortSignal.any`).
- Handle `SIGTERM` and `SIGINT` gracefully: stop accepting new connections, drain in-flight requests within a bounded deadline, close DB/queue clients, then exit cleanly.
- Never block the event loop with synchronous FS/crypto/compression calls (`readFileSync`, `pbkdf2Sync`) on request paths.
- Use structured JSON logging (`pino` or repo logger) with request IDs; never scatter `console.log` in production paths.

## Idiomatic Pattern

```ts
import { z } from "zod";

const CreateOrderSchema = z.object({
  customerId: z.string().uuid(),
  quantity: z.number().int().positive().max(1000),
});

export async function fetchOrderStatus(url: string): Promise<string> {
  const res = await fetch(url, { signal: AbortSignal.timeout(5_000) });
  if (!res.ok) {
    throw new Error(`Order status request failed: HTTP ${res.status}`);
  }
  const data: unknown = await res.json();
  const parsed = z.object({ status: z.string() }).parse(data);
  return parsed.status;
}
```

## Testing

- Use the repo's runner (Vitest, Jest, or `node:test`) with deterministic clocks, isolated mocks, and explicit failure-path tests.
- Validate schema rejection cases (missing fields, wrong types, boundary sizes) as well as happy paths.
- Test abort/timeout and cleanup behavior for async clients.

## Anti-Patterns to Avoid

- Casting `await res.json() as MyType` without runtime validation.
- Silencing compiler errors with `as any`, `// @ts-ignore`, or broad `eslint-disable`.
- Ignoring floating promises (`doAsyncWork()` without `await`, `return`, or explicit error handling).
- Using `enum` when a `as const` object or string literal union is simpler and tree-shakes cleanly.
- Using `new Promise(async (resolve, reject) => ...)` (redundant constructor anti-pattern that swallows rejections).

## Verification

1. Run type-checking (`tsc --noEmit` or project `typecheck` script).
2. Run ESLint/Biome/Prettier checks configured in the repo.
3. Run the test suite covering changed modules.
4. Confirm zero new `any`, `@ts-ignore`, floating promises, or unvalidated `res.json()` casts in the diff.
