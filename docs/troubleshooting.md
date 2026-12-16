# Troubleshooting

Use this guide when harness validation fails or a harness does not load the expected agents, skills, or instructions.

## Homebrew package installed but workflows are missing

Homebrew installs the CLI, not provider configuration. Check the package and active executable:

~~~bash
brew list --versions code-agent-harness
command -v cah
"$(brew --prefix)/bin/cah" version
"$(brew --prefix)/bin/cah" status
~~~

For a new installation, run `cah setup`, select your tools, then run `cah doctor` and `cah verify`. Restart your coding assistants (for example, Claude Code) and try `/resume-work` or `/start-work` in a project. For Codex, use the corresponding `$resume-work` or `$start-work` skill.

If a previous standalone CLI is still on PATH, the Homebrew executable may show a newer version than bare `cah`. Do not blindly reinstall or replace links.

## Homebrew setup reports another installation owns the current source

This is a safety guard, not a failed package installation. Use the previous installation's CLI to remove its managed configuration, then archive its confirmed source and launcher symlinks. Follow the [step-by-step migration guide](homebrew.md#migrate-from-a-standalone-installation). Preserve release directories, backups, the ledger and all vendor credentials. Do not use `rm -rf` on the harness data directory.

## Homebrew reports outdated Command Line Tools

A verified formula download can still fail to install if Homebrew requires newer Apple Command Line Tools. On macOS, list available updates:

~~~bash
softwareupdate --list
~~~

Install the compatible Command Line Tools update offered by System Settings, or run `sudo softwareupdate --install "EXACT LABEL FROM SOFTWAREUPDATE"` with the actual label from your machine. Do not assume a fixed Xcode version or install a full macOS upgrade solely to update the tools. Check the installed package and retry:

~~~bash
pkgutil --pkg-info=com.apple.pkg.CLTools_Executables
brew install alonsovndev/tap/code-agent-harness
~~~

For other cases, see [Apple Developer Downloads](https://developer.apple.com/download/all/). Keep an existing standalone installation intact until the Homebrew package installs successfully.

## Homebrew tap trust warnings

Warnings for unrelated taps (for example, HashiCorp, Microsoft or MongoDB) do not mean this formula failed. Review the actual installation error. If your Homebrew version requires trust for Code Agent Harness, review the formula and use `brew trust --formula alonsovndev/tap/code-agent-harness` if you choose to trust it. Avoid granting blanket trust to unrelated taps. See [Homebrew tap trust](https://docs.brew.sh/Tap-Trust).

## Diagnose an installed release (v0.2.0+)

Run from any terminal:

~~~bash
cah doctor
cah doctor --harness codex --verbose
~~~

Doctor uses managed-tool discovery by default. Pass repeatable `--harness NAME` or `--all` to inspect specific providers, including ones not yet configured. It reports the installed source, CLI discoverability, local provider commands and configuration verification. Optional prerequisites (Git, Python 3, skills.sh) are informational or warnings, not blocking provider failures. Exit codes: 0 = no blocking issues (warnings possible), 1 = unhealthy or no managed tools, 2 = invalid arguments.

Doctor does not execute coding providers, read account tokens, fetch updates, install tools, change PATH, or repair managed files. It reuses the configuration checks from verify. Unix checks symlinks and content contracts; native Windows checks the recorded fingerprints and generated configuration. A healthy report does not prove a vendor actually loads the instructions. Preserve user edits and review diagnostics before reinstalling. Doctor requires a runnable CLI. If the launcher is missing or broken, recover it using the original distribution channel (Homebrew or the reviewed standalone bootstrap). Do not mix channels.

## Windows troubleshooting

Native Windows uses scripts/windows/install.ps1, verify.ps1 and uninstall.ps1, not the Bash commands below. To check only managed content (without launching vendors), run: `& .\scripts\windows\verify.ps1 -Harness @('codex') -SkipCliCheck`. If a managed fingerprint differs, preserve the modified file and reconcile intentionally; never delete the ledger to suppress the error. See [Windows installation and safety](./windows.md).

## Installer requires a tool selection

Both install and uninstall show a selection menu only when standard input and output are terminals. For automation or redirected input/output, pass repeatable `--harness NAME` flags or `--all`:

```bash
./scripts/install.sh --harness codex
./scripts/uninstall.sh --harness codex --dry-run
```

Missing selections in noninteractive runs exit with usage status `2` before changes, including with `--dry-run`. Existing scripts that relied on the previous all-tools default must add `--all`.

## Verify reports missing commands

`scripts/verify.sh` checks selected harness commands on `PATH`. With no options, it checks `codex`, `claude`, `opencode`, `copilot`, and `agy`.

Install the missing harness or verify only the harnesses you use:

```bash
./scripts/verify.sh --harness codex
./scripts/verify.sh --harness claude
./scripts/verify.sh --harness opencode
./scripts/verify.sh --harness copilot
./scripts/verify.sh --harness antigravity
```

## Verify reports a missing or wrong symlink

For installed releases, review `cah doctor --verbose` and refresh only the affected provider with `cah install --harness NAME` (standalone) or `cah setup --harness NAME` (Homebrew). Preserve local edits before refreshing. For a development checkout, run from the repository root:

```bash
./scripts/install.sh
```

Select the affected tools, then run the verification command printed by the installer. Verification without flags still checks all tools.

If the target path already existed, `install.sh` creates a `.backup-<timestamp>` copy before replacing it.

## OpenCode does not load the shared instructions

Rerun setup so the generated config points to the current clone path:

```bash
./scripts/install.sh --harness opencode
```

Then restart OpenCode. It loads config at startup and does not hot-reload config changes.

## OpenCode does not load shared skills

Rerun setup so the generated config points `skills.paths` to this clone's `skills/` directory:

```bash
./scripts/install.sh --harness opencode
./scripts/verify.sh --harness opencode
```

Then restart OpenCode. Running sessions keep using the already-loaded config.

## OpenCode config points to an old clone

The generated file is `~/.config/opencode/opencode.jsonc`.

Run:

```bash
./scripts/install.sh --harness opencode
./scripts/verify.sh --harness opencode
```

The installer backs up the old generated file and writes a new one with the current repository path.

## Git alias checks fail

The workflow expects `sync`, `resync`, and `feature` aliases for fork-mode repositories.

Add them to the global git config only if your team uses the documented fork workflow. See [Setup and replication](./setup-and-replication.md#git-aliases).

For direct-mode repositories, use the manual workflow in [Git repo flow](./git-repo-flow.md).

## Copilot instruction links are project-specific

The Copilot global instructions may reference project-level knowledge documents. If a target project does not have those files, treat the references as optional project context and rely on the global rules in this repository.

## Antigravity does not load the shared skills or agents

Antigravity chains global config from `~/.gemini/config/`. Confirm the symlinks are in place:

```bash
./scripts/install.sh --harness antigravity
./scripts/verify.sh --harness antigravity
```

Then run `agy` and check `/skills` (shared skills) and `/agents` (registered agents). If skills do not appear, your installed `agy` version may read the global skills path from `~/.gemini/antigravity-cli/skills/` instead of `~/.gemini/config/skills/` — some Antigravity docs reference both. Update `scripts/install.sh` and `scripts/uninstall.sh` to the path your version honors.

## Restore previous config

**Current installers track displaced user configuration and restore backed-up files and links during uninstall** when a managed target can be removed safely and its original destination is free. Use `--dry-run` to inspect changes first.

On macOS, Linux and WSL2:

```bash
./scripts/uninstall.sh --harness codex --dry-run
./scripts/uninstall.sh --harness codex
```

For native Windows, use the [PowerShell uninstall guide](./windows.md#managed-backup-and-safety-behavior). The Windows installer refuses to remove managed paths modified since installation.

Backups created by older/untracked installers are **not** restored automatically. Restore only a known backup after verifying the target path is free; never overwrite an occupied destination or move secrets into this repository.

## Codex does not load shared instructions, agents, or workflows

Confirm the managed global paths and Codex CLI version:

```bash
./scripts/install.sh --harness codex
./scripts/verify.sh --harness codex
codex --version
```

Codex reads global instructions from `~/.codex/AGENTS.md`, custom agents from `~/.codex/agents/`, and shared skills from `~/.agents/skills/`. Workflow command equivalents use `$<command>` (for example, `$commit`) and are linked per skill from `adapters/codex/skills/` in this repo into `~/.codex/skills/` — check those links if a workflow skill is missing. Restart Codex if a changed skill does not appear.
