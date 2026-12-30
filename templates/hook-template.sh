#!/usr/bin/env bash
set -euo pipefail

# PreToolUse hook: describe clearly what this hook guards or checks.
# Override intentionally with: AGENT_TOOLKIT_SKIP_MY_HOOK=1

PAYLOAD="$(cat || true)"

if [ "${AGENT_TOOLKIT_SKIP_MY_HOOK:-0}" = "1" ] || [ -z "$PAYLOAD" ]; then
  printf '%s\n' '{"decision":"allow"}'
  exit 0
fi

# Replace this check with your zero-dependency guard logic (bash/grep/awk/sed).
# Deny format: printf '{"decision":"deny","reason":"%s"}\n' "Clear actionable reason"
# Non-PreToolUse hooks should output '{}' (or '{"additionalContext":"..."}' / '{"systemMessage":"..."}').

printf '%s\n' '{"decision":"allow"}'
