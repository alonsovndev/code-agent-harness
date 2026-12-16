---
description: "Reconstruct task progress from repository evidence without editing files."
name: "Resume Work"
argument-hint: "[optional ticket or task hint]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `session-continuity` skill and the shared evidence status rules.

## Intent
Continue an interrupted coding session without assuming previous chat memory.
## Steps
1. Read project rules (AGENTS.md, CLAUDE.md, README) and related specs when present.
2. Inspect `git status --short --branch`, `git branch --show-current`, `git log -5 --oneline`, staged/unstaged diff stats and relevant changed filenames. Do not open .env, credentials, secret values or unrelated private files.
3. Reconstruct confirmed objective from observed specs, tickets or diffs; label inferred goals and unknown acceptance criteria TBD.
4. Distinguish committed vs uncommitted work, pending tasks, observed tests and external blockers. Do not infer prior chats or CI passed.
5. Report one safe next action. Read-only: no checkout, reset, stash, commit, push, fetch, dependency installation, file edits or provider invocation.
## Required output
### Repository state
Repository, branch, commit, clean/dirty worktree, upstream if observed.
### Progress
Objective (confirmed vs inferred), completed, remaining, changed paths.
### Verification
Checks and PASS/FAIL/BLOCKED/SKIPPED/NOT RUN evidence or reason.
### Risks and blockers
TBD assumptions and approval needed.
### Next action
One specific safe continuation step.

Arguments: $ARGUMENTS
