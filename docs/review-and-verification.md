# PR review and local change verification

Both commands reuse existing first-party skills and the common `workflow-contracts` evidence statuses. They are independent from creating PRs, approving reviews and release execution.

| Goal | Claude / OpenCode | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| Findings-first PR review | `/review-pr 42` | `$review-pr 42` | Review PR | `/pr-review` |
| Verify current diff | `/verify-changes` | `$verify-changes` | Verify Changes | `/quality-gates` |

Use `/review-pr` to examine an existing PR diff and CI evidence; never approve, merge or post reviews unless separately authorized. Missing remote access is BLOCKED, not PASS. Use `/verify-changes --plan` to see proposed quality gates without running them, or `/verify-changes` to run applicable existing local checks. Local tests may write caches or artifacts; risky writes/remote actions require approval. Neither command automatically creates a PR, commits code or deploys.
