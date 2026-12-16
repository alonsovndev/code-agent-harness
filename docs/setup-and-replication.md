# Setup and replication

Use this guide to install Code Agent Harness on a new machine or share its reusable AI coding-agent configuration with a peer.

## Scope

This repository contains reusable agent configuration only:

- Shared instructions. `instructions/AGENTS.md` is canonical; `instructions/CLAUDE.md` is kept for Claude Code compatibility.
- Stack-specific instruction guides under `instructions/stacks/`.
- Skills.
- Agent definitions.
- Command and prompt wrappers.
- Harness adapters that are safe to version.
- Local scripts for linking, unlinking, and validation.

It does not contain auth files, provider tokens, sessions, telemetry, caches, or machine-specific trust state.

## Choose an installation method

| Environment | Recommended option |
|---|---|
| macOS / Linux / WSL2 with Homebrew | [Homebrew](homebrew.md): `brew install alonsovndev/tap/code-agent-harness`, then `cah setup` |
| macOS / Linux / WSL2 without Homebrew | [Standalone release bootstrap](quickstart.md) |
| Native Windows | [PowerShell release bootstrap](windows.md) |
| Contributors developing the harness | Clone-based setup below |

Use one distribution channel per user environment. Existing users switching to Homebrew should follow the [migration guide](homebrew.md#migrate-from-a-standalone-installation). For Homebrew updates, use `brew upgrade code-agent-harness` then `cah setup --managed`; for standalone releases v0.2.0+, use `cah update`. Installed releases share `cah status`, `cah doctor` and `cah verify`.

## Switching installed coding tools

Configure the tools you want side by side and validate each installed selection. The installer links shared first-party skills, agents and commands; it never transfers chat history, sign-in credentials, model context or provider-specific tool permissions. Use the [switching guide](./switching-ai-tools.md) for Claude-to-Codex examples, command equivalents, a safe task handoff and the `workflow-contracts` reporting expectations. No provider automatically invokes another.

## Windows installation

For Windows 11 native installation, use the [PowerShell installer and configuration guide](./windows.md). Native tools use scripts/windows and managed copies rather than POSIX symlinks; no elevation is required. WSL2 uses the existing Linux Bash scripts inside its distribution and keeps separate user configuration. The Bash commands below describe a development checkout on macOS/Linux/WSL2, not a separate install to run over Homebrew.

## Prerequisites

Install only the harnesses you plan to use:

| Harness | Expected command |
|---|---|
| Codex CLI | `codex` |
| Claude Code | `claude` |
| OpenCode | `opencode` |
| GitHub Copilot CLI | `copilot` |
| Antigravity CLI | `agy` |

Install tool applications separately; the harness installer manages configuration only. Git is required for normal repository workflows.

## Clone on another machine

Clone the repository to any local path:

```bash
git clone https://github.com/alonsovndev/code-agent-harness.git
cd code-agent-harness
```

The clone path does not need to match the original machine. `scripts/install.sh` resolves the local repository root at runtime.

## Install

Run from the repository root:

```bash
./scripts/install.sh
```

In a terminal, choose one or multiple whitespace-separated menu numbers, **All**, or **Cancel**. Invalid input prompts again; cancellation and closed input make no changes. Run the verification command printed for your selection after installation.

Use explicit flags for a single tool, a subset, or all tools:

```bash
./scripts/install.sh --harness claude
./scripts/install.sh --harness codex --harness opencode
./scripts/install.sh --all
```

Supported identifiers are `claude`, `codex`, `opencode`, `copilot`, and `antigravity`. Repeated selections are deduplicated, and `--all` includes every tool even when combined with `--harness`.

Noninteractive runs require `--harness` or `--all`, including dry runs. Calls without a selection exit with status `2` before making changes. Existing automation that previously used a bare `install.sh` or `uninstall.sh` must add a selection. Use `--help` for usage without opening the menu.

`install.sh` backs up existing portable config paths (including symbolic links) before replacing them. Backups use the suffix `.backup-<timestamp>-<process-id>` and are recorded under `${XDG_STATE_HOME:-~/.local/state}/code-agent-harness/targets/` (override via `CAH_STATE_DIR`). Selecting uninstall removes owned configuration and restores tracked originals when the destinations are free. Older backups without records are not restored automatically.

Preview changes before installing with:

```bash
./scripts/install.sh --harness codex --dry-run
```

When OpenCode is selected, restart it after install or config changes because it loads config only at startup.

## First-party skills and agents

The installer configures only files shipped with this repository under `skills/`, `agents/`, `commands/`, and `adapters/`. It does not download community skills or marketplace plugins.

First-party skills are linked individually into shared skill directories such as `~/.agents/skills`; existing unrelated skills remain in place. Older whole-directory links may be migrated and tracked backups restored when the destination is free. Do not import user-managed skills into the source tree. See [third-party skills](third-party-skills.md).

To contribute an original skill, create `skills/<name>/SKILL.md` and run the content lint and cross-harness verification. External contributions require a provenance and license review prior to inclusion.

## What install changes

The installer creates symlinks for selected tools and writes the generated OpenCode config only when OpenCode is selected. It also refreshes first-party entries in `~/.agents/skills` on every installation; other compatible tools may discover shared skills through it. Unselected tools' dedicated configuration is unchanged. For Codex, the installer manages only `~/.codex/AGENTS.md`, `~/.codex/agents`, and its own per-skill links under `~/.codex/skills`; it leaves `config.toml`, auth, sessions, caches, the Codex-managed `.system` skills, and other Codex state untouched.

See [Symlink map](./symlink-map.md) for the full source-to-target mapping.

The OpenCode config is generated at `~/.config/opencode/opencode.jsonc` because OpenCode needs an absolute instructions path for the local clone. The generated file includes a marker comment and should not be committed.

The generated OpenCode config also sets `skills.paths` to this repository's absolute `skills/` path. Codex discovers the same portable skills through `~/.agents/skills`; its workflow command skills (named after the canonical commands) are linked per skill into `~/.codex/skills` so they do not appear in other harnesses.

The installer also links `instructions/AGENTS.md` to `~/.config/opencode/AGENTS.md` so OpenCode's auto-loaded global instructions cannot drift from the canonical file.

## Validate

Run:

```bash
./scripts/verify.sh
```

Without flags, verification checks all supported tools; this default is unchanged. For a partial install, use the matching `--harness` flags printed by the installer. Repeat `--harness` to validate multiple tools, or use `--all` explicitly for every tool.

The verifier checks:

- Harness commands available on `PATH`.
- Required repository files exist.
- Symlinks point to this clone.
- The generated OpenCode config points to this clone.
- Git aliases `sync`, `resync`, and `feature` are available, reported as warnings if absent.

Missing selected harness commands are reported as issues. Install only the tools you need, then rerun the verifier for those harnesses:

```bash
./scripts/verify.sh --harness codex
./scripts/verify.sh --harness claude
./scripts/verify.sh --harness opencode
./scripts/verify.sh --harness copilot
./scripts/verify.sh --harness antigravity
```

## Git aliases

The repository workflow expects these user-level aliases:

```ini
[alias]
    sync = !git fetch upstream && git merge upstream/$(git branch --show-current) && git push origin HEAD
    resync = !git fetch upstream && git reset --hard upstream/$(git branch --show-current) && git push origin HEAD --force-with-lease
    feature = "!f() { test -n \"$1\" || { echo \"usage: git feature <branch-name>\"; return 1; }; git checkout main && git resync && git checkout -b \"$1\"; }; f"
```

These aliases are for fork-mode repositories. In direct-mode repositories, use the manual workflow documented in [Git repo flow](./git-repo-flow.md).

`git sync`, `git resync`, and `git feature` all push the current branch, so agents never run them on a protected branch (`main`, `master`) — run them yourself when needed; see the [push policy](./git-repo-flow.md#push-policy).

## Update an existing setup

Pull the latest repository changes, then rerun install and validation:

```bash
git pull --ff-only
./scripts/install.sh
```

Reselect the tools to refresh and run the printed verification command. Selections are not stored. Installation is additive: selecting fewer tools does not remove previously installed configuration. Rerunning `install.sh` is safe for paths already managed by this repository. Existing non-managed files are backed up before replacement.

If OpenCode was selected, restart it after update so it reloads generated config, instructions, agents, commands, and skills.

## Rename and relocation

Existing clones can keep their directory names. The installer resolves the repository root at runtime; command names, skill identifiers, configuration keys, and managed destination paths are unchanged by the rebrand.

Existing OpenCode configs with the legacy installer marker remain valid when their paths point to the current clone. Rerunning `install.sh --harness opencode` backs up the old config and writes the new `code-agent-harness` marker. Uninstall continues to recognize both current and historical managed configs.

If you move or rename a clone, its absolute symlinks and generated configuration still point to the previous location. From the new repository root, refresh every previously configured tool. For an all-tools installation:

```bash
./scripts/install.sh --all --dry-run
./scripts/install.sh --all
./scripts/verify.sh --all
```

For a subset, replace `--all` with the matching `--harness` flags on all three commands.

Restart your coding-agent tools afterward so they reload instructions, skills, and configuration. Moving the directory is optional.

### Manual GitHub actions

The repository contents prepare for the rename; installation does not change GitHub settings or git remotes.

1. Rename the GitHub repository to `alonsovndev/code-agent-harness`.
2. Set the About description to: "A portable development harness for AI coding agents, skills, commands, instructions, and workflows."
3. Set the topics to `ai-agents`, `coding-agents`, `developer-tools`, `claude-code`, `codex`, `opencode`, `github-copilot`, `ai-development`, `agentic-workflows`, and `agent-harness`.
4. After the GitHub rename, update each clone's remote:

   ```bash
   git remote set-url origin https://github.com/alonsovndev/code-agent-harness.git
   ```

5. Update external documentation or bookmarks and confirm repository and pull-request links resolve under the new name.

## Uninstall

Run:

```bash
./scripts/uninstall.sh
```

Choose tools from the terminal menu, or use the same explicit selection flags as installation:

```bash
./scripts/uninstall.sh --harness codex --dry-run
./scripts/uninstall.sh --harness codex --harness opencode
./scripts/uninstall.sh --all
```

`uninstall.sh` removes only selected symlinks that point into this repository and, when OpenCode is selected, its recognized generated config. It leaves unselected tools' configuration and non-managed files intact. Dry runs show planned removals without writing or deleting anything. Tracked backups are restored automatically when the original destination is free; untracked backups require manual recovery.

Selective uninstall retains `~/.agents/skills` so other tools can continue using shared skills. Only choosing **All** or passing `--all` removes those shared first-party links; selecting every tool individually still retains it.

## Restore a backup

Backups are written next to the original target path with `.backup-<timestamp>` appended. Restore manually by moving the desired backup back to the original path.

Example:

```bash
mv ~/.claude/AGENTS.md.backup-20260817120000 ~/.claude/AGENTS.md
```

## Known local-only state

Do not copy or commit these files from a machine config directory:

- Auth files and tokens.
- Session stores.
- Cache directories.
- Logs and telemetry.
- Provider credential files.

Use the harness login flow on each machine instead.
