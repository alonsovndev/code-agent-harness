---
name: release-operations
description: "Use for release readiness assessments, CI and artifact evidence, deployment sequencing, migration compatibility, rollback and recovery preparation, and post-deploy verification. Does not publish releases or deploy."
argument-hint: "Specify repository, release version/commit, target environment, deployed baseline, and any CI or deployment evidence."
user-invocable: true
---

# Release Operations

Assess a proposed delivery before any release action. Keep the workflow read-only and evidence-based.

## Scope

- Identify the immutable target commit, version, target environment, and previous deployed version. Unknowns are `TBD`.
- Verify local evidence from the repository: selected changes, relevant tests, CI configuration, migrations, release notes, dependencies, artifact generation and integrity, and platform setup.
- Review release status from GitHub or other providers **only if external access is authorized and available**. Otherwise mark those gates `blocked`.
- Inspect operational risk: environment compatibility, secrets permissions, container/app health checks, monitored errors, and rollout ordering.
- For schema changes, confirm backward/forward compatibility, a backup checkpoint, and whether a rollback needs data restoration. Never treat artifact rollback as automatic database rollback.
- For hotfixes, distinguish the currently deployed version from `main` and keep unrelated unshipped changes out of the proposed patch.
- Prepare an ordered pre-deploy / deploy / verify / rollback runbook. Do not assume a platform supports traffic shifting, rollback, backup, or health checks without project evidence.
- Provide a `GO`, `NO-GO`, or `BLOCKED` outcome, supported by the checks actually performed. No critical unknown may be treated as a pass.

## Safety

- This is **planning and verification only**. No automatic merge, tag, GitHub Release, deployment, migration, infrastructure apply, rollback, or CI workflow dispatch.
- Never read credentials or production data. Do not execute destructive Git, database, or infrastructure commands.
- Require explicit approval for any future external action, including read-only API calls where project policy requires consent.
- Validate assumptions, prefer cheap focused checks, and avoid inventing an operational owner, SLO, duration, or failover capability.
- Use `test-engineer` for unverified testing obligations and `security-reviewer` for material trust-boundary changes.

## Readiness report

```markdown
## Release target
- Repository / environment / target / baseline: ...
- Evidence used: ...

## Gates
| Gate | Status (PASS/FAIL/BLOCKED/N/A) | Evidence / missing check |
|---|---|---|
| Target identity, PRs, approval | ... | ... |
| CI and regression tests | ... | ... |
| Artifact provenance and integrity | ... | ... |
| Migration/data compatibility | ... | ... |
| Rollout and environment prerequisites | ... | ... |
| Health checks and monitoring | ... | ... |
| Backup and rollback verification | ... | ... |

## Deployment and recovery plan
- Pre-deploy checkpoints: ...
- Ordered rollout: ...
- Smoke tests and rollback trigger: ...
- Restore previous compatible artifact: ...
- Data recovery and post-rollback validation: ...

## Decision
GO | NO-GO | BLOCKED: evidence-based reason, open blockers, approval needed.
```

Use `quality-gates`, `github-actions`, `git-repo-flow`, and `container-runtime` where relevant. Use `tag-release` only after a separate explicit request and approval.

## Cross-harness reporting

The `workflow-contracts` skill's **release-assessment** contract points to this skill's existing Release target, Gates, Deployment and recovery plan, and Decision report. Continue to keep all checks read-only and mark unknown mandatory gates BLOCKED.
