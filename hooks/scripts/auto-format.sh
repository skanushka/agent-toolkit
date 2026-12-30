#!/usr/bin/env bash
set -euo pipefail

# PostToolUse hook: silently auto-format the edited file if a matching formatter is installed.
# Always fails open and outputs {} so edits are never disrupted.

PAYLOAD="$(cat || true)"

if [ -z "$PAYLOAD" ]; then
  printf '%s\n' '{}'
  exit 0
fi

TARGET_PATH="$(printf '%s' "$PAYLOAD" | awk '
  {
    line = $0
    if (match(line, /"(Path|file_path|TargetFile|path)"[[:space:]]*:[[:space:]]*"[^"]*"/)) {
      seg = substr(line, RSTART, RLENGTH)
      sub(/^[^:]*:[[:space:]]*"/, "", seg)
      sub(/"$/, "", seg)
      print seg
      exit
    }
  }
')"

if [ -n "$TARGET_PATH" ] && [ -f "$TARGET_PATH" ]; then
  case "$TARGET_PATH" in
    *.go)
      if command -v gofmt >/dev/null 2>&1; then
        gofmt -w "$TARGET_PATH" >/dev/null 2>&1 || true
      fi
      ;;
    *.py)
      if command -v ruff >/dev/null 2>&1; then
        ruff format --quiet "$TARGET_PATH" >/dev/null 2>&1 || true
      fi
      ;;
    *.rs)
      if command -v rustfmt >/dev/null 2>&1; then
        rustfmt "$TARGET_PATH" >/dev/null 2>&1 || true
      fi
      ;;
    *.ts|*.tsx|*.js|*.jsx|*.mts|*.cts|*.mjs|*.cjs|*.css|*.scss|*.json|*.yaml|*.yml)
      if command -v prettier >/dev/null 2>&1; then
        prettier --write --log-level silent "$TARGET_PATH" >/dev/null 2>&1 || true
      fi
      ;;
    *.sh)
      if command -v shfmt >/dev/null 2>&1; then
        shfmt -w "$TARGET_PATH" >/dev/null 2>&1 || true
      fi
      ;;
  esac
fi

printf '%s\n' '{}'
