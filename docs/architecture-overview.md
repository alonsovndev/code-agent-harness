# Architecture overview

![Architecture diagram: shared first-party configuration and five separate AI coding tools](../assets/architecture.svg)

## The problem this solves

AI coding tools often use different config formats for global instructions, subagents, slash commands and skills. Copying/pasting rules into each tool creates drift. Code Agent Harness provides **one version-controlled source** and platform adapters.

## Components

| Component | Files | Responsibility |
|---|---|---|
| Global instructions | `instructions/` | Canonical rules and stack-specific guidance |
| Skills | `skills/*/SKILL.md` | Original first-party role and task playbooks |
| Agent definitions | `agents/{claude,codex,opencode,copilot,antigravity}/` | Equivalent specialists with provider-specific formats |
| Workflow commands | `commands/` and `adapters/codex/skills/` | Canonical named entry points, one provider mapping each |
| Workflow contracts | `skills/workflow-contracts/` | Evidence, approval and reporting standards |
| Distribution | `scripts/bootstrap.sh`, `scripts/windows/bootstrap.ps1`, `packaging/homebrew/` | Checksummed releases and Homebrew package; no provider installation |
| Runtime setup | `scripts/install.sh`, `scripts/windows/install.ps1` | User-level links or managed copies; does not manage authentication |
| Verification | `scripts/verify.sh`, `scripts/test-all.sh`, `scripts/windows/test-windows.ps1` | CLI/config parity and platform-safe self-tests |

## Installation channels and ownership

~~~mermaid
flowchart TD
    A[Versioned GitHub Release] --> B[Standalone bootstrap]
    A --> C[Homebrew formula and tap]
    B --> D[User release directory]
    C --> E[Stable Homebrew opt path]
    D --> F[Unix current source alias]
    E --> F
    F --> G[Selected user configuration links]
    A --> H[Native Windows PowerShell]
    H --> I[Fingerprint-checked managed copies]
~~~

Only one source owns the Unix current alias at a time. Homebrew installs the CLI and resources; `cah setup` creates user links explicitly. Standalone uses `cah update`; Homebrew uses `brew upgrade` then `cah setup --managed` to reconcile links. Native Windows remains separate from WSL2; the PowerShell bootstrap and upcoming WinGet portable package both use fingerprint-checked copies. See [WinGet packaging](winget.md). See [Homebrew installation](homebrew.md) and [release publication](releasing.md).

## Execution boundary

1. An engineer installs the selected configuration adapters.
2. The engineer starts **one** vendor CLI in an existing project.
3. That CLI loads its applicable instructions/skills/commands according to its own capabilities.
4. A command guides the assistant to inspect the project and follow shared workflow/evidence rules.
5. The engineer reviews results and chooses the next action.

The harness is not a central AI API, hosted control plane, agent executor or model router. It does not call Claude on behalf of Codex, manage vendor credentials or synchronize sessions. Antigravity uses shared skills as its closest available entry points and does not have full command-wrapper equivalence.

## Human-driven tool switching

![Workflow showing the engineering delivery path and optional manual handoff](../assets/workflow.svg)

The `handoff-work` command creates a secret-free Markdown summary containing objective, branch, completed and pending work, actual verification, decisions, and the next safe action. Copy it into a new CLI session manually and ask that tool to inspect the checkout. A handoff is **not** a background task.

## Security model and trade-offs

- **macOS/Linux/WSL2:** targeted symlinks to the selected source (checkout, standalone release, or Homebrew package through the stable alias). **Windows:** fingerprint-checked managed copies (not live symlinks).
- **First-party only:** no third-party skill marketplace or remote plugin installer.
- **No credential management:** provider sessions/auth and local trust state are deliberately outside version control.
- **Provider safety varies:** some agents' read-only intent is documented rather than hard-enforced by every vendor. Do not grant unrestricted credentials to review agents.
- **Parity is semantic:** scripts verify that expected instructions/adapters exist; actual assistant responses and permissions may differ.

Read the [harness matrix and platform limitations](harness-matrix.md), [switching guide](switching-ai-tools.md) and [deployment safety guide](deployment-readiness.md).
