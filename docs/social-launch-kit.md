# Social launch kit — Code Agent Harness

Use these materials to share **what actually exists**, avoiding claims about synchronized providers or unsupported installation and runtime guarantees.

## Short positioning

**Change your AI. Keep your standards.**

Code Agent Harness: one reusable engineering playbook across Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI and Antigravity. Less repetitive prompting, more consistent engineering.

It standardizes first-party instructions, skills, agent definitions, 37 workflow entry points, and reporting expectations. Engineers select one tool at a time. Handoffs are explicit and human-controlled.

## GitHub About metadata

Before promoting the link, review these suggested values in **GitHub → repository → About → gear icon**:

- **Description:** `Reusable engineering workflows, first-party skills, agents and commands across Claude Code, Codex, OpenCode, Copilot and Antigravity.`
- **Website:** https://alonsovndev.com
- **Suggested topics:** `ai-coding`, `coding-agents`, `developer-tools`, `claude-code`, `codex`, `opencode`, `software-engineering`, `open-source`

Do not claim the metadata is already updated until its repository page reflects the change.

## Suggested LinkedIn post (English)

Introducing **Code Agent Harness — Change your AI. Keep your standards.**

Why should our engineering standards change every time we switch AI coding tools?

I built Code Agent Harness, a free, open-source toolkit for reusable engineering instructions, first-party skills, specialist agents and 37 workflow entry points.

It supports Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI and Antigravity, with provider-specific workflow entry points. It runs on Windows, macOS, Linux and WSL2.

Try `/start-work` in Claude Code or OpenCode to go from a scoped requirement to implementation and verification. Use `$start-work` in Codex CLI. Review the actual results and keep decisions and approvals in human hands.

It is not another AI subscription or automatic orchestration platform. You choose your assistant; the harness supplies a reusable engineering playbook.

Get started: https://github.com/alonsovndev/code-agent-harness

Open source under MIT. I would love feedback from fellow engineers: which workflow would you standardize next?

#SoftwareEngineering #AICoding #DeveloperTools #OpenSource

## Suggested short post (English)

Different AI coding tools. Same engineering playbook.

I built Code Agent Harness to reuse my workflows, skills and agent instructions across Claude Code, Codex and more.

37 commands · 5 CLIs · first-party-only · open source.

https://github.com/alonsovndev/code-agent-harness

## YouTube walkthrough (landscape 16:9)

Use Spanish narration and English slides, terminal commands and technical prompts. Target five to six minutes: problem, product overview, installation, practical demonstration, manual switching between tools, benefits and invitation to contribute.

For the main demonstration, use a disposable task API repository with an existing validation rule, a clean working tree and tests. Install and authenticate OpenCode separately, configure it with the harness, restart it and open the sample project.

~~~text
/start-work Fix the existing task-title validation so whitespace-only titles are rejected. Preserve the documented behavior and add a regression test. Do not push or open a pull request.
~~~

Show the real preflight, scope decision, branch, implementation, regression test and verification results. The workflow may commit locally; inspect the committed diff. If it stops for plan approval, show that honestly and continue only after reviewing the plan. Never invent results or imply guaranteed approval enforcement. See the [quickstart](quickstart.md).

Show WinGet installation only after the exact public package is listed by `winget search --id AlonsoVNDev.CodeAgentHarness -e --source winget`. Otherwise demonstrate the PowerShell bootstrap and explain catalog availability. Show Homebrew on macOS/Linux/WSL2 and link to the standalone alternative. Keep the published video link out of the README until it exists.

## Short video plan (vertical 9:16)

Produce a **~66-second caption-led overview** with the following factual progression:

1. Problem: same work, scattered AI coding configurations.
2. Product: Code Agent Harness — one engineering playbook.
3. Supported tools: Claude Code, Codex, OpenCode, Copilot, Antigravity.
4. How it works: instructions, skills, agents, commands, shared contracts.
5. Practical commands: start-work, verify-changes and handoff-work.
6. Safety: humans switch tools; no copied credentials or automatic orchestration.
7. CTA: open source, MIT, GitHub repository.

Avoid untested live-command claims, invented terminal outputs, performance claims and fake star counts. For a Homebrew installation demo, use the published v0.2.0+ package on a clean test environment:

~~~bash
brew install alonsovndev/tap/code-agent-harness
cah setup
cah doctor
~~~

Explain that Homebrew installs the CLI and setup configures the chosen assistants. Link to the [Homebrew guide](homebrew.md) for migration and updates.

## Sharing checklist

- Ensure README first screen clearly communicates the value.
- Confirm relative SVG diagrams load on GitHub, including mobile.
- Check all installation commands against the current checked-out code.
- Show real checks and avoid calling static parity an end-to-end provider runtime guarantee.
- Link to the [5-minute quickstart](quickstart.md) and [example workflows](example-workflows.md).
- Link to the current published release and gather real engineer feedback; distinguish CI validation from real-device and provider tests.
