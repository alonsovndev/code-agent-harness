# Native Windows 11 installation

Code Agent Harness supports native Windows PowerShell and Windows 11 with WSL2 as separate environments. WSL2 can use the [Homebrew package](homebrew.md) or the Linux Bash bootstrap inside WSL, with its own HOME, CLI installations, and configuration. Native Windows uses PowerShell scripts under scripts/windows and Windows user profile paths. Do not use the Unix Bash installer from Git Bash to configure native Windows applications. Homebrew is not a native Windows installer; [WinGet packaging](winget.md) was validated on historical v0.3.1; public catalog installation still requires a new validated release and community manifest approval.

## Prerequisites

- Windows 11 with PowerShell 7 or Windows PowerShell 5.1. Git is required only for clone-based installation.
- Install and authenticate Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI, or Antigravity independently. The harness never installs vendors or imports account tokens.
- No elevation or Developer Mode required. Native Windows uses verified managed copies rather than Unix symlinks. Copied files refresh only on explicit reinstall/update.

## Install from a repository clone

Run these commands in a PowerShell terminal:

~~~powershell
git clone https://github.com/alonsovndev/code-agent-harness.git
Set-Location code-agent-harness
& .\scripts\windows\install.ps1 -Harness @('claude','codex')
& .\scripts\windows\verify.ps1 -Harness @('claude','codex')
~~~

Use -All to select all supported tools; use -DryRun to preview without modifying targets. Selective uninstall keeps the shared skills until -All:

~~~powershell
& .\scripts\windows\install.ps1 -All -DryRun
& .\scripts\windows\install.ps1 -All
& .\scripts\windows\uninstall.ps1 -Harness @('opencode') -DryRun
& .\scripts\windows\uninstall.ps1 -Harness @('opencode')
~~~

The -SkipCliCheck verification flag checks managed files without requiring provider executables (used in CI); it is not proof the vendor tool actually loads its configuration.

## Native cah CLI

Installing creates the following two files:

- %LOCALAPPDATA%\CodeAgentHarness\bin\cah.ps1
- %LOCALAPPDATA%\CodeAgentHarness\bin\cah.cmd

The latest no-clone bootstrap offers to append that directory to your **user** PATH. Approve the prompt or pass `-AddToPath`; use `-NoPath` to opt out. Clone-based installs leave PATH unchanged. The machine PATH is never edited.

~~~powershell
cah status
cah version
# Available starting in v0.2.0:
cah doctor
cah install --harness claude --harness codex
cah verify --harness codex
cah uninstall --harness claude
~~~

Or execute the script directly without changing PATH:

~~~powershell
& "$env:LOCALAPPDATA\CodeAgentHarness\bin\cah.ps1" status
~~~

Direct PowerShell installer scripts accept -Harness, -All, -DryRun, while the cah wrapper accepts --harness, --all and --dry-run.

## No-clone release installation

Download and review the bootstrap before executing it. It resolves the latest stable release and checks its archive digest. After the repository recreation, check [latest releases](https://github.com/alonsovndev/code-agent-harness/releases/latest) first; historical versions through v0.3.1 are not downloadable from this repository. The first planned new release is v0.3.2.

~~~powershell
& { $installer = Join-Path $env:TEMP 'cah-bootstrap.ps1'; Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/alonsovndev/code-agent-harness/main/scripts/windows/bootstrap.ps1' -OutFile $installer -UseBasicParsing -ErrorAction Stop; & $installer }
~~~

Use Up/Down to move, Space to toggle, Enter to confirm, A to select/clear all, and Esc or Q to cancel. No tool is preselected. Optionally approve PATH setup. PowerShell execution policy may restrict downloaded scripts; inspect and unblock a reviewed file only if your policy permits it. Do not disable the policy globally.

Retrieve a pinned release's bootstrap script, review it, and run it:

~~~powershell
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/alonsovndev/code-agent-harness/v0.3.2/scripts/windows/bootstrap.ps1' -OutFile '.\cah-bootstrap.ps1'
Get-Content .\cah-bootstrap.ps1
& .\cah-bootstrap.ps1 -Version v0.3.2 -Harness @('codex','claude')
~~~

The pinned v0.3.2 example requires that tag to be published and available. The bootstrap verifies SHA-256, validates archive entries, and refuses tar links. A digest hosted next to the archive is not an independent digital signature.

Starting with v0.2.0, `cah update` refreshes tools already managed in the native ownership ledger. `cah status` lists them and `cah verify` checks them by default. Explicit tool flags remain supported. From v0.1.0 or v0.1.1, upgrade with an explicit version and tool selection:

~~~powershell
cah update --version v0.3.2 --harness codex --harness claude
~~~

Earlier version directories are retained under %LOCALAPPDATA%\CodeAgentHarness\install\releases. The CLI never chooses a model or moves provider sessions.

## Native Windows configuration targets

| Tool | Managed Windows target |
|---|---|
| Shared first-party skills | %USERPROFILE%\.agents\skills |
| Claude Code | %USERPROFILE%\.claude\AGENTS.md, CLAUDE.md, skills, agents, commands |
| Codex CLI | %USERPROFILE%\.codex\AGENTS.md, agents and individual workflow skills |
| OpenCode | %USERPROFILE%\.config\opencode\opencode.jsonc, AGENTS.md, agent, command |
| GitHub Copilot CLI | %USERPROFILE%\.copilot\skills, agents, .github\instructions, .github\prompts |
| Antigravity CLI | %USERPROFILE%\.gemini\config\AGENTS.md, skills, agents |

Provider discovery can vary by CLI version; confirm the actual native tool finds the installed files. The harness manages configuration only, not vendor authentication.

## Managed backup and safety behavior

- Pre-existing user files and directories are moved to uniquely named backup locations only when first claimed.
- The state ledger under %LOCALAPPDATA%\CodeAgentHarness\state\targets.json records every managed destination, original backup path and a content fingerprint.
- Reinstallation and uninstall refuse to overwrite/delete managed files modified outside the harness. Preserve those changes and intentionally reconcile before retrying.
- Selective uninstall preserves shared first-party skills; -All removes only first-party managed skill copies, preserving third-party entries and their parent directories. Legacy whole-directory managed copies are migrated before updating or uninstalling.
- Vendor secrets, sessions, caches, model settings, and the Codex .system skills are never managed.
- If you move a development checkout, reinstall from its new location to refresh managed copies and the active source pointer. Never commit machine-local state.

## Tests and limitations

Windows CI runs these PowerShell tests with PowerShell 7 and Windows PowerShell 5.1: isolated install, idempotence, dry-run, backup restoration, edit refusal, OpenCode path generation, selective uninstall, release bootstrap and update. CI does not invoke or log in to live coding vendors, and therefore does not prove that every vendor version discovers these paths.

Unlike the Unix symlink installation, Windows uses managed copies. Refresh configuration with cah install after changing the checkout or release version. WSL2 remains a separate installation using the existing Bash scripts.

## Community skills coexistence

Native Windows installs first-party skill **child directories** individually and tracks only those entries in the fingerprint ledger. It no longer replaces `%USERPROFILE%\.agents\skills`, `%USERPROFILE%\.claude\skills`, or the other provider skill roots wholesale. Existing third-party skills survive install, re-install and uninstall. An unowned skill that shares the name of a first-party skill causes a preflight error rather than an overwrite. See [Third-party skills](./third-party-skills.md) for migration instructions.
