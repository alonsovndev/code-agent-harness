# Switching AI coding tools with Code Agent Harness

The primary purpose of Code Agent Harness is **one configuration standard across separate coding assistants**, not cross-provider delegation or automatic model routing.

## What remains consistent

- Global engineering and Git/PR rules are supplied by the managed `AGENTS.md` (and Claude-compatible `CLAUDE.md`).
- Original first-party skills and domain agents use the same source tree, with platform-specific file formats.
- All canonical workflow names have Claude, OpenCode, Copilot and Codex equivalents. Antigravity exposes shared skills as slash commands, **not** the named command set.
- `workflow-contracts` defines shared evidence, safety, and output conventions. Provider behavior is not guaranteed to be identical; report unsupported operations as BLOCKED.

## Switching between installed tools

1. Work in the **same project checkout** and read the repo's own instructions; ensure an existing branch and working tree are safe. The harness does not transfer chat sessions or private model context.
2. Install or enable the target CLI independently. If Code Agent Harness is installed as a release, use:
   ```bash
   cah install --harness claude --harness codex
   cah verify --harness claude --harness codex
   ```
   With a development clone, use `./scripts/install.sh --harness claude --harness codex` and `./scripts/verify.sh --harness claude --harness codex` instead. Installation manages portable configuration; it does **not** install the vendor application or log in for you.
3. Start the target CLI in the same checkout, then invoke the equivalent workflow. Context for in-progress tasks must be transferred in an explicit handoff containing the objective, acceptance criteria, current branch, changed files, tests and next action. Never infer that the second assistant saw the first assistant's chat.
4. For uncommitted work, inspect `git status` and relevant diffs. Do **not** automatically reset, stash, branch or commit to force a clean state. Follow repo approval rules.
5. Continue with the new tool's workflow entry point. It must use the same `workflow-contracts` evidence and output expectations, but it may require additional tool-specific approvals.

## Entry point equivalents

| Goal | Claude Code | Codex CLI | OpenCode | Copilot CLI | Antigravity CLI |
|---|---|---|---|---|---|
| Plan/implement a task | `/start-work` | `$start-work` | `/start-work` | Start Work | `/spec-planning` + `/git-repo-flow` |
| Create a PR | `/create-pr` | `$create-pr` | `/create-pr` | Create PR | `/git-create-pr` |
| Release-readiness report | `/release-readiness` | `$release-readiness` | `/release-readiness` | Release Readiness | `/release-operations` |
| Architecture explanation | `/explain-architecture` | `$explain-architecture` | `/explain-architecture` | Explain Architecture | `/diagram-author` (related skill, not an identical command) |
| Repo audit | `/audit-repo` | `$audit-repo` | `/audit-repo` | Audit Repo | `/bug-finder` (partial equivalent; no full audit wrapper) |

For other commands, see [Harness Matrix](./harness-matrix.md). Antigravity limitations are intentional, not a claim of full command equivalence.

## Portable handoff template

Copy this between provider sessions or save it in an **appropriate project-local non-secret note**. Do not store credentials, model transcripts, or session tokens in Code Agent Harness.

```markdown
## Objective
- Requested behavior and acceptance criteria: ...

## Repository state
- Repo/path, branch, commit: ...
- Worktree: clean | modified (list relevant paths)
- Changes already implemented: ...
- Pending uncommitted changes: ...

## Verification
- Commands run and observed PASS/FAIL/BLOCKED/SKIPPED/NOT RUN: ...
- CI/PR links (only when actually created): ...

## Decisions and constraints
- Approved scope and decisions: ...
- Important security/dependency restrictions: ...

## Next action
- Exact next step and approval boundary: ...
```

## What does not switch automatically

- A provider's session history, authentication, token quotas, model choice, tool permission store, and proprietary extensions remain vendor-specific.
- This project does **not** invoke Claude from Codex, move chat histories, coordinate providers, or dynamically select models based on task complexity.
- Consistency is defined by **reviewable instruction/skill/command contracts plus static tests**, not by an assertion that different LLMs will produce identical answers.

Run `scripts/test-workflow-contracts.py` in a clone or `scripts/test-all.sh` to validate shared contracts. Review real representative outputs before treating an adapter as behaviorally equivalent.
