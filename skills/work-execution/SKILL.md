---
name: work-execution
description: "Start implementation work from a scoped requirement or ticket with proportional planning and explicit permission boundaries. Backs start-work across providers."
argument-hint: "Task, ticket text or id; optional --plan or --no-commit"
user-invocable: true
---
# Start Work

Apply `workflow-contracts` **work-completion**, `git-repo-flow`, `programming-principles` and `context-efficiency`. This is the canonical start-work behavior, not a mandatory chain of planning commands. An explicit user invocation of Start Work (or the equivalent provider entry point) authorizes a scoped local commit after approved implementation and successful required checks, unless the user or project prohibits it. Merely loading this skill for guidance is not commit authorization.

## 1. Understand and choose proportional planning

Read project rules, working tree/branch, relevant code/tests, supplied requirements and existing plans. If arguments are empty, ask for the task. For an unreadable ticket, ask for its contents or obtain explicit authorization to read the external tracker; never guess. Reuse confirmed requirements and plans; ask only questions that affect scope, safety or acceptance.

Classify branch type following `git-repo-flow` and assess complexity, uncertainty, blast radius and reversibility:

| Level | Indicators | Workflow |
| --- | --- | --- |
| Small | Clear and local, low risk, reversible, existing pattern; no unresolved decision | Understand, state a brief plan if useful, implement and verify when implementation was requested. No mandatory spec, diagrams, specialist or extra plan approval. |
| Medium | Multiple related changes, modest uncertainty or consumer impact, meaningful regression risk | Short inline plan with scope, approach, acceptance checks and risks; stop for explicit plan approval. No required spec or ADR. |
| Large/high risk | Cross-repo/major architecture or public contract changes, migrations, material security/privacy or data integrity risk, irreversible operations, or substantial uncertainty | Refine requirements using `spec-planning` Step 1 and explore alternatives using `solution-design` when helpful; phased plan and explicit approval before implementation. Use `spec-planning` to save a local spec only when approved/requested. |

Risk overrides size; a one-line auth change may need planning. Do not slow down a clear low-risk change with unnecessary ceremony. If uncertainty increases or the approved scope materially changes, stop and reassess; require renewed approval for medium/large plans. Declining a formal file does not waive a plan approval: present a sufficiently detailed inline plan if desired, and stop until approved. Declining the plan or implementation means stop.

`--plan` is planning-only regardless of complexity or other options: use `spec-planning` after confirming the requirement to prepare the local spec. Use inline-only planning if the user requests read-only/no file writes. No branch, code edits, tests that modify the project, dependency changes, commit, push or external mutation; stop with the proposed plan, even if a commit is otherwise requested. A separate implementation request is needed. Never treat agreement to refine or design as implementation approval.

## 2. Implement only within authorization

- Check branch and working tree before edits. Never discard unrelated changes; stop and ask before changing branches with a dirty working tree. Use an existing dedicated working branch or create an appropriate named one for significant work; follow project rules. If a commit is expected, use a safe named working branch before implementation even for a small task. Small isolated changes with no commit may not require a new branch if project rules permit. Never commit on a protected branch or detached HEAD.
- Remote synchronization needs explicit authorization. Without it use safe local main (report freshness unverified) or the existing dedicated branch; if unavailable/unsafe stop and ask. With authorization refresh according to `git-repo-flow` without force or unsafe aliases. Do not automatically fetch/sync/pull or access external services.
- Implement the smallest approved scope using actual project patterns. No speculative abstraction or dependency. Use appropriate first-party skills; do not automatically invoke all specialists or the new discovery commands. Dependency changes, secret access, live systems and releases require separate authorization.
- Apply `test-strategy` and `quality-gates`; run appropriate authorized checks, address failures and review non-trivial changes. Preserve safety and verification gates even for small tasks. Report actual outcomes and limitations.

## 3. Commit and hand off

After an explicit Start Work invocation, commit the scoped implemented changes by default only after all required checks have passed and blockers are resolved. Wait for required plan approval before implementation; no plan-only commits. If any required gate fails, is blocked or remains not run, stop before staging/committing, report the result and leave the work uncommitted. A successful optional check cannot replace a required gate.

`--no-commit` or an explicit user/project prohibition overrides automatic commits, even if a commit is otherwise requested. `--plan` always overrides implementation and commit behavior. If this skill was merely loaded for guidance rather than invoked by the user, require explicit commit authorization. Do not stage or commit unrelated or pre-existing user changes. If the index contains unrelated staged changes, or the scoped diff cannot be isolated safely, stop and ask rather than altering the user's index. Inspect status, staged/unstaged diff and recent history; check branch again before staging and committing. Follow `git-commit`; no secrets, unrelated artifacts or AI attribution. Commit one or more logical changes as appropriate and reference the ticket id when known. Never push, create a PR, dispatch CI, merge or deploy automatically; offer the create-PR workflow when ready.

Use the shared work-completion report: state complexity and rationale briefly, outcome (proposed vs approved/implemented), scope/plan path if actually written, branch/status, verification and limitations, remaining risks and one safe next action. Report commits only if performed. Skip empty sections for simple work without losing essential evidence.
