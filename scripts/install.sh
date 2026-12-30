#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
RULES_DIR="${REPO_ROOT}/rules"
SKILLS_DIR="${REPO_ROOT}/skills"
HOOKS_DIR="${REPO_ROOT}/hooks"
HOOK_SCRIPTS_DIR="${HOOKS_DIR}/scripts"
HOOK_PRESETS_DIR="${HOOKS_DIR}/presets"

TOOL=""
TARGET="."
TYPE="all"
CATEGORY="all"
RULES_FILTER=""
SKILLS_FILTER=""
HOOKS_FILTER=""
LIST_ONLY=false

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Install Agent Toolkit components (rules, skills, and hooks) into a project directory.

Options:
  --tool <name>        Target tool (required unless --list or --help):
                         antigravity  -> .agent/{rules,skills,hooks/scripts} + .agent/hooks.json
                         claude       -> .claude/{rules,skills,hooks/scripts} + hooks.settings.example.json
                         cursor       -> .cursor/{rules/*.mdc,skills,hooks/scripts}
                         windsurf     -> .windsurf/{rules,skills,hooks/scripts}
                         copilot      -> .github/{copilot-instructions.md,skills,hooks/scripts}
                         agents-md    -> AGENTS.md + .agents/{skills,hooks/scripts}
  --target <path>      Target project directory (default: .)
  --type <name>        Component type: all|rules|skills|hooks (default: all)
  --category <name>    Rule category filter: all|core|languages|domains|workflows (default: all)
  --rules <list>       Comma-separated rule names (overrides --category)
  --skills <list>      Comma-separated skill names (e.g. subagent-orchestrator,deep-investigate)
  --hooks <list>       Comma-separated hook script names without .sh (e.g. secret-guard,auto-format)
  --list               List all available rules, skills, and hooks and exit.
  --help               Show this help message and exit.

Examples:
  ./scripts/install.sh --list
  ./scripts/install.sh --tool antigravity --target /path/to/repo
  ./scripts/install.sh --tool claude --type skills --target .
  ./scripts/install.sh --tool cursor --category languages --target .
  ./scripts/install.sh --tool claude --hooks secret-guard,destructive-command-guard --target .
  ./scripts/install.sh --tool agents-md --rules engineering-standards,go,testing --target .
EOF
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

extract_globs_csv() {
  local file="$1"
  awk '
    NR == 1 && $0 == "---" { in_fm = 1; next }
    in_fm && $0 == "---" { exit }
    in_fm && /^globs:[[:space:]]*$/ { in_globs = 1; next }
    in_fm && in_globs && /^[[:space:]]*-[[:space:]]+/ {
      line = $0
      sub(/^[[:space:]]*-[[:space:]]+/, "", line)
      gsub(/^["'\'']|["'\'']$/, "", line)
      if (out != "") out = out ", "
      out = out line
      next
    }
    in_fm && in_globs && /^[^[:space:]]/ { in_globs = 0 }
    END { if (out != "") print out }
  ' "$file"
}

strip_frontmatter() {
  local file="$1"
  awk '
    NR == 1 && $0 == "---" { in_fm = 1; next }
    in_fm && $0 == "---" { in_fm = 0; skip_blank = 1; next }
    in_fm { next }
    skip_blank && $0 == "" { skip_blank = 0; next }
    { skip_blank = 0; print }
  ' "$file"
}

hook_summary() {
  local file="$1"
  awk '
    NR > 1 && /^#[[:space:]]*/ {
      line = $0
      sub(/^#[[:space:]]*/, "", line)
      if (line != "" && line !~ /^Override/ && line !~ /^Explicitly/) {
        print line
        exit
      }
    }
  ' "$file"
}

list_all() {
  local file name cat desc
  printf "%s\n" "=== RULES ==="
  printf "%-24s %-12s %s\n" "NAME" "CATEGORY" "DESCRIPTION"
  printf "%-24s %-12s %s\n" "----" "--------" "-----------"
  for file in "${RULES_DIR}"/*/*.md; do
    [ -f "$file" ] || continue
    name="$(extract_field "$file" "name")"
    cat="$(extract_field "$file" "category")"
    desc="$(extract_field "$file" "description")"
    printf "%-24s %-12s %s\n" "$name" "$cat" "$desc"
  done

  printf "\n%s\n" "=== SKILLS ==="
  printf "%-24s %s\n" "NAME" "DESCRIPTION"
  printf "%-24s %s\n" "----" "-----------"
  for file in "${SKILLS_DIR}"/*/SKILL.md; do
    [ -f "$file" ] || continue
    name="$(extract_field "$file" "name")"
    desc="$(extract_field "$file" "description")"
    printf "%-24s %s\n" "$name" "$desc"
  done

  printf "\n%s\n" "=== HOOKS ==="
  printf "%-28s %s\n" "NAME" "SUMMARY"
  printf "%-28s %s\n" "----" "-------"
  for file in "${HOOK_SCRIPTS_DIR}"/*.sh; do
    [ -f "$file" ] || continue
    name="$(basename "$file" .sh)"
    desc="$(hook_summary "$file")"
    printf "%-28s %s\n" "$name" "$desc"
  done
}

write_cursor_rule() {
  local src="$1"
  local dest="$2"
  local description always_apply globs_csv
  description="$(extract_field "$src" "description")"
  always_apply="$(extract_field "$src" "alwaysApply")"
  globs_csv="$(extract_globs_csv "$src")"

  {
    printf '%s\n' "---"
    printf 'description: %s\n' "$description"
    if [ -n "$globs_csv" ]; then
      printf 'globs: %s\n' "$globs_csv"
    fi
    printf 'alwaysApply: %s\n' "$always_apply"
    printf '%s\n\n' "---"
    strip_frontmatter "$src"
  } > "$dest"
}

collect_selected_rules() {
  local file rule_cat wanted found old_ifs
  if [ -n "$RULES_FILTER" ]; then
    old_ifs="$IFS"
    IFS=','
    for wanted in $RULES_FILTER; do
      IFS="$old_ifs"
      wanted="$(printf '%s' "$wanted" | awk '{$1=$1; print}')"
      [ -n "$wanted" ] || continue
      found=""
      for file in "${RULES_DIR}"/*/"${wanted}.md"; do
        if [ -f "$file" ]; then
          found="$file"
          break
        fi
      done
      if [ -z "$found" ]; then
        echo "Error: Unknown rule '${wanted}'. Run with --list to see available rules." >&2
        exit 1
      fi
      printf '%s\n' "$found"
    done
    IFS="$old_ifs"
    return 0
  fi

  for file in "${RULES_DIR}"/*/*.md; do
    [ -f "$file" ] || continue
    rule_cat="$(basename "$(dirname "$file")")"
    if [ "$CATEGORY" = "all" ] || [ "$CATEGORY" = "$rule_cat" ]; then
      printf '%s\n' "$file"
    fi
  done
}

collect_selected_skills() {
  local file wanted found old_ifs
  if [ -n "$SKILLS_FILTER" ]; then
    old_ifs="$IFS"
    IFS=','
    for wanted in $SKILLS_FILTER; do
      IFS="$old_ifs"
      wanted="$(printf '%s' "$wanted" | awk '{$1=$1; print}')"
      [ -n "$wanted" ] || continue
      found="${SKILLS_DIR}/${wanted}/SKILL.md"
      if [ ! -f "$found" ]; then
        echo "Error: Unknown skill '${wanted}'. Run with --list to see available skills." >&2
        exit 1
      fi
      printf '%s\n' "$found"
    done
    IFS="$old_ifs"
    return 0
  fi

  for file in "${SKILLS_DIR}"/*/SKILL.md; do
    [ -f "$file" ] || continue
    printf '%s\n' "$file"
  done
}

collect_selected_hooks() {
  local file wanted found old_ifs
  if [ -n "$HOOKS_FILTER" ]; then
    old_ifs="$IFS"
    IFS=','
    for wanted in $HOOKS_FILTER; do
      IFS="$old_ifs"
      wanted="$(printf '%s' "$wanted" | awk '{$1=$1; print}')"
      wanted="${wanted%.sh}"
      [ -n "$wanted" ] || continue
      found="${HOOK_SCRIPTS_DIR}/${wanted}.sh"
      if [ ! -f "$found" ]; then
        echo "Error: Unknown hook '${wanted}'. Run with --list to see available hooks." >&2
        exit 1
      fi
      printf '%s\n' "$found"
    done
    IFS="$old_ifs"
    return 0
  fi

  for file in "${HOOK_SCRIPTS_DIR}"/*.sh; do
    [ -f "$file" ] || continue
    printf '%s\n' "$file"
  done
}

install_rules() {
  local selected_file="$1"
  local count rule_file rule_name rule_cat rule_desc out_dir out_file
  count="$(wc -l < "$selected_file" | awk '{$1=$1; print}')"
  [ "$count" -gt 0 ] || { echo "Error: No rules matched selection." >&2; exit 1; }

  case "$TOOL" in
    cursor)
      out_dir="${TARGET}/.cursor/rules"
      mkdir -p "$out_dir"
      while IFS= read -r rule_file; do
        rule_name="$(basename "$rule_file" .md)"
        write_cursor_rule "$rule_file" "${out_dir}/${rule_name}.mdc"
      done < "$selected_file"
      echo "Installed ${count} rule(s) into ${out_dir}"
      ;;
    claude)
      out_dir="${TARGET}/.claude/rules"
      mkdir -p "$out_dir"
      while IFS= read -r rule_file; do
        cp "$rule_file" "${out_dir}/$(basename "$rule_file")"
      done < "$selected_file"
      echo "Installed ${count} rule(s) into ${out_dir}"
      ;;
    antigravity)
      out_dir="${TARGET}/.agent/rules"
      mkdir -p "$out_dir"
      while IFS= read -r rule_file; do
        cp "$rule_file" "${out_dir}/$(basename "$rule_file")"
      done < "$selected_file"
      echo "Installed ${count} rule(s) into ${out_dir}"
      ;;
    windsurf)
      out_dir="${TARGET}/.windsurf/rules"
      mkdir -p "$out_dir"
      while IFS= read -r rule_file; do
        cp "$rule_file" "${out_dir}/$(basename "$rule_file")"
      done < "$selected_file"
      echo "Installed ${count} rule(s) into ${out_dir}"
      ;;
    copilot)
      out_dir="${TARGET}/.github"
      out_file="${out_dir}/copilot-instructions.md"
      mkdir -p "$out_dir"
      {
        printf '%s\n\n' "# GitHub Copilot Instructions"
        printf '%s\n\n' "> Generated by agent-toolkit/scripts/install.sh. Do not edit manually; re-run the installer to update."
        while IFS= read -r rule_file; do
          printf '%s\n\n' "---"
          strip_frontmatter "$rule_file"
          printf '\n'
        done < "$selected_file"
      } > "$out_file"
      echo "Installed ${count} rule(s) into ${out_file}"
      ;;
    agents-md)
      out_file="${TARGET}/AGENTS.md"
      {
        printf '%s\n\n' "# AGENTS.md"
        printf '%s\n\n' "> Generated by agent-toolkit/scripts/install.sh. Re-run the installer to update."
        printf '%s\n\n' "## Table of Contents"
        while IFS= read -r rule_file; do
          rule_name="$(extract_field "$rule_file" "name")"
          rule_cat="$(extract_field "$rule_file" "category")"
          rule_desc="$(extract_field "$rule_file" "description")"
          printf -- '- **%s** (`%s`): %s\n' "$rule_name" "$rule_cat" "$rule_desc"
        done < "$selected_file"
        printf '\n'
        while IFS= read -r rule_file; do
          printf '%s\n\n' "---"
          strip_frontmatter "$rule_file"
          printf '\n'
        done < "$selected_file"
      } > "$out_file"
      echo "Installed ${count} rule(s) into ${out_file}"
      ;;
  esac
}

install_skills() {
  local selected_file="$1"
  local count skill_file skill_name skills_root dest_dir
  count="$(wc -l < "$selected_file" | awk '{$1=$1; print}')"
  [ "$count" -gt 0 ] || { echo "Error: No skills matched selection." >&2; exit 1; }

  case "$TOOL" in
    antigravity) skills_root="${TARGET}/.agent/skills" ;;
    claude)      skills_root="${TARGET}/.claude/skills" ;;
    cursor)      skills_root="${TARGET}/.cursor/skills" ;;
    windsurf)    skills_root="${TARGET}/.windsurf/skills" ;;
    copilot)     skills_root="${TARGET}/.github/skills" ;;
    agents-md)   skills_root="${TARGET}/.agents/skills" ;;
  esac

  mkdir -p "$skills_root"
  while IFS= read -r skill_file; do
    skill_name="$(basename "$(dirname "$skill_file")")"
    dest_dir="${skills_root}/${skill_name}"
    mkdir -p "$dest_dir"
    cp "$skill_file" "${dest_dir}/SKILL.md"
  done < "$selected_file"
  echo "Installed ${count} skill(s) into ${skills_root}"
}

install_hooks() {
  local selected_file="$1"
  local count hook_file hooks_root scripts_dest
  count="$(wc -l < "$selected_file" | awk '{$1=$1; print}')"
  [ "$count" -gt 0 ] || { echo "Error: No hooks matched selection." >&2; exit 1; }

  case "$TOOL" in
    antigravity) hooks_root="${TARGET}/.agent" ;;
    claude)      hooks_root="${TARGET}/.claude" ;;
    cursor)      hooks_root="${TARGET}/.cursor" ;;
    windsurf)    hooks_root="${TARGET}/.windsurf" ;;
    copilot)     hooks_root="${TARGET}/.github" ;;
    agents-md)   hooks_root="${TARGET}/.agents" ;;
  esac

  scripts_dest="${hooks_root}/hooks/scripts"
  mkdir -p "$scripts_dest"
  while IFS= read -r hook_file; do
    cp "$hook_file" "${scripts_dest}/$(basename "$hook_file")"
    chmod +x "${scripts_dest}/$(basename "$hook_file")"
  done < "$selected_file"

  case "$TOOL" in
    antigravity)
      cp "${HOOK_PRESETS_DIR}/antigravity.hooks.json" "${hooks_root}/hooks.json"
      echo "Installed ${count} hook script(s) into ${scripts_dest} and config into ${hooks_root}/hooks.json"
      ;;
    claude)
      cp "${HOOK_PRESETS_DIR}/claude.settings.json" "${hooks_root}/hooks.settings.example.json"
      echo "Installed ${count} hook script(s) into ${scripts_dest} and sample config into ${hooks_root}/hooks.settings.example.json"
      ;;
    *)
      echo "Installed ${count} hook script(s) into ${scripts_dest}"
      ;;
  esac
}

while [ $# -gt 0 ]; do
  case "$1" in
    --tool)
      [ $# -ge 2 ] || { echo "Error: --tool requires a value." >&2; exit 1; }
      TOOL="$2"
      shift 2
      ;;
    --target)
      [ $# -ge 2 ] || { echo "Error: --target requires a value." >&2; exit 1; }
      TARGET="$2"
      shift 2
      ;;
    --type)
      [ $# -ge 2 ] || { echo "Error: --type requires a value." >&2; exit 1; }
      TYPE="$2"
      shift 2
      ;;
    --category)
      [ $# -ge 2 ] || { echo "Error: --category requires a value." >&2; exit 1; }
      CATEGORY="$2"
      shift 2
      ;;
    --rules)
      [ $# -ge 2 ] || { echo "Error: --rules requires a value." >&2; exit 1; }
      RULES_FILTER="$2"
      shift 2
      ;;
    --skills)
      [ $# -ge 2 ] || { echo "Error: --skills requires a value." >&2; exit 1; }
      SKILLS_FILTER="$2"
      shift 2
      ;;
    --hooks)
      [ $# -ge 2 ] || { echo "Error: --hooks requires a value." >&2; exit 1; }
      HOOKS_FILTER="$2"
      shift 2
      ;;
    --list)
      LIST_ONLY=true
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'." >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [ "$LIST_ONLY" = true ]; then
  list_all
  exit 0
fi

if [ -z "$TOOL" ]; then
  echo "Error: --tool is required (unless using --list or --help)." >&2
  usage >&2
  exit 1
fi

case "$TOOL" in
  cursor|claude|antigravity|windsurf|copilot|agents-md) ;;
  *)
    echo "Error: Unsupported tool '${TOOL}'. Choose one of: cursor, claude, antigravity, windsurf, copilot, agents-md." >&2
    exit 1
    ;;
esac

case "$TYPE" in
  all|rules|skills|hooks) ;;
  *)
    echo "Error: Unsupported type '${TYPE}'. Choose one of: all, rules, skills, hooks." >&2
    exit 1
    ;;
esac

case "$CATEGORY" in
  all|core|languages|domains|workflows) ;;
  *)
    echo "Error: Unsupported category '${CATEGORY}'. Choose one of: all, core, languages, domains, workflows." >&2
    exit 1
    ;;
esac

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TARGET"

if [ "$TYPE" = "all" ] || [ "$TYPE" = "rules" ]; then
  SELECTED_RULES="${TMP_DIR}/rules.txt"
  collect_selected_rules > "$SELECTED_RULES"
  install_rules "$SELECTED_RULES"
fi

if [ "$TYPE" = "all" ] || [ "$TYPE" = "skills" ]; then
  SELECTED_SKILLS="${TMP_DIR}/skills.txt"
  collect_selected_skills > "$SELECTED_SKILLS"
  install_skills "$SELECTED_SKILLS"
fi

if [ "$TYPE" = "all" ] || [ "$TYPE" = "hooks" ]; then
  SELECTED_HOOKS="${TMP_DIR}/hooks.txt"
  collect_selected_hooks > "$SELECTED_HOOKS"
  install_hooks "$SELECTED_HOOKS"
fi
