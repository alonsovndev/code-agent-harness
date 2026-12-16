# Session continuity

The `/resume-work` and `/handoff-work` workflows are read-only by default and intentionally do not call or transfer sessions to another AI provider.

| Task | Claude / OpenCode | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| Reconstruct current task state | `/resume-work` | `$resume-work` | Resume Work | `/session-continuity` resume |
| Generate copyable context | `/handoff-work` | `$handoff-work` | Handoff Work | `/session-continuity` handoff |

In your project checkout run `/resume-work`, then `/handoff-work` when switching to Codex or another tool. Paste the handoff in the new session and ask it to inspect local state before acting. Unlike the developer installer, these workflows do not create branches, commits, files, PRs, or remote calls. A handoff file is written only with a user-selected path and overwrite approval.
