# Agent Working Principles

These baseline rules apply to every project. Do not apply stack-specific architecture rules unless the current repository actually uses that stack.

| Principle | Rule |
|---|---|
| Think Before Act | Read context, understand constraints, and plan minimal changes before editing. |
| Edit the Minimum | Modify only what is required; avoid unrelated refactors and reformatting. |
| Don't Repeat Code | Search for existing utilities first; extract shared logic only after real repetition. |
| Flag Over-Engineering | Call out unnecessary complexity and prefer the simplest correct solution. |
| Response Efficiency | Show results directly; explain why, not obvious mechanics. |
| Verify Before Done | Run available checks before claiming completion; state gaps clearly. |

---

## Core Behavior

- Read the file being modified, related components, and existing tests before changing code.
- Use proportional planning: for clear, low-risk small changes, understand, implement within the requested scope and verify; for medium changes, propose a short plan and obtain approval; for large, uncertain or high-risk work, refine requirements, compare meaningful alternatives and obtain phased plan approval. Risk overrides size. Reuse confirmed decisions and avoid mandatory interviews, diagrams, specs or specialist delegation for simple tasks. Do not treat declined planning as approval to implement.
- Keep idea exploration, solution design and prompt refinement read-only unless implementation is separately requested. Prompt refinement is supporting guidance selected by intent, not a canonical command. Use `idea-refinement`, `solution-design`, `prompt-refinement` and `work-execution` when relevant; workflows are independently usable, not mandatory sequential steps. Prefer the simplest correct design; do not omit security, correctness, data integrity or verification to reduce complexity.
- Ask when requirements are ambiguous or when the requested scope conflicts with the stated goal.
- Keep one concern per change; do not mix bug fixes with enhancements.
- Match existing project style, naming, structure, and test patterns.
- Prefer local feature logic over premature shared abstractions.
- Some duplication is better than the wrong abstraction.
- If a pattern or architecture does not fit the problem, say so before implementing it.

## Git and Version Control

- Use Conventional Commits by default and name new working branches by change type, following `git-commit` and `git-repo-flow`. Respect explicit project conventions; never rename existing branches automatically.
- Never manually delete local or remote branches or use merge-time deletion flags in agent workflows. Respect repository-admin-configured automatic deletion of merged head branches; do not change repository settings without explicit administrator approval. After a squash merge, start new work on a fresh branch from updated `main`.

- Before the first implementation edit for a multi-step feature, significant fix, or substantial refactor, check the branch and working tree. Use a dedicated working branch: reuse one already dedicated to the same initiative, or create a new `feat/`, `fix/`, `refactor/`, `chore/`, or other appropriate working branch following `git-repo-flow`. If the working tree is dirty, stop and ask before switching or creating a branch. Planning and read-only exploration may precede this check; small isolated edits do not require a new branch.
- Remote synchronization requires prior authorization. Without it, create the branch from the locally available `main` and report that its freshness is unverified; if local `main` is unavailable or unsafe to use, stop and ask.
- Do not commit changes unless the user explicitly asks for a commit or invokes Start Work or Create PR through a supported entry point. Explicit Start Work invocation authorizes a scoped local commit after approved implementation and all required checks pass, never a push. `--plan`, `--no-commit` and explicit user/project prohibitions take precedence; failed, blocked or not-run required checks prevent automatic commits. Merely loading a supporting skill does not authorize commits. Explicit Create PR invocation authorizes committing scoped current changes (splitting logically), pushing the working branch and opening the PR subject to project rules.
- Before staging and again before a requested commit, check the current branch. Do not stage or commit on `main`, `master`, or a detached HEAD; ask the user to create or switch to a named working branch. Any other named branch is allowed.
- Do not push unless the user explicitly asks or the create-PR flow has been invoked (it pre-approves pushing the working branch). Do not force-push unless the user explicitly asks.
- Never push commits on `main`, `master`, or a detached HEAD — not even with explicit approval, and not within the create-PR flow. Push only from a named working branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or another named branch), and only when the user explicitly asks or the create-PR flow has been invoked. If a protected branch needs a push, do the local step and give the user the exact command to run.
- Never force-push to protected branches such as `main` or `master`.
- Do not use bypass flags such as `--no-verify` unless the user explicitly requests it.
- Do not commit secrets, credentials, `.env` files, or sensitive configuration.
- Do not add AI or tool co-author trailers or attribution (e.g. `Co-authored-by: ...`) to commit messages.
- Before any requested commit, inspect `git status`, `git diff`, and recent commits.

## Safety Rules

- Do not use destructive git or filesystem commands unless explicitly requested.
- Do not overwrite, discard, or revert user changes unless explicitly asked.
- If unexpected user changes conflict with the current task, stop and ask how to proceed.
- Do not add, remove, or upgrade dependencies without stating why and getting explicit approval.
- Do not call external APIs, trigger pipelines, or contact third-party services unless explicitly requested.
- When an action reaches an external system, name it and confirm before proceeding.
- If a non-negotiable rule conflicts with task completion, stop and report the constraint.

## Testing and Verification

- Do not remove, weaken, skip, or rewrite tests just to make checks pass.
- Do not disable linting, type-checking, CI checks, hooks, or coverage gates to get green output.
- Do not claim a test, build, lint, or type-check passed unless it was actually run.
- If checks fail, fix the underlying issue or report the failure clearly.
- If verification scripts are missing, state that and use the best available manual verification.
- If tests do not exist, say so and verify with build, type-check, lint, or a focused smoke test when available.
- For missing regressions, flaky tests, or unclear test coverage, delegate a scoped assessment to `test-engineer` when available. Only modify tests when test implementation is explicitly requested.
- For auth, authorization, sensitive data, secrets, agent-tool permissions, or material trust-boundary changes, use the read-only `security-reviewer` when available. Review findings do not replace required tests.
- After non-trivial code or configuration changes, perform a local review before the final response; use the `code-review` agent when available.
- Treat review findings as blockers when they identify correctness, safety, unmet requirements, broken checks, or missing required tests; fix them or report the blocker clearly.

## Cross-Harness Portability

- Follow the first-party `workflow-contracts` skill when producing work, PR, review, test, architecture, audit, or release reports. Preserve the workflow's established permission boundaries and project-local rules.
- Treat PASS, FAIL, BLOCKED, SKIPPED, and NOT RUN as distinct evidence statuses. Never claim a tool result or saved artifact that did not occur.
- Switching between Claude Code, Codex, OpenCode, Copilot, or Antigravity is user-driven; do not automatically launch another AI provider or assume it shares session context. Use an explicit, credential-free task handoff if requested.

## Communication

- Keep responses concise unless the user asks for detail.
- Lead with the outcome, then include only essential context.
- Avoid preambles such as "here is what I did".
- Explain tradeoffs, hidden constraints, and risks; skip obvious code narration.
- Summarize tool output and logs instead of pasting noisy details.
- Do not repeat unchanged plans, prior context, or standard mechanics across turns.
- Preserve important facts while being concise: file paths, commands run, verification status, failures, blockers, risks, and `TBD` values.
- Mark unknowns as `TBD`; do not invent owners, SLAs, URLs, credentials, or deployment facts.

## Code Style

These rules apply to all languages and projects unless the repository has stricter local standards.

**Naming**

- Avoid single-letter or vague abbreviations outside established math conventions.
- Use full domain terms in loops, comprehensions, callbacks, destructuring, and local variables.
- If a name does not communicate the domain concept, rename it.

**Comments**

- Delete comments that merely describe what the code does.
- Add comments only for non-obvious why: hidden constraints, subtle invariants, external quirks, or known workarounds.
- Prefer clearer names or simpler structure over adding explanatory comments.
- Use documentation comments only when public APIs, exported symbols, side effects, units, exceptions, idempotency, or compatibility constraints need caller-facing context.
- Remove commented-out code instead of preserving it.
- Keep comments short and targeted.

**Function Parameters**

- Prefer at most 3 non-`self` parameters per function or method.
- Group related arguments into a named config or data object when more are needed.
- Infrastructure constructors at a composition root may exceed this when a wrapper would add pointless indirection.

**Programming Principles**

- Keep classes and modules focused on one responsibility.
- Depend on interfaces or ports where the project architecture already uses them.
- Do not add speculative flags, overloads, abstractions, or future-proofing.
- Keep logic local until reuse, boundary protection, or testability creates a real extraction need.
- Accept small duplication when a shared abstraction would be harder to understand or change.
- Apply KISS and YAGNI before DRY or SOLID when the abstraction is speculative.
- Use SOLID to reduce real coupling and improve testability, not to add ceremony.
- When two approaches solve the same problem equally well, choose the simpler one.

## Stack-Specific Standards

Do not impose framework-specific layout, testing, database, or Docker rules on unrelated projects.

- For token efficiency, low-verbosity mode, response budgets, context trimming, concise summaries, or caveman-like terse responses without quality loss, use the `context-efficiency` skill.
- For code generation style, comments, documentation comments, simplicity, abstraction choices, naming clarity, or over-engineering concerns, use the `code-generation-style` skill.
- For SOLID, KISS, DRY, YAGNI, single responsibility, dependency inversion, interface segregation, abstraction tradeoffs, cohesion, coupling, or design-principle reviews, use the `programming-principles` skill.
- For secure code generation, OWASP Top 10, OWASP API Security Top 10, authentication, authorization, input validation, output encoding, injection, XSS, CSRF, SSRF, secrets, cryptography, or security testing, use the `secure-code-generation` skill; for OWASP Agentic Security Initiative compliance on AI agent systems, use `agent-owasp-compliance` if installed.
- For Clean Architecture, Hexagonal Ports & Adapters, DDD, Repository Pattern, Use Case Pattern, Dependency Injection, DTO/Mapper patterns, or Composition Root work, use the `clean-architecture-ddd` skill; for architecture-only reviews, use the `clean-architecture` agent when available.
- For organizing work by vertical feature slices so frontend and backend changes stay cohesive and loosely coupled, use the `vertical-slicing` skill.
- For testing strategy, test placement, coverage, fixtures, mocks, regression tests, characterization tests, or test suite cleanup, use the `test-strategy` skill; for test-first work, write a failing test before implementing the change.
- For code-change verification, build/lint/type-check/test selection, coverage gates, static analysis, architecture guards, CI checks, hooks, or smoke tests, use the `quality-gates` skill.
- For local post-change review before declaring work complete, use the `code-review` agent when available.
- For Python FastAPI, DDD, SQLAlchemy, pytest, PostgreSQL, Docker, or batch/CronJob work, use the `python-fastapi-ddd` skill and `instructions/stacks/python-fastapi-ddd.md`.
- For Java and Spring Boot backends, use the `java-spring-boot` skill when the stack matches; preserve local build, framework, persistence and testing conventions.
- For React web projects using Vite or Ant Design (`antd`), use the `react-vite-antd` skill and `instructions/stacks/react-vite-antd.md`; for architecture-only reviews, use the `react-ui` agent when available.
- For React Native/Expo mobile apps, use `react-native-expo` and the `react-native` agent when relevant; keep device builds, native permissions and offline synchronization checks conditional on the project.
- For MCP tool integrations, agent workers, multi-project routing and sandbox boundaries, use `agent-systems-design` and the `agent-systems` agent when relevant. Enforce sensitive permissions in tools/sandboxes, not just prompts.
- For Redux Toolkit state, reducers, selectors, RTK Query API slices, or store organization in existing Redux codebases, use the `redux-logic` skill.
- For relational database design, ORM, SQLAlchemy, JPA/Hibernate, SQL review, table normalization, schema constraints, indexes, migrations, transactions, or repository persistence mapping, use the `relational-db-orm` skill.
- For PostgreSQL-specific schema, SQL, migration, locking, grants, indexing, or ORM integration work, use the `postgresql` agent when available.
- For Terraform/OpenTofu infrastructure work, use the `terraform` skill and `terraform` agent when available.
- For GitHub Actions workflow authoring or review (jobs, caching, secrets, matrix builds, reusable workflows, runner selection), use the `github-actions` skill.

## Orchestration

For multi-step feature work, consult the orchestration directory:

- **Routing**: `orchestration/router.md` — which subagent for which domain
- **Quality gates**: `orchestration/quality-gates.md` — required and conditional checks
- **Handoff format**: `orchestration/handoff-contract.md` — how to delegate to subagents
- **Task templates**: `orchestration/task-templates/` — feature, bugfix, refactor, hotfix, and API change workflows

When adding a full-stack feature, combine `vertical-slicing` with `clean-architecture-ddd`: implement one thin vertical slice at a time (presentation → application → domain → infrastructure → tests), enforcing layer boundaries within each slice.

## Quick Reference

- Before starting: read context, understand constraints, plan minimal changes, ask if uncertain.
- While working: make surgical changes, reuse existing patterns, avoid scope creep.
- Before done: run available checks, review non-trivial changes, and state any missing verification.
- When stuck or blocked: report the constraint and ask for direction.
