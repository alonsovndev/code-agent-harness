---
name: ci-debugging
description: "Use to diagnose GitHub Actions or repository CI failures from explicit run/job evidence without rerunning workflows, exposing secrets, or editing code without authorization."
argument-hint: "Provide exact CI run URL or ID and optionally a failing job/step."
user-invocable: true
---

# Evidence-led CI Debugging

- Use the `github-actions` and `quality-gates` skills. Read existing workflow files and commands before inferring failure.
- Resolve the **specified** run URL/ID and attempt, not merely the latest workflow run. Require allowed read-only GitHub access before retrieving remote job results or logs; if unavailable report BLOCKED.
- Find the first causal failing step, compare workflow revision and local source only if accessible. Clearly differentiate confirmed root cause from hypothesis.
- Quote only safe, minimal redacted log lines; never surface secret values, token-shaped strings, signed URLs, credentials or personally identifying log data.
- Recommend the smallest safe correction and local reproduction. Do not rerun, cancel, trigger, approve or disable checks, install dependencies, push branches or modify remote state.
- Use `workflow-contracts` statuses and output: exact run/job; failure evidence; confirmed/hypothetical diagnosis; suggested fix; verification; risks/next action.

Antigravity: invoke `/ci-debugging`, supplying a run ID/URL. Claude, Codex, OpenCode and Copilot have the named debug-ci command equivalent.
