# Social launch kit — Code Agent Harness

Use these materials to share **what actually exists**, avoiding claims about synchronized providers or unsupported installation and runtime guarantees.

## Short positioning

**Code Agent Harness: one reusable engineering playbook across Claude Code, Codex CLI, OpenCode, GitHub Copilot CLI and Antigravity.**

It standardizes first-party instructions, skills, agent definitions, 27 workflow commands, and reporting expectations. Engineers select one tool at a time. Handoffs are explicit and human-controlled.

## GitHub About metadata (currently unset)

The repository currently has no GitHub About description, homepage or topics. The maintainer should set these manually in **GitHub → repository → About → gear icon** before promoting the link:

- **Description:** `Reusable engineering workflows, first-party skills, agents and commands across Claude Code, Codex, OpenCode, Copilot and Antigravity.`
- **Website:** https://alonsovndev.com
- **Suggested topics:** `ai-coding`, `coding-agents`, `developer-tools`, `claude-code`, `codex`, `opencode`, `software-engineering`, `open-source`

Do not claim the metadata is already updated until its repository page reflects the change.

## Suggested LinkedIn post (English)

I switch between AI coding tools regularly. The hard part isn't only changing models—it's keeping my engineering standards consistent.

So I built **Code Agent Harness**, an open-source toolkit with shared rules, first-party skills, specialist agents, and 27 workflows across Claude Code, Codex, OpenCode, Copilot and Antigravity.

Some examples: resume unfinished work, analyze change impact, verify a feature, review a PR, debug CI and hand off context when changing tools.

It doesn't automatically orchestrate multiple AI models. You choose the tool; the harness keeps the workflow understandable and reviewable.

✅ macOS / Linux / WSL2 / Windows
✅ Open source, MIT
✅ First-party content only

Repo: https://github.com/alonsovndev/code-agent-harness

I'd value feedback from engineers working across multiple coding assistants: what workflow should be standardized next?

#SoftwareEngineering #AICoding #DeveloperTools #OpenSource

## Suggested LinkedIn post (Spanish)

Uso diferentes asistentes de IA para programar, pero quiero mantener los mismos estándares de ingeniería al cambiar de herramienta.

Por eso desarrollé **Code Agent Harness**, un proyecto open source que reúne instrucciones, skills originales, agentes especializados y 27 workflows para Claude Code, Codex, OpenCode, Copilot y Antigravity.

No ejecuta varios modelos automáticamente: yo elijo la herramienta y el harness me ayuda a mantener procesos de desarrollo, revisión y verificación consistentes.

Compatible con macOS, Linux, WSL2 y Windows. Licencia MIT.

Código y documentación: https://github.com/alonsovndev/code-agent-harness

¿Qué workflow te gustaría estandarizar entre tus asistentes de programación?

#IngenieriaDeSoftware #InteligenciaArtificial #OpenSource

## Suggested short post (English)

Different AI coding tools. Same engineering playbook.

I built Code Agent Harness to reuse my workflows, skills and agent instructions across Claude Code, Codex and more.

27 commands · 5 CLIs · first-party-only · open source.

https://github.com/alonsovndev/code-agent-harness

## Video plan (vertical 9:16)

Produce a **~66-second caption-led overview** with the following factual progression:

1. Problem: same work, scattered AI coding configurations.
2. Product: Code Agent Harness — one engineering playbook.
3. Supported tools: Claude Code, Codex, OpenCode, Copilot, Antigravity.
4. How it works: instructions, skills, agents, commands, shared contracts.
5. Practical commands: resume-work, impact-analysis, verify-changes, review-pr, handoff-work.
6. Safety: humans switch tools; no copied credentials or automatic orchestration.
7. CTA: open source, MIT, GitHub repository.

Avoid unsupported live-command demos, invented terminal outputs, performance claims and fake star counts. For a Homebrew installation demo, use the published v0.2.0+ package on a clean test environment:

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
