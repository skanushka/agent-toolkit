---
name: rust
description: Idiomatic Rust engineering standards covering ownership, thiserror/anyhow error handling, panic-free production code, Tokio async safety, and clippy hygiene.
category: languages
globs:
  - "**/*.rs"
  - "**/Cargo.toml"
alwaysApply: false
tags: [rust, systems, tokio, async]
---

# Rust Engineering

Write safe, idiomatic, panic-free Rust that lets the type system enforce invariants, keeps ownership explicit, and passes `cargo clippy -- -D warnings`.

## Ownership, Types & API Design

- Borrow (`&T`, `&[T]`, `&str`) by default instead of taking owned `String`/`Vec<T>` or inserting `.clone()` solely to silence the borrow checker.
- Use **newtypes** (`struct UserId(Uuid);`) and **type-state** or enums to make invalid states unrepresentable.
- Derive standard traits thoughtfully (`Debug`, `Clone`, `PartialEq`, `Eq`, `Hash`) where appropriate; avoid exposing internal representation details unnecessarily.
- Prefer iterators and combinators when they improve clarity, and plain loops when early returns or error propagation (`?`) read better.
- Restrict `unsafe` to isolated, minimal modules with a mandatory `// SAFETY:` comment documenting every invariant required for soundness.

## Error Handling (Zero Panics in Production)

- Use **`thiserror`** for library crates and domain modules with structured, matchable error enums.
- Use **`anyhow`** (with `.context("...")`) for binary entry points, CLIs, and top-level application wiring.
- **No `.unwrap()`, `.expect()`, or unchecked slice indexing (`items[0]`) on fallible runtime data** in production code. Propagate with `?` or handle explicitly via `match` / `ok_or_else` / `get()`.
- Reserve `expect("invariant reason")` strictly for mathematically guaranteed startup/compile-time invariants (e.g., static validated `Regex`), never for user input, I/O, or network responses.

## Tokio & Async Hygiene

- Never hold a `std::sync::MutexGuard` or `RwLockGuard` across an `.await` point (risks deadlock and breaks `Send`). Release the lock before awaiting, or use `tokio::sync::Mutex` only when locking across `.await` is unavoidable.
- Never run blocking FS I/O or CPU-heavy work directly on an async worker thread; offload via `tokio::task::spawn_blocking`.
- Prefer bounded channels (`mpsc::channel(capacity)`) over unbounded ones to preserve backpressure.
- Use `tokio::time::timeout` around external calls and handle graceful shutdown with `CancellationToken` or `tokio::signal::ctrl_c()`.

## Idiomatic Pattern

```rust
use thiserror::Error;

#[derive(Debug, Error)]
pub enum ParseConfigError {
    #[error("port must be in 1..=65535, got {0}")]
    InvalidPort(u16),
    #[error("missing required field `{0}`")]
    MissingField(&'static str),
}

pub fn validate_port(port: u16) -> Result<u16, ParseConfigError> {
    if port == 0 {
        return Err(ParseConfigError::InvalidPort(port));
    }
    Ok(port)
}
```

## Testing & Observability

- Use `tracing` (`#[tracing::instrument]`, structured fields) rather than `println!` in libraries and services.
- Keep unit tests in `#[cfg(test)] mod tests` alongside modules and integration tests under `tests/`.
- Use doc-tests for public library examples and `proptest` / property tests for parsers and serialization round-trips.

## Anti-Patterns to Avoid

- Reflexively adding `.clone()` everywhere instead of adjusting lifetimes or borrowing.
- Panicking with `.unwrap()` on HTTP responses, JSON parsing, env vars, or channel sends/receives.
- Spawning detached `tokio::spawn` tasks without tracking `JoinHandle`s or cancellation signals.
- Blocking Tokio threads with `std::thread::sleep`, `std::fs`, or heavy synchronous hashing/compression.
- Writing `#[allow(clippy::...)]` without a narrow scope and written justification.

## Verification

1. Run `cargo fmt --check`.
2. Run `cargo clippy --all-targets --all-features -- -D warnings`.
3. Run `cargo test --all-features` (and doc-tests for library crates).
4. Audit any `unsafe`, `unwrap`, `expect`, or new dependency added in `Cargo.toml`.
