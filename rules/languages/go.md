---
name: go
description: Idiomatic Go 1.22+ engineering standards covering error wrapping, context propagation, slog logging, safe concurrency, and race-tested unit tests.
category: languages
globs:
  - "**/*.go"
  - "**/go.mod"
alwaysApply: false
tags: [go, golang, backend, concurrency]
---

# Go Engineering (Go 1.22+)

Write simple, idiomatic, explicit Go that leans heavily on the standard library, handles every error and goroutine lifecycle intentionally, and passes `golangci-lint` and `go test -race`.

## Idiomatic Design & Structure

- Accept interfaces, return concrete structs. Keep interfaces small (often 1–2 methods) and define them in the **consuming** package, not alongside the implementation.
- Organize entry points in `cmd/`, private application packages in `internal/`, and avoid unnecessary nesting or premature `pkg/` hierarchies.
- Use standard library additions from Go 1.21–1.22+: `log/slog` for structured logging, `slices`/`maps`/`cmp` helpers, `min`/`max`/`clear` builtins, and enhanced `net/http` method+path routing (`mux.HandleFunc("GET /users/{id}", ...)`).
- Keep zero values useful where natural, and avoid `init()` functions and package-level mutable state.
- Use generics only when they remove real duplication across concrete types; do not replace clear concrete signatures with premature type parameters.

## Error Handling & Context

- Handle every returned error immediately. Never discard errors with `_ = err` unless genuinely unreachable and explained in a comment.
- Wrap errors with lower-case context using `%w` (`fmt.Errorf("load user %s: %w", id, err)`), inspect with `errors.Is` / `errors.As`, and combine independent errors with `errors.Join`.
- Pass `context.Context` as the **first** parameter to every function performing I/O, RPC, DB access, or cancellable work. Never store `context.Context` inside a struct.
- Always `defer cancel()` after `context.WithTimeout` / `context.WithDeadline` / `context.WithCancel`.

## Concurrency Safety

- Never spawn a goroutine without defining how it terminates and how its error is collected.
- Prefer `golang.org/x/sync/errgroup` (`errgroup.WithContext`) for coordinated parallel work with cancellation and error propagation.
- Bound fan-out concurrency (`errgroup.SetLimit(n)` or worker pool) instead of spawning unbounded goroutines per input item.
- Keep mutex critical sections small, never perform blocking I/O while holding a lock, and avoid `defer mu.Unlock()` inside loops (extract a helper function).
- Close channels only from the **sender** side, never from receivers.

## Idiomatic Pattern

```go
func fetchProfiles(ctx context.Context, client ProfileClient, ids []string) ([]Profile, error) {
	g, ctx := errgroup.WithContext(ctx)
	g.SetLimit(8)

	results := make([]Profile, len(ids))
	for i, id := range ids {
		g.Go(func() error {
			p, err := client.Get(ctx, id)
			if err != nil {
				return fmt.Errorf("fetch profile %s: %w", id, err)
			}
			results[i] = p
			return nil
		})
	}
	if err := g.Wait(); err != nil {
		return nil, err
	}
	return results, nil
}
```

## Testing

- Write table-driven tests using `t.Run` subtests, `t.Parallel()` when safe, `t.TempDir()`, and `t.Cleanup()` for resource teardown.
- Call `t.Helper()` in test helper functions so failure lines point to the caller.
- Always run tests with `-race` on concurrent packages.
- Add `//go:build integration` tags for tests requiring external databases or services, and write `Benchmark*` / `Fuzz*` tests for hot paths and parsers.

## Anti-Patterns to Avoid

- Swallowing errors or logging **and** returning the same error (log once at the boundary that handles it).
- Using `time.After` inside tight `select` loops (leaks timers until expiry; use `time.NewTimer` and reset/stop it).
- Ignoring `rows.Err()` or forgetting `defer rows.Close()` / `defer resp.Body.Close()` after checking error.
- Using `panic` for recoverable operational errors or user input validation.
- Prematurely creating large "God" interfaces or mocking everything instead of using `httptest.NewServer` and fakes.

## Verification

1. Run `gofmt -l .` (or `gofumpt`) and confirm zero unformatted files.
2. Run `go vet ./...` and `golangci-lint run` (if configured).
3. Run `go test -race -count=1 ./...` for affected packages.
4. Run `go mod tidy` only if dependencies changed, and confirm `go.mod`/`go.sum` stay minimal.
