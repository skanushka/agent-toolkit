#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
RULES_DIR="${REPO_ROOT}/rules"
SKILLS_DIR="${REPO_ROOT}/skills"
HOOKS_DIR="${REPO_ROOT}/hooks"
HOOK_SCRIPTS_DIR="${HOOKS_DIR}/scripts"
HOOK_PRESETS_DIR="${HOOKS_DIR}/presets"
INSTALL_SCRIPT="${SCRIPT_DIR}/install.sh"

ERRORS=0
ALWAYS_APPLY_COUNT=0
RULE_COUNT=0
SKILL_COUNT=0
HOOK_COUNT=0

fail() {
  echo "FAIL: $1" >&2
  ERRORS=$((ERRORS + 1))
}

extract_field() {
  local file="$1"
  local field="$2"
  awk -v key="$field" '
    NR == 1 && $0 == "---" { in_fm = 1; next }
    in_fm && $0 == "---" { exit }
    in_fm && $0 ~ "^" key ":[[:space:]]*" {
      sub("^" key ":[[:space:]]*", "")
      print
      exit
    }
  ' "$file"
}

assert_valid_json() {
  local label="$1"
  local content="$2"
  if command -v python3 >/dev/null 2>&1; then
    if ! printf '%s' "$content" | python3 -m json.tool >/dev/null 2>&1; then
      fail "${label}: invalid JSON output: ${content}"
    fi
  else
    case "$content" in
      \{*\}) ;;
      *) fail "${label}: output is not a JSON object: ${content}" ;;
    esac
  fi
}

echo "==> Checking shell syntax"
bash -n "$INSTALL_SCRIPT" || fail "Syntax error in scripts/install.sh"
for script in "${HOOK_SCRIPTS_DIR}"/*.sh "${REPO_ROOT}/templates/hook-template.sh"; do
  [ -f "$script" ] || continue
  bash -n "$script" || fail "Syntax error in ${script#${REPO_ROOT}/}"
done

echo "==> Validating rules (rules/*/*.md)"
LEGACY_MDC="$(find "$RULES_DIR" -name '*.mdc' -type f)"
[ -z "$LEGACY_MDC" ] || fail "Legacy .mdc files still exist under rules/: ${LEGACY_MDC}"

for file in "${RULES_DIR}"/*/*.md; do
  [ -f "$file" ] || continue
  RULE_COUNT=$((RULE_COUNT + 1))
  rel_path="${file#${REPO_ROOT}/}"
  rel_from_rules="${file#${RULES_DIR}/}"
  stem="$(basename "$file" .md)"
  parent_dir="$(basename "$(dirname "$file")")"

  [ "$(head -n 1 "$file")" = "---" ] || { fail "${rel_path}: missing opening '---'"; continue; }
  [ -n "$(awk 'NR > 1 && $0 == "---" { print NR; exit }' "$file")" ] || { fail "${rel_path}: missing closing '---'"; continue; }

  name="$(extract_field "$file" "name")"
  description="$(extract_field "$file" "description")"
  category="$(extract_field "$file" "category")"
  always_apply="$(extract_field "$file" "alwaysApply")"
  tags="$(extract_field "$file" "tags")"

  [ -n "$name" ] || fail "${rel_path}: missing 'name'"
  [ -n "$description" ] || fail "${rel_path}: missing 'description'"
  [ -n "$category" ] || fail "${rel_path}: missing 'category'"
  [ -n "$always_apply" ] || fail "${rel_path}: missing 'alwaysApply'"
  [ -n "$tags" ] || fail "${rel_path}: missing 'tags'"

  [ "$name" = "$stem" ] || fail "${rel_path}: name '${name}' != stem '${stem}'"
  [ "$category" = "$parent_dir" ] || fail "${rel_path}: category '${category}' != dir '${parent_dir}'"
  case "$category" in
    core|languages|domains|workflows) ;;
    *) fail "${rel_path}: invalid category '${category}'" ;;
  esac

  case "$always_apply" in
    true) ALWAYS_APPLY_COUNT=$((ALWAYS_APPLY_COUNT + 1)) ;;
    false) ;;
    *) fail "${rel_path}: invalid alwaysApply '${always_apply}'" ;;
  esac

  line_count="$(wc -l < "$file" | awk '{$1=$1; print}')"
  if [ "$line_count" -lt 50 ] || [ "$line_count" -gt 165 ]; then
    fail "${rel_path}: line count ${line_count} outside [50, 165]"
  fi

  if [ -f "${RULES_DIR}/README.md" ]; then
    grep -qF "$rel_from_rules" "${RULES_DIR}/README.md" || fail "${rel_path}: not linked in rules/README.md"
  else
    fail "rules/README.md not found"
  fi
done

[ "$RULE_COUNT" -gt 0 ] || fail "No rules found under rules/*/*.md"
[ "$ALWAYS_APPLY_COUNT" -le 2 ] || fail "Found ${ALWAYS_APPLY_COUNT} alwaysApply: true rules (max 2)"

echo "==> Validating skills (skills/*/SKILL.md)"
for file in "${SKILLS_DIR}"/*/SKILL.md; do
  [ -f "$file" ] || continue
  SKILL_COUNT=$((SKILL_COUNT + 1))
  rel_path="${file#${REPO_ROOT}/}"
  skill_dir_name="$(basename "$(dirname "$file")")"

  [ "$(head -n 1 "$file")" = "---" ] || { fail "${rel_path}: missing opening '---'"; continue; }
  [ -n "$(awk 'NR > 1 && $0 == "---" { print NR; exit }' "$file")" ] || { fail "${rel_path}: missing closing '---'"; continue; }

  name="$(extract_field "$file" "name")"
  description="$(extract_field "$file" "description")"

  [ -n "$name" ] || fail "${rel_path}: missing 'name'"
  [ -n "$description" ] || fail "${rel_path}: missing 'description'"
  [ "$name" = "$skill_dir_name" ] || fail "${rel_path}: name '${name}' != dir '${skill_dir_name}'"

  case "$description" in
    *"Use when"*) ;;
    *) fail "${rel_path}: description should include trigger phrase 'Use when'" ;;
  esac

  line_count="$(wc -l < "$file" | awk '{$1=$1; print}')"
  if [ "$line_count" -lt 60 ] || [ "$line_count" -gt 165 ]; then
    fail "${rel_path}: line count ${line_count} outside [60, 165]"
  fi

  if [ -f "${SKILLS_DIR}/README.md" ]; then
    grep -qF "${skill_dir_name}/SKILL.md" "${SKILLS_DIR}/README.md" || fail "${rel_path}: not linked in skills/README.md"
  else
    fail "skills/README.md not found"
  fi
done

[ "$SKILL_COUNT" -gt 0 ] || fail "No skills found under skills/*/SKILL.md"

echo "==> Validating hooks (hooks/scripts/*.sh & hooks/presets/*.json)"
for file in "${HOOK_SCRIPTS_DIR}"/*.sh; do
  [ -f "$file" ] || continue
  HOOK_COUNT=$((HOOK_COUNT + 1))
  rel_path="${file#${REPO_ROOT}/}"
  base="$(basename "$file")"

  [ -x "$file" ] || fail "${rel_path}: missing executable bit (+x)"
  if [ -f "${HOOKS_DIR}/README.md" ]; then
    grep -qF "$base" "${HOOKS_DIR}/README.md" || fail "${rel_path}: not linked in hooks/README.md"
  else
    fail "hooks/README.md not found"
  fi
done

[ "$HOOK_COUNT" -gt 0 ] || fail "No hook scripts found under hooks/scripts/*.sh"

for preset in "${HOOK_PRESETS_DIR}"/*.json; do
  [ -f "$preset" ] || continue
  assert_valid_json "${preset#${REPO_ROOT}/}" "$(cat "$preset")"
done

echo "==> Running functional hook tests"
# Construct synthetic AWS-style key dynamically so secret scanners/hooks are not triggered statically.
FAKE_AWS_KEY="AKIA""IOSFODNN7EXAMPLE"

out="$(printf '{"toolCall":{"args":{"Content":"key=%s"}}}' "$FAKE_AWS_KEY" | "${HOOK_SCRIPTS_DIR}/secret-guard.sh")"
assert_valid_json "secret-guard deny" "$out"
printf '%s' "$out" | grep -q '"decision":"deny"' || fail "secret-guard should deny synthetic AWS key, got: ${out}"

FAKE_PEM="-----BEGIN ""RSA PRIVATE KEY-----"
out="$(printf '{"toolCall":{"args":{"Content":"%s"}}}' "$FAKE_PEM" | "${HOOK_SCRIPTS_DIR}/secret-guard.sh")"
assert_valid_json "secret-guard pem deny" "$out"
printf '%s' "$out" | grep -q '"decision":"deny"' || fail "secret-guard should deny PEM header, got: ${out}"

out="$(printf '{"toolCall":{"args":{"Content":"hello world"}}}' | "${HOOK_SCRIPTS_DIR}/secret-guard.sh")"
assert_valid_json "secret-guard allow" "$out"
printf '%s' "$out" | grep -q '"decision":"allow"' || fail "secret-guard should allow benign text, got: ${out}"

out="$(printf '{"toolCall":{"args":{"CommandLine":"rm -rf /"}}}' | "${HOOK_SCRIPTS_DIR}/destructive-command-guard.sh")"
assert_valid_json "destructive-guard rm" "$out"
printf '%s' "$out" | grep -q '"decision":"deny"' || fail "destructive-command-guard should deny 'rm -rf /', got: ${out}"

out="$(printf '{"toolCall":{"args":{"CommandLine":"git push --force origin main"}}}' | "${HOOK_SCRIPTS_DIR}/destructive-command-guard.sh")"
assert_valid_json "destructive-guard push" "$out"
printf '%s' "$out" | grep -q '"decision":"deny"' || fail "destructive-command-guard should deny force-push main, got: ${out}"

out="$(printf '{"toolCall":{"args":{"CommandLine":"git status"}}}' | "${HOOK_SCRIPTS_DIR}/destructive-command-guard.sh")"
assert_valid_json "destructive-guard allow" "$out"
printf '%s' "$out" | grep -q '"decision":"allow"' || fail "destructive-command-guard should allow 'git status', got: ${out}"

out="$(printf '{"toolCall":{"args":{"Path":"/app/.env"}}}' | "${HOOK_SCRIPTS_DIR}/protected-files-guard.sh")"
assert_valid_json "protected-files deny" "$out"
printf '%s' "$out" | grep -q '"decision":"deny"' || fail "protected-files-guard should deny '.env', got: ${out}"

out="$(printf '{"toolCall":{"args":{"Path":"/app/.env.example"}}}' | "${HOOK_SCRIPTS_DIR}/protected-files-guard.sh")"
assert_valid_json "protected-files allow" "$out"
printf '%s' "$out" | grep -q '"decision":"allow"' || fail "protected-files-guard should allow '.env.example', got: ${out}"

out="$(printf '{"cwd":"%s"}' "$REPO_ROOT" | "${HOOK_SCRIPTS_DIR}/session-context.sh")"
assert_valid_json "session-context" "$out"

out="$(printf '{"cwd":"%s"}' "$REPO_ROOT" | "${HOOK_SCRIPTS_DIR}/completion-gate.sh")"
assert_valid_json "completion-gate" "$out"

echo "==> Smoke testing scripts/install.sh for all 6 tools"
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

for tool in antigravity claude cursor windsurf copilot agents-md; do
  tool_dir="${TMP_ROOT}/${tool}"
  "$INSTALL_SCRIPT" --tool "$tool" --type all --target "$tool_dir" >/dev/null || { fail "install.sh failed for '${tool}'"; continue; }

  case "$tool" in
    antigravity)
      [ "$(find "${tool_dir}/.agent/rules" -name '*.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$RULE_COUNT" ] || fail "antigravity rules count mismatch"
      [ "$(find "${tool_dir}/.agent/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "antigravity skills count mismatch"
      [ "$(find "${tool_dir}/.agent/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "antigravity hooks count mismatch"
      [ -s "${tool_dir}/.agent/hooks.json" ] || fail "antigravity missing .agent/hooks.json"
      ;;
    claude)
      [ "$(find "${tool_dir}/.claude/rules" -name '*.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$RULE_COUNT" ] || fail "claude rules count mismatch"
      [ "$(find "${tool_dir}/.claude/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "claude skills count mismatch"
      [ "$(find "${tool_dir}/.claude/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "claude hooks count mismatch"
      [ -s "${tool_dir}/.claude/hooks.settings.example.json" ] || fail "claude missing hooks.settings.example.json"
      ;;
    cursor)
      [ "$(find "${tool_dir}/.cursor/rules" -name '*.mdc' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$RULE_COUNT" ] || fail "cursor rules count mismatch"
      [ "$(find "${tool_dir}/.cursor/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "cursor skills count mismatch"
      [ "$(find "${tool_dir}/.cursor/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "cursor hooks count mismatch"
      ;;
    windsurf)
      [ "$(find "${tool_dir}/.windsurf/rules" -name '*.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$RULE_COUNT" ] || fail "windsurf rules count mismatch"
      [ "$(find "${tool_dir}/.windsurf/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "windsurf skills count mismatch"
      [ "$(find "${tool_dir}/.windsurf/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "windsurf hooks count mismatch"
      ;;
    copilot)
      [ -s "${tool_dir}/.github/copilot-instructions.md" ] || fail "copilot missing copilot-instructions.md"
      [ "$(find "${tool_dir}/.github/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "copilot skills count mismatch"
      [ "$(find "${tool_dir}/.github/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "copilot hooks count mismatch"
      ;;
    agents-md)
      [ -s "${tool_dir}/AGENTS.md" ] || fail "agents-md missing AGENTS.md"
      [ "$(find "${tool_dir}/.agents/skills" -name 'SKILL.md' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$SKILL_COUNT" ] || fail "agents-md skills count mismatch"
      [ "$(find "${tool_dir}/.agents/hooks/scripts" -name '*.sh' -size +0c | wc -l | awk '{$1=$1; print}')" -eq "$HOOK_COUNT" ] || fail "agents-md hooks count mismatch"
      ;;
  esac
done

# Test targeted --type filters
SKILL_ONLY="${TMP_ROOT}/skills-only"
"$INSTALL_SCRIPT" --tool claude --type skills --skills "subagent-orchestrator,deep-investigate" --target "$SKILL_ONLY" >/dev/null || fail "--type skills filter failed"
[ "$(find "${SKILL_ONLY}/.claude/skills" -name 'SKILL.md' | wc -l | awk '{$1=$1; print}')" -eq 2 ] || fail "--skills filter expected 2 skills"
[ ! -d "${SKILL_ONLY}/.claude/rules" ] || fail "--type skills should not install rules"

HOOK_ONLY="${TMP_ROOT}/hooks-only"
"$INSTALL_SCRIPT" --tool antigravity --type hooks --hooks "secret-guard,auto-format" --target "$HOOK_ONLY" >/dev/null || fail "--type hooks filter failed"
[ "$(find "${HOOK_ONLY}/.agent/hooks/scripts" -name '*.sh' | wc -l | awk '{$1=$1; print}')" -eq 2 ] || fail "--hooks filter expected 2 hooks"
[ ! -d "${HOOK_ONLY}/.agent/rules" ] || fail "--type hooks should not install rules"

if [ "$ERRORS" -gt 0 ]; then
  echo "Validation FAILED with ${ERRORS} error(s)." >&2
  exit 1
fi

echo "PASS: Validated ${RULE_COUNT} rules (${ALWAYS_APPLY_COUNT} alwaysApply), ${SKILL_COUNT} skills, ${HOOK_COUNT} hooks, JSON presets, functional hook tests, and all 6 install targets."
