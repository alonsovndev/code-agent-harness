# 5-minute quickstart

**Goal:** configure two coding CLIs and try one safe, real workflow. You don't need to deploy, tag a release, or use multiple models at once.

## Before you begin

Install and authenticate your chosen provider CLI separately (for example Claude Code or Codex CLI). Use a machine where you may adjust your user-level coding-tool config. The harness installer manages selected paths and keeps backups of displaced files; review the installer before executing it; a developer checkout supports a dry run.

## Step 1 — install the published release

The repository was recreated with a clean commit history while retaining the project name and release numbering. Versions v0.1.0 through v0.3.1 are historical and their original download URLs are no longer available from this repository. The first planned release from this repository is v0.3.2. Check [latest releases](https://github.com/alonsovndev/code-agent-harness/releases/latest) before installing; use the Homebrew tap only after its formula has been updated to a publicly available release. Existing installations are not automatically removed.

Choose **one** installation method. Homebrew is recommended on macOS, Linux or WSL2 if already installed. Native Windows uses PowerShell; see [WinGet package status](winget.md).

### Homebrew — macOS / Linux / WSL2

For a new installation with [Homebrew](https://brew.sh/) already on PATH:

~~~bash
brew install alonsovndev/tap/code-agent-harness
cah version
cah setup
cah status
cah doctor
cah verify
~~~

**Installation and configuration are separate:** Homebrew installs the actual `cah` CLI; `cah setup` opens the tool checklist and configures only the selected assistants. Install and authenticate those assistants separately. Restart any running assistant after setup.

For existing standalone or clone-based installations, follow the [migration guide](homebrew.md#migrate-from-a-standalone-installation) first. Do not mix installation channels.

Update with `brew upgrade code-agent-harness` followed by `cah setup --managed`. Uninstall configuration with `cah uninstall --all` before removing the formula with `brew uninstall code-agent-harness`.

### Standalone release bootstrap — without Homebrew

Download and review the bootstrap before running it. It resolves the latest stable release and checks its archive digest.

#### macOS / Linux / WSL2

~~~bash
curl -fsSLo cah-bootstrap.sh https://raw.githubusercontent.com/alonsovndev/code-agent-harness/main/scripts/bootstrap.sh && bash cah-bootstrap.sh
~~~

#### Native Windows (PowerShell)

~~~powershell
& { $installer = Join-Path $env:TEMP 'cah-bootstrap.ps1'; Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/alonsovndev/code-agent-harness/main/scripts/windows/bootstrap.ps1' -OutFile $installer -UseBasicParsing -ErrorAction Stop; & $installer }
~~~

Choose tools in the checklist: Up/Down moves, Space toggles, Enter confirms, A selects/clears all, and Esc or Q cancels. No tool is preselected. Optionally approve user PATH setup. Open a new terminal after PATH setup, or follow the printed manual instructions. The bootstrap configures existing coding tools; it does not install or authenticate them.

~~~bash
cah version
cah status
cah doctor
cah verify
~~~

With v0.2.0+, `cah verify` checks the managed tools by default. Use explicit `--harness` flags to inspect a subset or `--all` to inspect every supported tool. Noninteractive installs require explicit tool selection (`--harness` or `--all`; PowerShell `-Harness` or `-All`). For a fixed version, pass a tag actually published in this repository, such as `--version v0.3.2` or `-Version v0.3.2` once available. The bootstrap URL follows the moving `main` branch; a published tag can be used to pin the script.

**Standalone update:** Starting with v0.2.0, `cah update` refreshes the latest stable release for tools already managed by this installation. `cah status` lists these tools, and `cah verify` checks them by default. Use `cah install --harness NAME` to add a tool, or explicit `--harness` / `--all` to override the update selection. Existing v0.1.0/v0.1.1 users should specify the version and their existing tool selection for the first upgrade. Updates leave PATH alone unless explicitly requested. Discovery uses existing managed links on Unix and the native ownership ledger on Windows; it does not adopt unrelated vendor configurations. If no managed tools are found, specify tools explicitly.

For detailed Homebrew setup and troubleshooting, see [Homebrew installation](homebrew.md). For clone-based dry-run and setup see the [README](../README.md). Windows has its own [backup and managed-copy behavior](windows.md).

## Step 2 — open a real project

Leave the harness checkout. Open an application repository you own in a terminal:

~~~bash
cd /path/to/your-app
git status --short --branch
claude
~~~

Inside Claude Code, type:

~~~text
/resume-work
~~~

This command is **read-only**: it identifies the current branch, working-tree changes, observed context and one suggested next action. It does not implement changes or change Git state.

## Step 3 — try the equivalent in Codex

Exit Claude Code, stay inside the same repository, and run:

~~~bash
codex
~~~

Inside Codex, invoke:

~~~text
$resume-work
~~~

The same source instructions and evidence conventions apply. Compare the outputs; exact model wording and capabilities can differ.

## Step 4 — try a real feature only when ready

In your chosen CLI, invoke the provider-specific `start-work` entry point and describe an actual acceptance criterion. Small tasks may create a working branch and implement with repository checks. Larger tasks should stop for an approved plan.

Use `/verify-changes --plan` to preview relevant checks without running them, or `/handoff-work` to produce portable Markdown for a separate CLI session.

## Step 5 — know the safety boundaries

- The harness never installs or signs in to Claude, Codex, or any other provider.
- It does not copy chat history, credentials or permission decisions between tools.
- Static parity tests are not proof of identical runtime answers.
- Review-only workflows should not change your repository. Working flows such as `start-work` and `generate-tests` have different scopes; read command docs first.
- The archive checksum is not an independent digital signature.

For all 27 commands and provider entry points, see [Harness matrix](harness-matrix.md). For Windows, see [Native Windows guide](windows.md).
