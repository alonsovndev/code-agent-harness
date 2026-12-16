---
description: "Perform a read-only findings-first review of a pull request with observed check evidence."
name: "Review PR"
argument-hint: "<PR-number-or-URL> [optional review focus]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `pr-review` and `workflow-contracts` skills.

## Intent
Review an actual pull request for correctness, security, regressions, and test gaps. **Read-only:** do not post comments, reviews, approvals, requested changes, labels, merges or code edits.

## Procedure
1. Read repository review guidelines and the `pr-review` skill. Accept a PR number/URL or explicitly stated branch diff. Never invent PR content.
2. If a GitHub client with permitted read access is available, inspect PR base/head, description, changed files, patch, commits and latest checks. Otherwise use an available local diff and mark remote evidence BLOCKED.
3. Review code semantics, edge cases, auth/trust boundaries, concurrency/data consistency, migrations, and tests. Use `code-review` agent and `security-reviewer` or `test-engineer` only if relevant and available.
4. Cite exact changed file paths and diff line ranges. Avoid speculative findings; identify assumptions and unreviewed areas. Never expose secret content.
5. Give a risk assessment without inventing a pass. Report CI/checks as PASS/FAIL/BLOCKED/SKIPPED/NOT RUN only when verified.

## Required output
### PR scope
PR URL/number, observed base/head, diff and evidence boundaries.
### Findings
Blocking / advisory path:line with impact and actionable mitigation; or no confirmed findings.
### Verification
Test/CI statuses with evidence or reason.
### Residual risks
Missing checks, unchecked files, unresolved questions.
### Recommendation
Ready for human review / changes recommended / BLOCKED (not approval or merge).

Arguments: $ARGUMENTS
