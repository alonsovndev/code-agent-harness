---
description: "Produce a safe self-contained Markdown handoff for a later session or another AI coding CLI."
name: "Handoff Work"
argument-hint: "[optional task hint or --write target-path]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `session-continuity` skill and the shared evidence status rules.

## Intent
Prepare an explicit human-copyable handoff to another coding CLI or future session; do not launch a second tool.
## Steps
1. Read `orchestration/handoff-contract.md` and the session-continuity skill; follow project rules.
2. Inspect current branch, `git status`, recent commits, relevant diffs, existing plans, tests and the user's stated acceptance criteria.
3. Separate observed facts from assumptions (TBD). Include committed vs uncommitted work and actual evidence for each check.
4. Never include tokens, secrets, private session transcripts, environment values or confidential logs.
5. By default return Markdown **in chat only**. If explicitly given `--write <local-path>`, check if the path already exists and require approval before overwriting. No commits, pushes, branches, resets, autonomous continuations or cross-provider calls.
## Required output
### Task and acceptance criteria
### Repository and worktree state
### Changes completed / pending
### Verification and evidence
### Decisions, constraints and risks
### Next action and approval boundaries
### Copyable handoff
Standalone Markdown to paste into another session.

Arguments: $ARGUMENTS
