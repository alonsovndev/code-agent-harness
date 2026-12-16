# Code Agent Harness

**One engineering playbook. Whichever AI coding tool you choose.**

[![CI](https://github.com/alonsovndev/code-agent-harness/actions/workflows/ci.yml/badge.svg)](https://github.com/alonsovndev/code-agent-harness/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/alonsovndev/code-agent-harness)](https://github.com/alonsovndev/code-agent-harness/releases/latest)
[![MIT License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

![Code Agent Harness: shared engineering playbook for five AI coding CLIs](assets/hero.svg)

Created by **[Alonso Villanueva](https://alonsovndev.com)** as a reusable engineering setup for day-to-day AI-assisted software development.

Code Agent Harness is an **open-source, first-party configuration toolkit** for engineers who use **Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI, or Antigravity CLI**. It keeps reusable instructions, specialist agents, skills, and workflow expectations consistent when you **manually switch** between tools.

**You bring your code and preferred AI tool. The harness supplies a repeatable way to work.**

Code Agent Harness is an independent open-source project, not affiliated with or endorsed by any supported AI vendor or skills.sh. Third-party names identify compatibility targets only; see [Third-party notices](THIRD_PARTY_NOTICES.md).

## Why use it?

Without a common setup, each coding assistant can require separately maintained instructions, commands, and review criteria. Code Agent Harness gives you:

- **One source of truth:** versioned engineering rules, first-party skills, agents, and command equivalents.
- **Repeatable workflows:** 27 canonical commands for planning, development, reviews, debugging, tests, and releases.
- **Portable handoffs:** move from Claude to Codex (or another CLI) with an explicit, inspectable Markdown summary.
- **Human control:** existing repository rules, quality gates, provider permissions, and approval boundaries stay in place.
- **Cross-platform setup:** macOS, Linux, WSL2, and native Windows 11.

This is **not another AI model**, an auto-routing service, or a multi-agent system that silently runs several providers together. Installing it **does not** install or authenticate any AI vendor.

## See it in 30 seconds

![Code Agent Harness workflow: resume, analyze, implement, verify, create PR and review](assets/workflow.svg)

For example, in the checkout of an existing project:

| Task | Claude Code / OpenCode | Codex CLI |
|---|---|---|
| Pick up unfinished work | `/resume-work` | `$resume-work` |
| Check possible side effects | `/impact-analysis "change booking rules"` | `$impact-analysis "change booking rules"` |
| Plan or implement | `/start-work "add a validation rule"` | `$start-work "add a validation rule"` |
| Run project quality gates | `/verify-changes` | `$verify-changes` |
| Create a PR from a safe branch | `/create-pr` | `$create-pr` |
| Hand off to another session | `/handoff-work` | `$handoff-work` |

Copilot exposes equivalent named prompts; Antigravity exposes related first-party skills rather than the complete named command set. **The syntax differs, not the intended engineering standards.** See the [full command matrix](docs/harness-matrix.md).

**Try it:** [5-minute quickstart](docs/quickstart.md) · [Real engineering examples](docs/example-workflows.md) · [How it works](docs/architecture-overview.md).

## Quickstart — install without cloning

The repository was recreated with a clean commit history while retaining the project name and release numbering. Versions v0.1.0 through v0.3.1 are historical and their original download URLs are no longer available from this repository. The first planned release from this repository is v0.3.2. Check [latest releases](https://github.com/alonsovndev/code-agent-harness/releases/latest) before installing; use the Homebrew tap only after its formula has been updated to a publicly available release. Existing installations are not automatically removed.

Choose **one** installation method. Homebrew is recommended on macOS, Linux or WSL2 if already installed. Native Windows can use the PowerShell bootstrap; see [WinGet package status](docs/winget.md) for the separately approved community catalog channel.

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

For existing standalone or clone-based installations, follow the [migration guide](docs/homebrew.md#migrate-from-a-standalone-installation) first. Do not mix installation channels.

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

**Diagnostics (v0.2.0):** run `cah doctor` for a read-only health report of the installed release, PATH, managed tools, provider executables and configuration. Use `cah doctor --harness codex --verbose` for detailed diagnostics. No repair, network or provider calls are made; see [Troubleshooting](docs/troubleshooting.md).

## Developer checkout (optional)

**Before installing:** install/sign into the coding CLI(s) you want to use separately. Review the installer: it manages selected user configuration paths and makes backups where necessary. No release download is required for this developer setup.

<details>
<summary><strong>macOS / Linux / WSL2 (Bash)</strong></summary>

~~~bash
git clone https://github.com/alonsovndev/code-agent-harness.git
cd code-agent-harness

./scripts/install.sh --harness claude --harness codex --dry-run
./scripts/install.sh --harness claude --harness codex
./scripts/verify.sh --harness claude --harness codex
~~~

Use `--all` to configure every supported tool. WSL2 is a **separate Linux environment**; invoke these commands inside the distribution.

</details>

<details>
<summary><strong>Native Windows 11 (PowerShell)</strong></summary>

~~~powershell
git clone https://github.com/alonsovndev/code-agent-harness.git
Set-Location code-agent-harness

& .\scripts\windows\install.ps1 -Harness @('claude','codex') -DryRun
& .\scripts\windows\install.ps1 -Harness @('claude','codex')
& .\scripts\windows\verify.ps1 -Harness @('claude','codex')
~~~

Native Windows uses fingerprint-verified **managed copies** instead of Unix symlinks; see [Windows installation and recovery](docs/windows.md). No administrator privileges or Developer Mode required.

</details>

Next, **open your actual software project** (not the harness repository) and launch your preferred coding CLI. Run its `resume-work` or `start-work` entry point there. The harness configures the assistant globally; you do not need to clone it into every application.

**Updating:** in a development checkout, `git pull --ff-only` and rerun the selected installer/verification commands. On Windows, refresh copies explicitly. See [Setup and replication](docs/setup-and-replication.md).

See [published releases](https://github.com/alonsovndev/code-agent-harness/releases) for versioned archives and checksums.

## How it works

![Code Agent Harness architecture: repository, local install and separate coding CLIs](assets/architecture.svg)

The repository contains:

| Location | Responsibility |
|---|---|
| `instructions/` | Shared rules, coding conventions, and stack-specific guidelines |
| `skills/` | Original first-party, reusable engineering playbooks |
| `agents/` | Specialist reviewer, engineering, and domain-agent definitions |
| `commands/` and `adapters/codex/skills/` | Provider-specific entry points for the 27 canonical workflows |
| `orchestration/` | Handoffs, task templates, quality gates, and routing guidance |
| `scripts/` | Safe setup, verification, uninstall, release bootstrap, and self-tests |
| `docs/` | Architecture, usage, safety, troubleshooting, and contribution guides |

**Important:** workflows and review formats are *statically checked for consistency* across Claude, Codex, OpenCode, and Copilot. Antigravity uses related shared skills. Identical wording does **not** guarantee identical model behavior or execution permissions. User sessions, provider subscriptions, and credentials remain separate.

## Optional third-party skills

Use independently installed [skills.sh](https://skills.sh) skills **alongside**, not inside, the first-party harness. For example, install **Impeccable once globally** for multiple frontend projects instead of maintaining a copy in every repository:

~~~bash
npm install -g skills  # requires a supported Node.js runtime (22.20+)
cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex
cah skills list --global
cah skills check  # read-only update check; not a security scan
~~~

When using a development checkout rather than an installed `cah` command, call `bash ./scripts/community-skills.sh` or the Windows `scripts/windows/community-skills.ps1` with the same arguments. **Nothing is installed automatically** by the harness; adding or updating requires an explicit skill and scope. Third-party skills need source, license, script, permission and audit review. See [Third-party skills and migration](docs/third-party-skills.md).

**Explore curated profiles without installing anything:**

~~~bash
cah skills catalog
cah skills profiles
cah skills profile frontend
cah skills plan frontend --agent claude --agent codex
~~~

The plan recommends global installations for reusable skills such as Impeccable and project-local installations for skills such as SEO. It **prints commands only**; review each source and run selected commands explicitly from the correct project. On macOS/Linux/WSL2, catalog commands require Python 3 (standard library only); the native Windows implementation uses PowerShell and does not require Python. See [Catalog contribution policy](catalog/README.md).

## Examples worth trying

- **Resume an interrupted feature:** `/resume-work` reads branch, status, and local changes; does not invent prior conversation history.
- **Investigate a failing pipeline:** `/debug-ci <run-id>` diagnoses an exact GitHub Actions run only with authorized access; never automatically reruns CI.
- **Prevent a regression:** `/generate-tests <scope>` adds scoped tests using your existing project framework; `--plan` is read-only.
- **Understand a change's blast radius:** `/impact-analysis "change appointment limits"` maps visible code paths, contracts, data and tests before editing.
- **Review before merging:** `/review-pr <PR-number>` gives evidence-based findings; approval and merging remain human actions.

Start with [concrete scenarios and sample outputs](docs/example-workflows.md) or the [full workflow matrix](docs/harness-matrix.md).

## Safety and limitations

- Only **original first-party** skills, commands, agents, and instructions ship with this project. No community marketplace packages are bundled.
- First-party skills are installed **individually** in shared directories, so separately installed community skills such as Impeccable can coexist without being bundled or overwritten. Upgrade the harness before adding community skills; see [Third-party skills and migration](docs/third-party-skills.md).
- Existing user config paths are backed up when the installers claim them. The repo deliberately avoids provider authentication, caches, telemetry, and session state.
- Review-only workflows should remain read-only; some provider permission controls differ and are **not** equivalent to a hard sandbox.
- No automatic provider invocation, shared chat history, model switching, GitHub merging, or production deployment is provided.
- Vendor tooling, pricing, authentication, and supported config paths are determined by each provider; verify loading with the installed version.

See [Security and setup](docs/setup-and-replication.md), [Known platform limitations](docs/harness-matrix.md#known-limitations), [Third-party notices](THIRD_PARTY_NOTICES.md), [Content provenance](CONTENT_PROVENANCE.md), [Privacy notice](PRIVACY.md), and [Security policy](SECURITY.md).

## Documentation

| You want to... | Start here |
|---|---|
| Install and use the harness for the first time | [Quickstart](docs/quickstart.md) |
| Install, upgrade or migrate with Homebrew | [Homebrew guide](docs/homebrew.md) |
| Understand architecture and the platform boundary | [Architecture overview](docs/architecture-overview.md) |
| Follow real daily engineering scenarios | [Example workflows](docs/example-workflows.md) |
| Switch between Claude, Codex, and other tools | [Switching AI tools](docs/switching-ai-tools.md) |
| Compare all commands and agents | [Harness matrix](docs/harness-matrix.md) |
| Configure Windows natively | [Windows guide](docs/windows.md) |
| Troubleshoot installation or skills discovery | [Troubleshooting](docs/troubleshooting.md) |
| Find and plan community skills | [Catalog and profiles](catalog/README.md) |
| Manage third-party skills safely | [Third-party skills and migration](docs/third-party-skills.md) |
| Prepare a versioned release | [Release guide](docs/releasing.md) |
| Share the project with colleagues | [Social launch kit](docs/social-launch-kit.md) |

## Contributing

Feedback, issues, and focused PRs are welcome. New commands must be implemented consistently across the four named command adapters, use first-party skills, and respect existing safety/approval boundaries. Check [CONTRIBUTING.md](CONTRIBUTING.md), run `./scripts/test-all.sh`, and open a PR to `main`.

If the project helps your engineering workflow, [star the repository](https://github.com/alonsovndev/code-agent-harness) or [open a discussion via an issue](https://github.com/alonsovndev/code-agent-harness/issues). Real-world reports on Windows, WSL2, and CLI behavior are especially useful.

---

Built and maintained by **[Alonso Villanueva](https://alonsovndev.com)** · [GitHub](https://github.com/alonsovndev) · [MIT License](LICENSE).
