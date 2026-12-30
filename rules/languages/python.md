---
name: python
description: Modern Python 3.12+ standards covering strict typing, uv/ruff tooling, Pydantic v2 boundaries, structured async, and pytest best practices.
category: languages
globs:
  - "**/*.py"
  - "**/pyproject.toml"
alwaysApply: false
tags: [python, typing, asyncio, pytest]
---

# Python Engineering (Python 3.12+)

Write clean, explicit, strictly typed Python 3.12+ using modern standard tooling (`uv`, `ruff`, `pyright`/`mypy`, `pytest`) and safe boundary validation.

## Modern Typing & Data Modeling

- Use modern built-in generics and union syntax (`list[str]`, `dict[str, int]`, `str | None`, `type UserId = int`). Avoid legacy `typing.List`, `typing.Optional`, and bare `Any`.
- Use `Protocol` for structural interfaces, `TypedDict` for structured dicts, and `@dataclass(frozen=True, slots=True)` for lightweight immutable domain objects.
- Use **Pydantic v2** (`BaseModel`, `model_validate`, `ConfigDict(frozen=True)`) at untrusted boundaries (HTTP requests, JSON configs, queue messages, LLM outputs).
- Never use mutable default arguments (`def f(items: list[str] = [])`); default to `None` and initialize inside the function or use `field(default_factory=list)`.

## Tooling & Project Hygiene

- Manage environments and dependencies with `uv` (or existing repo tool: Poetry/pip-tools) and declare metadata/config in `pyproject.toml` with a committed lockfile.
- Format and lint with `ruff format` and `ruff check`; type-check with `pyright` or `mypy --strict`.
- Use `pathlib.Path` instead of string concatenation or `os.path` manipulation.
- Use context managers (`with` / `async with`) for files, locks, HTTP clients, and DB sessions.
- Use structured logging (`structlog` or stdlib `logging` with key-value context and `%s`/extra fields), never `print()` in library or service code.

## Structured Async & Concurrency

- Use `asyncio.TaskGroup()` (Python 3.11+) for structured concurrency so child failures cancel siblings and propagate cleanly.
- Never call blocking I/O (`requests`, synchronous DB drivers, heavy `time.sleep`, CPU-bound loops) directly on the event loop; use async clients (`httpx.AsyncClient`) or `asyncio.to_thread()`.
- Always configure explicit timeouts (`asyncio.timeout(seconds)`, `httpx.Timeout(...)`).
- Reuse `httpx.AsyncClient` / DB connection pools across requests instead of instantiating per call.

## Idiomatic Pattern

```python
from dataclasses import dataclass
from typing import Protocol


class UserStore(Protocol):
    async def get_email(self, user_id: str) -> str | None: ...


@dataclass(frozen=True, slots=True)
class NotificationResult:
    user_id: str
    sent: bool
    reason: str | None = None
```

## Error Handling

- Catch specific exceptions (`except ValueError as exc:`) and chain context (`raise DomainError("invalid payload") from exc`).
- Never use bare `except:` or silent `except Exception: pass`.
- Define lightweight domain exception classes with clear error messages; keep exception handling out of normal control flow when a simple check is clearer.

## Testing (pytest)

- Use `pytest` with focused fixtures (`tmp_path`, `monkeypatch`, `conftest.py`), `@pytest.mark.parametrize` for matrices, and `pytest.raises(..., match=...)` for failure paths.
- Keep unit tests isolated and deterministic (freeze time, mock external HTTP with `respx` or fakes).
- Put real database/integration tests behind a marker (`@pytest.mark.integration`) so the default unit suite stays fast.

## Anti-Patterns to Avoid

- Mixing `requests` or blocking SDK calls inside `async def` endpoints.
- Leaving functions untyped or masking real type mismatches with blanket `# type: ignore`.
- Catching `Exception` broadly and returning `None` or `{}` without logging/re-raising.
- Importing `*` (`from module import *`) or scattering `sys.path` mutations.
- Using `eval`, `exec`, `pickle.loads`, or `yaml.load` on untrusted data (use `yaml.safe_load` / JSON).

## Verification

1. Run `ruff check .` and `ruff format --check .` on changed files.
2. Run `pyright` or `mypy` with the repo's configured strictness.
3. Run `pytest` covering modified code, edge cases, and failure paths.
4. Confirm no bare `except:`, `print()`, blocking calls in `async def`, or unvalidated `Any` leaks were introduced.
