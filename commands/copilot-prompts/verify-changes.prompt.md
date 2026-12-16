---
description: "Run relevant existing quality gates for the changed files and report execution evidence."
name: "Verify Changes"
argument-hint: "[--plan] [--base branch-or-ref] [optional target scope]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `quality-gates` and `workflow-contracts` skills.

## Intent
Verify current changes using **existing project commands** and publish accurate evidence, without silently weakening checks.

## Procedure
1. Read local AGENTS.md, README, CI workflow and package/build manifests. Inspect `git status` and diff against base (default tracked base if available); include untracked files.
2. Determine stack and smallest relevant safe checks: Python pytest/Ruff/type check, TypeScript tests/ESLint/typecheck/build, or the repository's own named scripts. Choose commands from project configuration rather than assuming a tool is installed.
3. With `--plan`, report proposed commands and stop; do not execute.
4. Otherwise run applicable local checks, focused first. Avoid commands that alter production data, make remote calls, install dependencies, rewrite snapshots, invoke migrations, start services, or edit source without user approval. Checks may create local caches/artifacts; mention that risk.
5. Do not bypass hooks, suppress failures, change configs, fabricate coverage or report a proposal as PASS.
6. Capture exit codes, command names and relevant concise failure summaries. Missing runtimes become BLOCKED; inapplicable checks SKIPPED.

## Required output
### Change scope
Branch, base/changed files, detected stack and assumptions.
### Gates and results
Each check: command, PASS/FAIL/BLOCKED/SKIPPED/NOT RUN, observed evidence.
### Failures or limitations
Actionable diagnosis without hiding incomplete checks.
### Recommended next action
Smallest safe fix or further verification; no automatic PR, commits or deployment.

Arguments: $ARGUMENTS
