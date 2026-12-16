---
description: "Diagnose a GitHub Actions failure from exact run and job evidence without rerunning workflows."
name: "Debug CI"
argument-hint: "<run-id-or-URL> [optional job or step]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `ci-debugging` skill and `workflow-contracts` reporting expectations.

## Intent
Diagnose a failing CI run without claiming a guessed cause is confirmed. **Read-only investigation by default.**

## Procedure
1. Read `github-actions` and `ci-debugging` skills, local workflow YAML and repo testing instructions.
2. Resolve the explicitly supplied GitHub Actions run ID/URL and repository. Never substitute a more recent run silently. Confirm permissions before remote read calls.
3. Inspect run attempt/conclusion, failing job(s), failing step(s), relevant logs, check annotations, and matching workflow revision where accessible. Redact secrets, credentials, env values, signed URLs, and PII.
4. Identify first causal error, not only downstream symptom. Distinguish reproducible root cause, likely hypothesis, and unknowns. Compare local code/workflow when relevant.
5. Provide minimal reproduction, candidate fix, and local checks. Do **not** rerun/cancel/disptach CI, modify workflows, push, open PRs, or bypass checks without a separate explicit authorization. If logs unavailable report BLOCKED.

## Required output
### CI target
Exact URL, run ID/attempt, commit/workflow if observed.
### Failing job and step
Observed conclusion and actionable log excerpt (redacted).
### Root-cause assessment
Confirmed vs hypothesis, supporting evidence and alternatives.
### Fix and validation plan
Focused proposed changes; safe local reproduction commands.
### Verification and blockers
Observed PASS/FAIL/BLOCKED/SKIPPED/NOT RUN; remaining unknowns.

Arguments: $ARGUMENTS
