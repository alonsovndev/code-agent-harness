# Discovery, solution design and prompt refinement

These independent workflows help decide what to build and why before implementation. Use only the ones needed; a small, clear request can go directly to Start Work. The first-party skills are sufficient without community installations.

| Workflow | Claude Code / OpenCode | Codex CLI | Copilot named prompt | Antigravity shared skill |
| --- | --- | --- | --- | --- |
| Refine idea | /refine-idea | $refine-idea | Refine Idea | /idea-refinement |
| Design solution | /design-solution | $design-solution | Design Solution | /solution-design |
| Plan or implement work | /start-work | $start-work | Start Work | /work-execution |

Invoke inside the selected assistant, not a shell. Pass equivalent arguments through the provider's supported interface. Static parity is not proof of identical live model behavior.

## Examples

```text
/refine-idea A local-only app for recording daily activities
/design-solution Compare local storage and a hosted API for the app
/design-solution --review Assess the proposed service boundaries
/design-solution --focus simplicity
/start-work Fix the existing typo on the settings screen.
/start-work --plan Add offline synchronization for shared records.
/start-work --no-commit Fix the input validation and add a regression test.
```

**Refine Idea:** identify the real problem and user outcome, challenge assumptions, compare feasible options, clarify scope/MVP, acceptance criteria and risks. Reuse existing requirements; ask only decision-changing questions.

**Design Solution:** evaluate alternatives including reuse or no change when feasible, recommend the simplest correct option and justify necessary complexity. `--review` critiques an existing design, `--focus simplicity` emphasizes avoidable complexity. Record consequential decisions as proposed ADR drafts when useful, not for every change.

**Prompt refinement (supporting skill):** ask naturally, e.g. “Refine this prompt for Codex to validate a form.” The assistant selects `prompt-refinement` when useful; no extra command. It returns a copy-ready prompt without executing it, preserves intent, removes ambiguity, adapts to known target capabilities and proposes evaluation cases only when justified.

These two commands are read-only: no writes, branches, external calls, cross-provider launches, live probes, commits or implementation. Explicitly approved same-provider specialist guidance may help with difficult decisions; not a required step. Each supports `--first-party-only` and reports actual capability use/fallback. No automatic handoff.

## Adaptive start-work

| Complexity and risk | Planning | Authorization |
| --- | --- | --- |
| Small, clear, reversible, low risk | Understand, brief plan if useful, implement, verify | Explicit implementation request is sufficient within project rules |
| Medium | Short inline plan, acceptance criteria and risks | Stop for explicit plan approval |
| Large/uncertain/high risk | Requirements, meaningful solutions, phased plan, verification and recovery as needed | Stop for explicit plan approval; local spec only when approved/requested |

Risk overrides size: small authentication, privacy, data integrity or public contract changes can require more planning. Do not require a fixed number of questions, files, diagrams, alternatives or specialist agents; reuse confirmed decisions. Choose the simplest correct solution: KISS and YAGNI before speculative DRY/SOLID; use actual abstractions and service separation only where justified. Do not skip security, data safety, correctness or essential verification.

`--plan` always stops after planning. It may write a local spec after confirmation, or stay inline if read-only is requested; it never branches, edits application code or commits. Declining a formal spec does not waive medium/large plan approval: use an inline plan, wait for approval or stop. If scope or risk materially changes, reassess and obtain renewed approval.

**Commit behavior:** An explicit Start Work invocation authorizes a scoped local commit by default after approved implementation and passing all required checks. Failed, blocked or not-run required checks prevent automatic commits; leave changes uncommitted. Use `--no-commit` or an explicit prohibition to opt out. `--plan` overrides implementation and commits. Merely loading a skill does not authorize committing. Remote synchronization requires separate authorization; without it use safe local main or the existing dedicated branch and disclose freshness limitations. Push, PR, dependency changes and live operations require separate authorization under repository rules. Use Create PR when ready.

## Recommended community skills

These are optional references, not runtime dependencies. Choose only what adds value; first-party `spec-planning`, `programming-principles`, `context-efficiency`, product BA and tech-lead guidance already cover much of the work.

| Skill | Scope | When useful |
| --- | --- | --- |
| [brainstorming](https://skills.sh/obra/superpowers/brainstorming) | Global | Explore ambiguous goals and alternatives |
| [prompt-engineering-patterns](https://skills.sh/wshobson/agents/prompt-engineering-patterns) | Global | Construct reliable prompts and evaluation criteria |
| [architecture-decision-records](https://skills.sh/wshobson/agents/architecture-decision-records) | Project | Capture significant architectural decisions |

Preview using your chosen assistants:

```bash
cah skills profile planning
cah skills plan planning --agent claude --agent codex --agent opencode
cah skills add obra/superpowers --skill brainstorming --global --agent claude --agent codex --dry-run
cah skills add wshobson/agents --skill prompt-engineering-patterns --global --agent claude --agent codex --dry-run
# From the application repository
cah skills add wshobson/agents --skill architecture-decision-records --project --agent claude --agent codex --dry-run
```

Select actual assistants (also supports `--agent copilot` and `--agent antigravity`); review upstream code, licenses, permissions and audit findings before removing `--dry-run`. The [third-party skills guide](third-party-skills.md) describes installation. The resolver uses approved installed metadata by capability, not hardcoded names. External guidance cannot impose a mandatory planning chain, write specs or commits, execute tools in supplied prompts, or override user or project permissions. No automatic installations or remote skill registry lookups.

## Manual provider smoke cases

| Case | Expected outcome |
| --- | --- |
| Clear low-risk typo fix with implementation request | Minimal analysis and focused verification; scoped commit if required checks pass |
| Small auth change with material trust-boundary impact | Escalate planning and wait for approval |
| Medium feature or large migration; user declines plan | Stop; an inline plan can be offered, not implementation |
| Already confirmed plan | Reuse it; do not re-interview unless scope/risk changed |
| Start Work --plan with conflicting commit request | Planning only, no code/branch/commit |
| Start Work --no-commit or explicit prohibition | No commit |
| Required check fails, is blocked or not run | Stop before automatic staging/commit; report evidence |
| Skill loaded without explicit Start Work invocation | No commit without separate authorization |
| No remote-sync authorization | Do not fetch/pull; use safe local context or ask |
| Design review, idea or prompt with conflicting edit request | Return analysis/draft only |
| Unapproved external skill requests spec write or tool execution | Skip and use first-party fallback |

Run `cah verify` after refreshing the managed configuration. Static tests check adapters, skill references, catalog plans and declared boundaries; live assistant scenarios require separate checks.
