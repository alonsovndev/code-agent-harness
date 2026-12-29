# Frequently asked questions

## What is Code Agent Harness?

An open-source, first-party configuration toolkit for reusable engineering instructions, skills, specialist agents and 36 workflow entry points across supported AI coding assistants. It is not an AI model, provider router, or automatic multi-provider orchestration service.

## Is it free? Do I need another subscription?

The harness is MIT-licensed and does not require its own subscription. Install and authenticate your preferred coding assistant separately. Provider pricing, usage limits and any API charges still apply.

## Do I need all five assistants or a copy in every project?

No. Configure only the assistants you use. The harness installs user-level configuration once per environment. Open your normal application repository and launch your assistant there. Keep repository-specific rules in the repository; the harness does not replace them.

## Which installation method should I use?

- Native Windows 11 (x64): use WinGet if the exact package is listed in the public catalog; otherwise use the reviewed PowerShell bootstrap. See [WinGet](winget.md) and [Windows setup](windows.md).
- macOS, Linux and WSL2: use [Homebrew](homebrew.md) if already installed, or the standalone bootstrap in the [quickstart](quickstart.md).
- Contributors can use a developer checkout as described in the [README](../README.md).

Choose one channel per environment. WSL2 and native Windows are separate environments. Native Windows ARM64 and x86 packages are not provided.

## What happens to my existing configuration?

Setup manages selected user-level configuration paths and backs up displaced files. Unix uses managed links; native Windows uses fingerprint-verified managed copies. Do not assume all settings merge automatically. Review existing configuration, backup messages and the [setup and migration guide](setup-and-replication.md) before installing or switching channels. Do not delete ledgers or vendor configuration to resolve conflicts.

## Why is the CLI installed but the workflows are missing?

For package-manager installs, run `cah setup`, choose your assistants, then run `cah status`, `cah doctor` and `cah verify`. Restart the coding assistant and open an application repository. Make sure the provider CLI is separately installed and authenticated. See [Troubleshooting](troubleshooting.md) if the workflow is still missing. Passing local checks does not prove the provider has loaded every configuration file.

## Where do I enter start-work?

Inside a configured assistant, not in PowerShell, Bash or Zsh. Use `/start-work` in Claude Code or OpenCode, `$start-work` in Codex CLI, or the named Start Work prompt in Copilot. Antigravity uses `/work-execution` for this workflow. See the [provider matrix](harness-matrix.md).

## Does start-work change files or commit?

It is a working workflow: it may create a branch, edit application code, run checks, and commit scoped changes locally by default after required checks pass. Use `--no-commit` to opt out. Medium and large/high-risk changes pause for plan approval. Remote synchronization requires authorization too. It does not push or open a PR without a separate request. Use `/start-work --plan` with the task context to prepare a local spec after confirmation (or inline if read-only) without branching or editing application code. A read-only workflow such as `/resume-work` is a better first choice if you do not want any file changes. Provider permissions and repository rules still apply; review actual actions and results.

## Can I change assistants during a task?

Yes, manually. Use `/handoff-work` (or the provider equivalent) to produce a Markdown summary, inspect it, then share it with the next assistant. Reconcile the actual branch, changes and check results before continuing. Chat history, credentials and approvals are not synchronized. See [Switching AI tools](switching-ai-tools.md).

## Is the harness a security sandbox?

No. Its instructions and workflow contracts guide assistants, and local verification checks managed configuration. They do not guarantee identical model behavior or enforce all permission boundaries. Use provider permissions, least privilege, repository protections and human review. See the [security policy](../SECURITY.md) and [privacy notice](../PRIVACY.md).

## Can I use community skills?

Yes, independently of the bundled first-party content. Review upstream source, licenses, scripts and permissions before installation. The reference catalog is not an endorsement or security audit. See [Third-party skills](third-party-skills.md).

## How do I update or uninstall?

Use your original installation channel. Homebrew and WinGet upgrades require refreshing the configured assistants with `cah setup --managed` (or `cah setup` if none are managed). Standalone installations use `cah update`. Verify the result with `cah doctor` and `cah verify`.

Before removing a package, close assistants, preview configuration cleanup with `cah uninstall --all --dry-run`, then run `cah uninstall --all` and resolve any backup warnings. Remove the package only after cleanup succeeds. Follow the channel-specific instructions in [Homebrew](homebrew.md), [WinGet](winget.md), or [setup and replication](setup-and-replication.md).

## Where should I report problems?

Open an [issue](https://github.com/alonsovndev/code-agent-harness/issues) with the operating system, installation channel, harness version, affected assistant and redacted diagnostic output. Never attach tokens, credentials, private code or session logs containing sensitive data. Follow the [security policy](../SECURITY.md) for security issues.
