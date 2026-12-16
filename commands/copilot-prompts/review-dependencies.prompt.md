---
description: "Review package manifests and lockfiles for maintenance, license and security risks without updating anything."
name: "Review Dependencies"
argument-hint: "[--scope runtime|dev|all] [optional path or package]"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use the `dependency-review` skill and `workflow-contracts` for evidence statuses.

## Intent
Assess dependency risk and maintenance opportunities with evidence and without automatically updating packages.

## Procedure
1. Read `dependency-review` and `security-basics` skills, repo instructions, package manifests, lockfiles, version constraints, package manager and CI update policies.
2. Inventory direct runtime/dev dependencies and **observed** transitive dependencies if a lockfile exposes them; note any missing lockfile/reproducibility risk.
3. Identify packages that appear unused/duplicated, risky unconstrained versions, unsupported runtime constraints, native build risks, license/provenance questions, and available vulnerability evidence. Separate verified advisory IDs/fixed versions from hypotheses. Do not guess CVEs, update dates, installed versions or license conclusions.
4. Offline manifests alone cannot establish latest versions or absence of vulnerabilities. For fresh advisory/version data, request permission to query trusted registries or existing authorized scanners. Report BLOCKED or NOT RUN when unavailable.
5. Propose small, compatible upgrade batches with testing/rollback plan and relative urgency. **Read-only:** no network queries without approval, package installs, upgrades, lockfile writes, security-ignore rules, CI edits, or commit/push.

## Required output
### Inventory scope
Manifest/lockfile paths, package manager, direct/transitive evidence.
### Findings
Priority, package/current observed version, issue type, source/evidence or TBD.
### Proposed upgrade plan
Compatibility concerns, license/provenance review, validation and rollback.
### Verification
Scanner/registry checks PASS/FAIL/BLOCKED/SKIPPED/NOT RUN.
### Next action
User-approved focused follow-up; no auto-updates.

Arguments: $ARGUMENTS
