#!/usr/bin/env bash
set -euo pipefail

# Stop hook: checks git status for conflict markers, untracked .env files, and .sh syntax errors.

PAYLOAD="$(cat || true)"

CWD="$(printf '%s' "$PAYLOAD" | awk '
  {
    line = $0
    if (match(line, /"cwd"[[:space:]]*:[[:space:]]*"[^"]*"/)) {
      seg = substr(line, RSTART, RLENGTH)
      sub(/^[^:]*:[[:space:]]*"/, "", seg)
      sub(/"$/, "", seg)
      print seg
      exit
    }
  }
')"

if [ -z "$CWD" ] || [ ! -d "$CWD" ]; then
  CWD="$(pwd)"
fi

if ! git -C "$CWD" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf '%s\n' '{}'
  exit 0
fi

json_escape() {
  awk '
    BEGIN { ORS = "" }
    {
      gsub(/\\/, "\\\\")
      gsub(/"/, "\\\"")
      gsub(/\t/, "\\t")
      if (NR > 1) printf "\\n"
      printf "%s", $0
    }
  '
}

WARNINGS=""
add_warning() {
  local msg="$1"
  if [ -n "$WARNINGS" ]; then
    WARNINGS="${WARNINGS}
- ${msg}"
  else
    WARNINGS="Completion gate warnings:
- ${msg}"
  fi
}

STATUS_LINES="$(git -C "$CWD" status --porcelain 2>/dev/null || true)"
if [ -z "$STATUS_LINES" ]; then
  printf '%s\n' '{}'
  exit 0
fi

while IFS= read -r status_line; do
  [ -n "$status_line" ] || continue
  code="${status_line:0:2}"
  rel_file="${status_line:3}"
  # Handle rename lines ("R  old -> new")
  case "$rel_file" in
    *" -> "*) rel_file="${rel_file##* -> }" ;;
  esac
  full_file="${CWD}/${rel_file}"
  base="$(basename "$rel_file")"

  # Check newly untracked .env files (allow example/sample/template)
  if [ "$code" = "??" ]; then
    case "$base" in
      .env.example|.env.sample|.env.template|.env.dist) ;;
      .env|.env.local|.env.development|.env.staging|.env.production|.env.*)
        add_warning "Untracked secret file detected: ${rel_file}"
        ;;
    esac
  fi

  [ -f "$full_file" ] || continue

  # Check merge conflict markers in modified/untracked text files
  if grep -Eq '^<<<<<<< ' "$full_file" 2>/dev/null && grep -Eq '^>>>>>>> ' "$full_file" 2>/dev/null; then
    add_warning "Merge conflict marker found in ${rel_file}"
  fi

  # Check syntax of modified shell scripts
  case "$rel_file" in
    *.sh)
      if ! bash -n "$full_file" >/dev/null 2>&1; then
        add_warning "Shell syntax check failed (bash -n) for ${rel_file}"
      fi
      ;;
  esac
done <<EOF
$STATUS_LINES
EOF

if [ -z "$WARNINGS" ]; then
  printf '%s\n' '{}'
  exit 0
fi

ESCAPED="$(printf '%s' "$WARNINGS" | json_escape)"
printf '{"systemMessage":"%s"}\n' "$ESCAPED"
