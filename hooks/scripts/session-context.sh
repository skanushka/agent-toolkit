#!/usr/bin/env bash
set -euo pipefail

# SessionStart hook: injects concise git state and detected project stack summary.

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

SUMMARY=""

if git -C "$CWD" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  BRANCH="$(git -C "$CWD" branch --show-current 2>/dev/null || true)"
  [ -n "$BRANCH" ] || BRANCH="detached"
  DIRTY_COUNT="$(git -C "$CWD" status --porcelain 2>/dev/null | wc -l | awk '{$1=$1; print}')"
  RECENT="$(git -C "$CWD" log -n 3 --oneline 2>/dev/null || true)"
  SUMMARY="Git: branch=${BRANCH}, dirty_files=${DIRTY_COUNT}"
  if [ -n "$RECENT" ]; then
    SUMMARY="${SUMMARY}
Recent commits:
${RECENT}"
  fi
fi

STACK=""
for manifest in package.json tsconfig.json go.mod Cargo.toml pyproject.toml pom.xml build.gradle build.gradle.kts Dockerfile docker-compose.yml; do
  if [ -f "${CWD}/${manifest}" ]; then
    if [ -n "$STACK" ]; then
      STACK="${STACK}, ${manifest}"
    else
      STACK="${manifest}"
    fi
  fi
done

if [ -n "$STACK" ]; then
  if [ -n "$SUMMARY" ]; then
    SUMMARY="${SUMMARY}
Detected manifests: ${STACK}"
  else
    SUMMARY="Detected manifests: ${STACK}"
  fi
fi

if [ -z "$SUMMARY" ]; then
  printf '%s\n' '{}'
  exit 0
fi

ESCAPED="$(printf '%s' "$SUMMARY" | json_escape)"
printf '{"additionalContext":"%s"}\n' "$ESCAPED"
