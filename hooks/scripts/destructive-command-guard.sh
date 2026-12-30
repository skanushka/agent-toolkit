#!/usr/bin/env bash
set -euo pipefail

# PreToolUse hook: block catastrophic shell commands before execution.
# Override intentionally with: AGENT_TOOLKIT_ALLOW_DESTRUCTIVE=1

PAYLOAD="$(cat || true)"

if [ "${AGENT_TOOLKIT_ALLOW_DESTRUCTIVE:-0}" = "1" ] || [ -z "$PAYLOAD" ]; then
  printf '%s\n' '{"decision":"allow"}'
  exit 0
fi

deny() {
  local reason="$1"
  printf '{"decision":"deny","reason":"%s"}\n' "$reason"
  exit 0
}

# Catastrophic recursive deletion of root, root wildcard, or home directory
if printf '%s' "$PAYLOAD" | grep -Eq 'rm[[:space:]]+-[A-Za-z]*r[A-Za-z]*f[[:space:]]+(/\*|/([[:space:]"'\'';&|]|$)|~([[:space:]"'\'';&|/]|$)|\$HOME([[:space:]"'\'';&|/]|$))|rm[[:space:]]+-[A-Za-z]*f[A-Za-z]*r[[:space:]]+(/\*|/([[:space:]"'\'';&|]|$)|~([[:space:]"'\'';&|/]|$)|\$HOME([[:space:]"'\'';&|/]|$))'; then
  deny "Blocked by destructive-command-guard: refused recursive delete targeting root (/) or home directory (~)."
fi

# Force-pushing to shared default branches (main/master)
if printf '%s' "$PAYLOAD" | grep -Eq 'git[[:space:]]+push[[:space:]]+.*(--force|-f)([[:space:]]|$).*([[:space:]:])(main|master)([[:space:]"'\'';&|]|$)|git[[:space:]]+push[[:space:]]+.*([[:space:]:])(main|master)([[:space:]"'\'';&|]|$).*(--force|-f)([[:space:]"'\'';&|]|$)'; then
  deny "Blocked by destructive-command-guard: refused force-push targeting main/master."
fi

# Hard reset discarding uncommitted work
if printf '%s' "$PAYLOAD" | grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard([[:space:]"'\'';&|]|$)'; then
  deny "Blocked by destructive-command-guard: refused git reset --hard. Confirm explicitly or set AGENT_TOOLKIT_ALLOW_DESTRUCTIVE=1."
fi

# Destructive SQL DDL
if printf '%s' "$PAYLOAD" | grep -Eiq '(DROP[[:space:]]+DATABASE|DROP[[:space:]]+SCHEMA)([[:space:]"'\'';]|$)'; then
  deny "Blocked by destructive-command-guard: refused DROP DATABASE / DROP SCHEMA command."
fi

# Filesystem format commands
if printf '%s' "$PAYLOAD" | grep -Eq '(^|[^A-Za-z0-9_])mkfs(\.[A-Za-z0-9_]+)?[[:space:]]+'; then
  deny "Blocked by destructive-command-guard: refused mkfs filesystem format command."
fi

# Classic bash fork bomb
if printf '%s' "$PAYLOAD" | grep -Fq ':(){:|:&};:'; then
  deny "Blocked by destructive-command-guard: detected fork bomb pattern."
fi

printf '%s\n' '{"decision":"allow"}'
