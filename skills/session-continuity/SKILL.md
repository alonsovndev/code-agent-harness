---
name: session-continuity
description: "Use to resume interrupted development from inspected repository evidence or prepare a portable, secret-free context handoff between independent AI coding sessions."
argument-hint: "Choose resume-work or handoff-work; optionally provide a ticket, task hint or approved file path."
user-invocable: true
---

# Session Continuity

Two related workflows: **resume-work** and **handoff-work**. Both are read-only by default.

## Source of truth
- Inspect project instructions, branch, `git status --short --branch`, recent commits and relevant diffs before reporting progress.
- Separate committed work, uncommitted changes, specs/tickets, observed tests and inferred TODOs.
- Do not assume the current or next assistant can read previous chat sessions. Never invent a feature goal, test pass, CI result, PR or acceptance criterion.
- Follow `workflow-contracts` evidence statuses: PASS, FAIL, BLOCKED, SKIPPED, NOT RUN.
- No reading secrets, tokens or irrelevant private files; redact any accidentally encountered values.

## Resume mode
Return repository state, confirmed vs TBD objective, completed vs pending work, observed verification, risks and **one** recommended next safe action. Do not automatically execute that action or modify files.

## Handoff mode
Return a self-contained Markdown handoff with Task/acceptance criteria, Repository/branch, Committed and uncommitted work, Verification, Constraints/decisions, Risks/TBD, and Next safe action + approval boundary. The human copies it to another CLI. Do not invoke another AI provider.

File writes require an explicit user path and no overwrite without approval. Neither mode resets, stashes, checks out branches, commits, pushes or fetches.

## Platform entry points
Claude and OpenCode: `/resume-work` or `/handoff-work`.
Codex: `$resume-work` or `$handoff-work`.
Copilot: Resume Work or Handoff Work.
Antigravity: `/session-continuity` with resume or handoff mode.
