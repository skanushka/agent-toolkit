#!/usr/bin/env bash
set -euo pipefail

# PreToolUse hook: block direct edits/writes to sensitive or internal files.
# Explicitly allows .env.example, .env.sample, and .env.template.
# Override intentionally with: AGENT_TOOLKIT_ALLOW_PROTECTED=1

PAYLOAD="$(cat || true)"

if [ "${AGENT_TOOLKIT_ALLOW_PROTECTED:-0}" = "1" ] || [ -z "$PAYLOAD" ]; then
  printf '%s\n' '{"decision":"allow"}'
  exit 0
fi

# Extract quoted string values for common file-path keys across Antigravity/Claude/Cursor payloads.
PATHS="$(printf '%s' "$PAYLOAD" | awk '
  {
    line = $0
    while (match(line, /"(Path|file_path|TargetFile|path)"[[:space:]]*:[[:space:]]*"[^"]*"/)) {
      seg = substr(line, RSTART, RLENGTH)
      sub(/^[^:]*:[[:space:]]*"/, "", seg)
      sub(/"$/, "", seg)
      print seg
      line = substr(line, RSTART + RLENGTH)
    }
  }
')"

if [ -z "$PATHS" ]; then
  printf '%s\n' '{"decision":"allow"}'
  exit 0
fi

deny() {
  local reason="$1"
  printf '{"decision":"deny","reason":"%s"}\n' "$reason"
  exit 0
}

while IFS= read -r target_path; do
  [ -n "$target_path" ] || continue
  base="$(basename "$target_path")"

  case "$base" in
    .env.example|.env.sample|.env.template|.env.dist)
      continue
      ;;
    .env|.env.local|.env.development|.env.staging|.env.production|.env.*)
      deny "Blocked by protected-files-guard: refused access to environment secret file (${base}). Edit .env.example instead or set AGENT_TOOLKIT_ALLOW_PROTECTED=1."
      ;;
    id_rsa|id_ed25519|id_ecdsa|credentials.json|*.pem|*.key|*.p12|*.pfx)
      deny "Blocked by protected-files-guard: refused access to protected credential/key file (${base})."
      ;;
  esac

  case "$target_path" in
    .git/*|*/.git/*)
      deny "Blocked by protected-files-guard: refused direct modification inside .git/ directory."
      ;;
  esac
done <<EOF
$PATHS
EOF

printf '%s\n' '{"decision":"allow"}'
