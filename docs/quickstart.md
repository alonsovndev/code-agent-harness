# 5-minute quickstart

**Goal:** configure one coding assistant and try `/start-work` on a small, real engineering task. A second assistant is optional. Allow extra time for the provider to analyze, implement and run tests.

## Before you begin

Install and authenticate your chosen provider CLI separately (for example Claude Code or Codex CLI). Use a machine where you may adjust your user-level coding-tool config. The harness installer manages selected paths and keeps backups of displaced files; review the installer before executing it; a developer checkout supports a dry run.

## Step 1 — install the published release

Check [latest releases](https://github.com/alonsovndev/code-agent-harness/releases/latest) for available downloads. Use a package manager only when it offers a published release. If the package is unavailable, keep your existing installation or use the standalone release bootstrap or documented developer checkout.

Choose **one** installation method. Homebrew is recommended on macOS, Linux or WSL2 if already installed; use WinGet on native Windows when listed in the public catalog, or the standalone bootstrap otherwise.

### WinGet — native Windows 11 (x64)

Check whether the package is available in the public community catalog:

~~~powershell
winget search --id AlonsoVNDev.CodeAgentHarness -e --source winget
~~~

Only if the exact package is listed, install it and configure your chosen assistants:

~~~powershell
winget install --id AlonsoVNDev.CodeAgentHarness -e --scope user --source winget
cah version
cah setup
cah status
cah doctor
cah verify
~~~

If the package is not listed, use the native Windows PowerShell bootstrap below. Open a new terminal if the `cah` alias is not visible. For migration, upgrade, uninstall and catalog status, see the [WinGet guide](winget.md). Do not mix installation channels.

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

With v0.2.0+, `cah verify` checks the managed tools by default. Use explicit `--harness` flags to inspect a subset or `--all` to inspect every supported tool. Noninteractive installs require explicit tool selection (`--harness` or `--all`; PowerShell `-Harness` or `-All`). For a fixed version, pass a tag actually published in this repository, using `--version TAG` or `-Version TAG` (replace `TAG` with a published release tag). The bootstrap URL follows the moving `main` branch; a published tag can be used to pin the script.

**Standalone update:** Starting with v0.2.0, `cah update` refreshes the latest stable release for tools already managed by this installation. `cah status` lists these tools, and `cah verify` checks them by default. Use `cah install --harness NAME` to add a tool, or explicit `--harness` / `--all` to override the update selection. Existing v0.1.0/v0.1.1 users should specify the version and their existing tool selection for the first upgrade. Updates leave PATH alone unless explicitly requested. Discovery uses existing managed links on Unix and the native ownership ledger on Windows; it does not adopt unrelated vendor configurations. If no managed tools are found, specify tools explicitly.

For detailed Homebrew setup and troubleshooting, see [Homebrew installation](homebrew.md). For clone-based dry-run and setup see the [README](../README.md). Windows has its own [backup and managed-copy behavior](windows.md).

## Step 2 — open a real project

Use a disposable sample repository or an application repository you own, with an existing test suite and a clean working tree. Leave the harness checkout. For example:

~~~bash
cd /path/to/your-app
git status --short --branch
opencode
~~~

You can launch Claude Code with `claude` instead, if configured. Keep the provider's approval and permission controls enabled.

## Step 3 — try start-work

Use a small bug fix with explicit acceptance criteria. For example, in a task API where empty titles are already invalid, fix whitespace-only titles without changing the documented API contract:

~~~text
/start-work Fix the existing task-title validation so whitespace-only titles are rejected. Preserve the documented behavior and add a regression test. Do not push or open a pull request.
~~~

Enter this inside Claude Code or OpenCode, not the terminal shell. In Codex CLI, invoke `$start-work` with the same context.

The workflow inspects the repository, determines the scope, and may create a working branch, implement the change, run checks, and commit scoped changes locally by default after required checks pass. Use `--no-commit` to opt out. Medium and large/high-risk tasks pause for plan approval. Remote synchronization requires authorization. A dirty working tree requires a decision before branching. If you only want a plan, use `/start-work --plan` with the same context; this can write a local spec after confirmation (or remain inline when read-only) but does not create a branch or edit application code.

Review the actual branch, diff (including committed changes), regression test and check results. Do not treat a proposed plan or an unrun check as successful implementation. You may also use `/verify-changes --plan` to preview checks, then `/verify-changes` to run them when safe.

## Step 4 — optionally switch assistants

Run `/handoff-work` in the original assistant and review its Markdown summary. Exit that assistant, open a second configured tool in the same repository, and share the handoff. For example, in Codex:

~~~text
$resume-work
~~~

Ask it to reconcile the actual branch and changes with the handoff before continuing. The resume workflow is read-only. Conversation history, credentials and provider permissions do not transfer. Exact command syntax, capabilities and output can differ; see the [provider matrix](harness-matrix.md).

## Step 5 — know the safety boundaries

- The harness never installs or signs in to Claude, Codex, or any other provider.
- It does not copy chat history, credentials or permission decisions between tools.
- Static parity tests are not proof of identical runtime answers.
- Review-only workflows should not change your repository. Working flows such as `start-work` and `generate-tests` have different scopes; read command docs first.
- The archive checksum is not an independent digital signature.

For all 36 commands and provider entry points, see [Harness matrix](harness-matrix.md). For Windows, see [Native Windows guide](windows.md). For common setup and usage questions, see [FAQ](faq.md).
