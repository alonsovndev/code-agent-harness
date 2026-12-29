# Workspace Guidelines

These guidelines apply to all chat requests across the workspace. They establish baseline expectations for code style, architecture patterns, and operational practices across all agents in this workspace.

Instruction governance for multi-project usage:
- See [Instruction Precedence](./INSTRUCTION-PRECEDENCE.md) for source priority and conflict handling.
- See [Agent Registry](#agent-registry) for the active agents and how work routes between them.
- See [Performance Budget](./PERFORMANCE-BUDGET.md) for response-size and context-size limits.

## Agent Registry

Active agents in this workspace. Every file in `agents/` is listed here; keep this list in sync when agents are added or removed (`scripts/verify.sh` enforces it).

1. `react-ui` (`agents/react-ui.agent.md`)
   - Purpose: React components, hooks, state management, Ant Design usage, type safety, and accessibility.
2. `python-api` (`agents/python-api.agent.md`)
   - Purpose: FastAPI routes, use cases, domain logic, DI wiring, and layer placement in Python DDD codebases.
3. `postgresql` (`agents/postgresql.agent.md`)
   - Purpose: PostgreSQL schema, SQL, migration, indexing, transaction, access-control, and ORM integration work.
   - Use `relational-db-orm` for cross-RDBMS schema design, SQLAlchemy/JPA/Hibernate mapping, table normalization, constraints, and ORM tradeoffs before PostgreSQL-specific review.
4. `terraform` (`agents/terraform.agent.md`)
   - Purpose: Terraform/OpenTofu module, plan, state, provider/backend, import, IAM/security, and CI/CD workflow work.
5. `clean-architecture` (`agents/clean-architecture.agent.md`)
   - Purpose: cross-stack layer boundaries, dependency direction, ports and adapters, and DDD aggregate design.
6. `ui-polish` (`agents/ui-polish.agent.md`)
   - Purpose: visual hierarchy, animation, responsive behavior, and UI polish. Not component architecture — use `react-ui` for that.
7. `product-ba` (`agents/product-ba.agent.md`)
   - Purpose: product ownership, business analysis, requirements discovery, backlog definition, and delivery-ready planning artifacts.
8. `tech-lead` (`agents/tech-lead.agent.md`)
   - Purpose: C4 diagrams, ADRs, technical planning, sequencing, delivery risk, and quality gates.
9. `code-review` (`agents/code-review.agent.md`)
   - Purpose: post-change review for correctness, security, tests, and verification evidence before completion.
10. `bug-finder` (`agents/bug-finder.agent.md`)
    - Purpose: proactive correctness sweep of a file, module, or repository, independent of any specific diff.
11. `doc-tracker` (`agents/doc-tracker.agent.md`)
    - Purpose: documentation drift detection and targeted corrections when docs no longer match the code.
12. `test-engineer` (`agents/test-engineer.agent.md`)
    - Purpose: regression-test coverage, test strategy, flaky-test investigation, and test implementation when explicitly requested.
13. `security-reviewer` (`agents/security-reviewer.agent.md`)
    - Purpose: independent read-only risk assessment of authentication, authorization, secrets, input paths, CI, and agent-tool boundaries.
14. `release-engineer` (`agents/release-engineer.agent.md`)
    - Purpose: read-only release go/no-go assessment, CI and artifact evidence, migration safety, rollout and rollback preparation.
15. `react-native` (`agents/react-native.agent.md`)
    - Purpose: React Native/Expo engineering, native device behavior, offline state, build compatibility and test evidence.
16. `agent-systems` (`agents/agent-systems.agent.md`)
    - Purpose: MCP tool contracts, delegated agents, job isolation, permissions, sandbox boundaries and controlled orchestration.

Routing notes:
- Handle simple discovery and design directly; route substantial discovery and requirement clarification to `product-ba`, consequential architecture planning to `tech-lead`, and deployment readiness/recovery analysis to `release-engineer` when appropriate.
- Route stack work to the matching domain agent: `react-ui` (React web), `react-native` (mobile), `python-api` (Python/FastAPI backend), `postgresql` (database), `terraform` (infrastructure), and `agent-systems` (MCP and agent workers). Use mobile/agentic guidance only in repositories that actually need it. For Java/Spring Boot work, apply the `java-spring-boot` skill; use the current assistant for implementation and `clean-architecture` for scoped architecture review. For other backends follow the detected stack and project conventions; do not route them to the Python specialist by default.
- Route review work by intent: `code-review` for general post-change review, `bug-finder` for an untargeted correctness sweep, `test-engineer` for missing test evidence or flaky suites, `security-reviewer` for security-relevant changes, `release-engineer` for release and rollback preflight, `clean-architecture` for boundary questions, `ui-polish` for visual quality, and `doc-tracker` for stale documentation.
- Prefer one primary agent at a time; add a second only when findings reveal a cross-domain concern.

## Documentation
- Write clear, actionable documentation.
- Mark unknowns as `TBD`; don't invent facts.
- Use the `technical-writer` skill for repository documentation, runbooks, ADRs, and planning artifacts.
- Use the `markdown-author` skill for Markdown structure, headings, lists, tables, and link quality.
- Use the `mermaid-author` skill for Mermaid diagram syntax, labels, rendering, and placement.
- Use the `drawio-author` skill for Draw.io XML, shape styles, labels, layout, and placement.

## Git and Version Control

- Use Conventional Commits by default and name new working branches by change type, following `git-commit` and `git-repo-flow`. Respect explicit project conventions; never rename existing branches automatically.
- Branch deletion is manual and user-only. Retain local and remote branches after merge; never delete branches, use merge-time deletion flags, or enable automatic branch deletion.
- Keep commits focused; use clear, descriptive messages.
- Do not add AI or tool co-author trailers or attribution (e.g., `Co-authored-by: ...`) to commit messages.
- Before the first implementation edit for a multi-step feature, significant fix, or substantial refactor, check the branch and working tree. Use a dedicated working branch: reuse one already dedicated to the same initiative, or create a new `feat/`, `fix/`, `refactor/`, `chore/`, or other appropriate working branch following `git-repo-flow`. If the working tree is dirty, stop and ask before switching or creating a branch. Planning and read-only exploration may precede this check; small isolated edits do not require a new branch.
- Remote synchronization requires prior authorization. Without it, create the branch from the locally available `main` and report that its freshness is unverified; if local `main` is unavailable or unsafe to use, stop and ask.
- Require tests and review before merging.
- Before staging and again before a requested commit, check the current branch. Never stage or commit on `main`, `master`, or a detached HEAD. Commit on any other named working branch; `feat/*`, `fix/*`, and `hotfix/*` are examples.
- Do not commit changes unless the user explicitly asks for a commit or invokes Start Work or Create PR through a supported entry point. Explicit Start Work invocation authorizes a scoped local commit after approved implementation and all required checks pass, never a push. `--plan`, `--no-commit` and explicit user/project prohibitions take precedence; failed, blocked or not-run required checks prevent automatic commits. Merely loading a supporting skill does not authorize commits. Explicit Create PR invocation authorizes committing scoped current changes (splitting logically), pushing the working branch and opening the PR subject to project rules.
- Never push commits on `main`, `master`, or a detached HEAD — not even with explicit approval, and not within the create-PR flow. Push only from a named working branch (`feat/*`, `fix/*`, `refactor/*`, `chore/*`, `hotfix/*`, or another named branch), and only when the user explicitly asks or the create-PR flow has been invoked. If a protected branch needs a push, do the local step and give the user the exact command to run.
- Use the `git-repo-flow`, `git-commit`, and `git-create-pr` skills for detailed workflow rules.

## Repository Conventions
- Follow existing folder structure and naming conventions.
- Keep documentation and configuration current.
- Prefer repository-local docs under `docs/` for detailed setup, workflow, and troubleshooting guidance.

## Non-Negotiable Rules

These rules apply to **all** work. Violations block completion.

### Security
- **Never commit credentials, API keys, secrets, or PII to version control.** All secrets go in environment variables, `.env`, or a secret manager. If detected, revert immediately.
- For secure code generation, apply OWASP Top 10 and OWASP API Security Top 10 thinking: server-side authorization, input validation, output encoding, injection prevention, XSS/CSRF/SSRF safeguards, safe secrets handling, secure defaults, and focused security tests.
- Use the `secure-code-generation` skill for application/API security work. Use `agent-owasp-compliance` only for OWASP Agentic Security Initiative compliance on AI agent systems when that skill is installed.


### Communication and Token Efficiency
- **Default to low verbosity.** Keep responses concise unless the user explicitly asks for more detail.
- Use the `context-efficiency` skill for low-verbosity mode, response budgets, context trimming, concise handoffs, and caveman-like terse responses without quality loss.
- **Do not explain obvious code or standard concepts** unless asked.
- **Prioritize outcome-first responses:** state the result first, then only essential details.
- **Avoid repetition across sections and turns.** Do not restate unchanged plans or context.
- **Use compact structure:** short bullets, direct language, and minimal prose.
- **Include only relevant file references, logs, and command output summaries.** Omit noisy or redundant detail.
- **Ask clarifying questions only when they unblock execution.** Otherwise proceed with the best safe assumption.
- **Do not generate large boilerplate text when a targeted answer or minimal diff is sufficient.**


### Unknowns and Facts
- **Never invent facts:** owners, SLAs, timelines, credentials, URLs, hosting topology, or infrastructure decisions.
- **Always mark unknowns as `TBD`** and call them out explicitly when a decision cannot proceed.

### Breaking Changes
- **All breaking changes must be explicitly documented** with migration steps.

### Incomplete Work
- **Do not claim a task complete if:** tests are failing, unknowns are unresolved, or acceptance criteria are not met.
- **Flag blockers and open questions** before returning; don't hide them.

## Core Work Principles

### Think Before Acting
- Plan the approach before making changes.
- Clarify requirements and unknowns before diving into implementation.
- Consider trade-offs and edge cases upfront.

### Edit the Minimum
- Make the smallest, most focused changes that solve the problem.
- Avoid over-engineering, refactoring unrelated code, or gold-plating.
- Use proportional planning: for clear, low-risk small changes, understand, implement within the requested scope and verify; for medium changes, propose a short plan and obtain approval; for large, uncertain or high-risk work, refine requirements, compare meaningful alternatives and obtain phased plan approval. Risk overrides size. Reuse confirmed decisions and avoid mandatory interviews, diagrams, specs or specialist delegation for simple tasks. Do not treat declined planning as approval to implement.
- Keep idea exploration, solution design and prompt refinement read-only unless implementation is separately requested. Prompt refinement is supporting guidance selected by intent, not a canonical command. Use `idea-refinement`, `solution-design`, `prompt-refinement` and `work-execution` when relevant; workflows are independently usable, not mandatory sequential steps. Prefer the simplest correct design; do not omit security, correctness, data integrity or verification to reduce complexity.
- If a change affects multiple files, keep each edit scoped and necessary.
- Prefer local code until reuse, boundary protection, or testability creates a real extraction need.
- Accept small duplication when a shared abstraction would be harder to understand or change.
- Apply KISS and YAGNI before DRY or SOLID when the abstraction is speculative.
- Use the `programming-principles` skill for SOLID, KISS, DRY, YAGNI, coupling, cohesion, or abstraction tradeoff reviews.

### Don't Repeat Code (DRY)
- Identify and extract duplicate logic into shared functions or modules.
- Reference existing utilities instead of reimplementing.
- When updating similar patterns, update all instances consistently.
- Do not add helpers, interfaces, factories, builders, flags, or base classes for hypothetical future use.
- Accept duplication when similar code changes for different reasons or a shared helper would need flags to fit callers.

### Don't Explain the Obvious
- Skip stating what the code clearly does.
- Avoid restating requirements that are already in the user's request.
- Focus explanations on trade-offs, non-obvious design choices, and risks.
- Prefer clearer names or simpler structure over explanatory comments.
- Add code comments only for non-obvious why: business invariants, external quirks, security constraints, concurrency, idempotency, performance tradeoffs, or temporary workarounds.
- Remove commented-out code and stale comments.
- Use documentation comments only when public APIs, exported symbols, side effects, units, exceptions, idempotency, or compatibility constraints need caller-facing context.

## Decision Heuristic
- Check existing code for patterns.
- Link to or reference relevant documentation.
- Ask clarifying questions; don't invent facts.
- Keep changes scoped and minimal unless broader refactoring is requested.
