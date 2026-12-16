---
description: "Add focused behavior-driven tests for existing functionality or a bug regression."
name: "Generate Tests"
argument-hint: "<feature-or-file> [optional regression scenario] [--plan]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `test-strategy` skill and `workflow-contracts` for evidence statuses.

## Intent
Add valuable tests of **observable behavior** with minimal changes to the existing project suite.

## Procedure
1. Read project rules, `test-strategy` and `quality-gates` skills, framework configuration, and nearby tests before making changes.
2. Identify requested feature, public seam, accepted behavior, key positive/negative/boundary cases and the smallest test level needed (unit/integration/contract/UI).
3. Check working tree before edits; preserve user changes. For `--plan` return proposed tests and stop without file edits.
4. Otherwise invocation authorizes adding or adjusting **test files** for the specified scope. Do not alter production code, dependencies, schema, CI or fixtures outside the scope without separate approval. Never weaken existing tests or use snapshots solely to inflate coverage.
5. Reuse established fixtures/data setup; avoid production databases, real external services, credentials, network calls and nondeterministic external dependencies without approval.
6. Run only appropriate safe test commands if available; distinguish test execution from skipped/unavailable runners. Do not claim coverage measurements without a real tool result.

## Required output
### Behavior and test plan
Scope and chosen test seams, assumptions and proposed cases.
### Tests created
Actual test files and assertions, or NOT RUN when `--plan`.
### Verification
Exact commands/status PASS/FAIL/BLOCKED/SKIPPED/NOT RUN with evidence.
### Gaps and risks
Unverified cases, flaky behavior or uncovered integration surfaces.
### Next action
Smallest follow-up; no commit, push, PR or merge.

Arguments: $ARGUMENTS
