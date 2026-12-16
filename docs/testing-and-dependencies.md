# Targeted regression tests and dependency health

| Goal | Claude / OpenCode | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| Generate behavior/regression tests | `/generate-tests <scope>` | `$generate-tests <scope>` | Generate Tests | `/test-strategy` |
| Review dependency and license risk | `/review-dependencies` | `$review-dependencies` | Review Dependencies | `/dependency-review` |

`/generate-tests --plan` writes no files. Without --plan, it may create only scoped **test** files and run safe existing test commands. Do not change production code, dependencies or CI without separate approval.

`/review-dependencies` is read-only; manifest evidence cannot establish current CVEs, latest package versions or license compliance. Fresh registry/advisory queries require authorized access, and any package upgrades require separate approval.

Both workflows use `workflow-contracts` PASS/FAIL/BLOCKED/SKIPPED/NOT RUN statuses and never trigger a deployment or second AI model.
