# CI failures and change impact

| Goal | Claude / OpenCode | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| Diagnose an exact GitHub Actions run | `/debug-ci <run-id>` | `$debug-ci <run-id>` | Debug CI | `/ci-debugging` |
| Assess blast radius before editing | `/impact-analysis <change>` | `$impact-analysis <change>` | Impact Analysis | `/change-impact` |

Both workflows are **read-only by default**. Remote CI job/log reads require authorized network access; missing access is BLOCKED, never treated as success. No remote reruns, workflow dispatch, posting logs or bypassing checks. Impact-analysis traces only code/dependencies visible in the repository and labels unknown external consumers TBD. These commands do not launch other coding models or change production state.
