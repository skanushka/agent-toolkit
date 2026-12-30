#!/usr/bin/env bash
set -euo pipefail

# PreToolUse hook: block high-confidence secrets/private keys before tool execution.
# Override intentionally with: AGENT_TOOLKIT_SKIP_SECRET_GUARD=1

PAYLOAD="$(cat || true)"

if [ "${AGENT_TOOLKIT_SKIP_SECRET_GUARD:-0}" = "1" ] || [ -z "$PAYLOAD" ]; then
  printf '%s\n' '{"decision":"allow"}'
  exit 0
fi

deny() {
  local reason="$1"
  printf '{"decision":"deny","reason":"%s"}\n' "$reason"
  exit 0
}

if printf '%s' "$PAYLOAD" | grep -Eq 'AKIA[0-9A-Z]{16}'; then
  deny "Blocked by secret-guard: detected potential AWS access key ID (AKIA...). Use a secret manager or env var instead."
fi

if printf '%s' "$PAYLOAD" | grep -Eq 'ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}'; then
  deny "Blocked by secret-guard: detected potential GitHub personal access token."
fi

if printf '%s' "$PAYLOAD" | grep -Eq 'xox[baprs]-[0-9A-Za-z-]{10,}'; then
  deny "Blocked by secret-guard: detected potential Slack token."
fi

if printf '%s' "$PAYLOAD" | grep -Eq 'sk_live_[0-9A-Za-z]{16,}'; then
  deny "Blocked by secret-guard: detected potential Stripe live secret key."
fi

if printf '%s' "$PAYLOAD" | grep -Eq -- '-----BEGIN [A-Z ]*PRIVATE KEY-----'; then
  deny "Blocked by secret-guard: detected PEM private key header. Never write or pass raw private keys through tool calls."
fi

printf '%s\n' '{"decision":"allow"}'
