# Lifecycle Hooks

A suite of **6 zero-dependency, portable shell hooks** (`hooks/scripts/*.sh`) plus ready-to-use presets for **Antigravity** and **Claude Code**. Every script runs on plain Bash 3.2+ (`bash`, `grep`, `awk`, `sed`, `git`) — no `jq`, Node, or Python runtime required.

## Quick Install

```bash
# Antigravity (copies scripts + .agent/hooks.json)
./scripts/install.sh --tool antigravity --type hooks --target /path/to/repo

# Claude Code (copies scripts + non-destructive .claude/hooks.settings.example.json)
./scripts/install.sh --tool claude --type hooks --target /path/to/repo

# Copy specific hooks only
./scripts/install.sh --tool antigravity --type hooks \
  --hooks secret-guard,destructive-command-guard,protected-files-guard \
  --target /path/to/repo
```

## Catalog (6 Hooks)

| Hook Script | Event | Behavior | Override Env Var |
|-------------|-------|----------|------------------|
| [`secret-guard.sh`](scripts/secret-guard.sh) | `PreToolUse` | Denies payloads containing AWS access keys (`AKIA...`), GitHub tokens (`ghp_`, `github_pat_`), Slack tokens (`xox*-`), Stripe live keys (`sk_live_`), or PEM private key headers. | `AGENT_TOOLKIT_SKIP_SECRET_GUARD=1` |
| [`destructive-command-guard.sh`](scripts/destructive-command-guard.sh) | `PreToolUse` | Denies `rm -rf /`, `rm -rf ~`, `rm -rf /*`, force-push to `main`/`master`, `git reset --hard`, `DROP DATABASE`/`SCHEMA`, `mkfs.*`, and fork bombs. | `AGENT_TOOLKIT_ALLOW_DESTRUCTIVE=1` |
| [`protected-files-guard.sh`](scripts/protected-files-guard.sh) | `PreToolUse` | Denies direct tool access to `.env*` secrets, `.git/*`, SSH keys (`id_rsa`, `id_ed25519`), `credentials.json`, and `*.pem`/`*.key`/`*.p12`/`*.pfx`. Explicitly allows `.env.example`, `.env.sample`, `.env.template`, `.env.dist`. | `AGENT_TOOLKIT_ALLOW_PROTECTED=1` |
| [`auto-format.sh`](scripts/auto-format.sh) | `PostToolUse` | Silently formats the edited file with whichever formatter is installed (`gofmt`, `ruff format`, `rustfmt`, `prettier`, `shfmt`). Always fails open and outputs `{}`. | — |
| [`session-context.sh`](scripts/session-context.sh) | `SessionStart` | Injects concise JSON `additionalContext` with current git branch, dirty file count, last 3 commits, and detected project manifests. | — |
| [`completion-gate.sh`](scripts/completion-gate.sh) | `Stop` | Non-blocking check over git status for real merge conflict markers (`<<<<<<<` / `>>>>>>>`), untracked `.env*` secret files, and `bash -n` errors in modified `.sh` files. Emits `systemMessage` warnings if found. | — |

## Tool Configuration Presets

### Antigravity (`hooks/presets/antigravity.hooks.json`)

Installed automatically to `<target>/.agent/hooks.json` when running `--tool antigravity`. Uses relative script paths (`./hooks/scripts/...`) and Antigravity's camelCase JSON contract (`decision`, `reason`, `additionalContext`, `systemMessage`).

### Claude Code (`hooks/presets/claude.settings.json`)

Installed as `<target>/.claude/hooks.settings.example.json` so your existing `.claude/settings.json` is never overwritten. Merge the `"hooks"` block into `.claude/settings.json` (project) or `~/.claude/settings.json` (global) to activate.

### Other Tools (Cursor, Windsurf, Copilot, `AGENTS.md`)

Running `install.sh` copies all executable hook scripts into `<tool-dir>/hooks/scripts/` so you can wire them into any tool's hook runner, pre-commit hook, or CI check.

## Testing Hooks Locally

Every hook reads JSON on stdin and writes JSON on stdout:

```bash
# Verify destructive-command-guard denies force-push to main
echo '{"toolCall":{"args":{"CommandLine":"git push --force origin main"}}}' \
  | ./hooks/scripts/destructive-command-guard.sh

# Verify protected-files-guard allows .env.example
echo '{"toolCall":{"args":{"Path":"/app/.env.example"}}}' \
  | ./hooks/scripts/protected-files-guard.sh

# Run all automated hook assertions
./scripts/validate.sh
```

## Adding a Hook

Start from [templates/hook-template.sh](../templates/hook-template.sh), mark it executable (`chmod +x`), keep it zero-dependency (Bash 3.2+ portable), document it above, add a functional test in `scripts/validate.sh`, and run `./scripts/validate.sh`.
