# Deployment readiness and rollback

This is a reusable preflight and recovery guide for projects adopting Code Agent Harness. It is a planning artifact, **not** a deploy script.

## Start with concrete release identity

Record the following before making a GO / NO-GO decision. If unavailable, mark it `TBD` and the dependent gate `BLOCKED`.

| Field | Evidence / source |
|---|---|
| Target repository, commit SHA, tag/version | Read-only Git history, approved PRs, release manifest |
| Target environment and release owner | Repository deployment docs, explicit owner confirmation |
| Currently deployed version and configuration | Verified environment inventory (no secret values) |
| Artifact and build provenance | Workflow run for exact SHA, image digest or archive checksum |
| CI and approval status | Checks and reviews tied to target commit |
| Migration and dependency inventory | Schema changes, feature flags, APIs, workers, FE compatibility |
| Previous known-good artifact and data checkpoint | Verified registry retention and backup/recovery procedure |

A passing workflow for a different SHA is not evidence for the release candidate. A matching checksum protects integrity relative to the published digest, but is not independently signed proof of publisher identity.

## Safe release gate

1. **Change control:** Confirm scope, immutable commit, approvals, release notes, and any required security review. Keep unreleased development changes out of hotfixes.
2. **CI and tests:** Verify the exact candidate's required checks and any platform matrix; record failed, skipped, and blocked checks with reasons.
3. **Artifact:** Identify the immutable digest and how the deployment references it. Do not rely solely on mutable tags.
4. **Compatibility:** Identify FE/API/database/worker relationships and rollout order. Prefer backward-compatible, additive schema changes, then switch consumers, then remove legacy shapes in a later release.
5. **Environment:** Confirm documented secrets/permissions, resource limits, service dependencies, feature flags, readiness checks, and network access without exposing secret values.
6. **Recovery:** Confirm previous compatible artifact, restore point, ownership, and an actual path to roll back. If a destructive data migration was run, code rollback alone may be unsafe.
7. **Approval:** Deliver a written GO / NO-GO / BLOCKED report. An agent's GO does **not** authorize publishing, migrations, deployment, or rollback; obtain explicit action and environment approval.

## Rollout plan template

Use the project's actual provider/runbook. Do not assume a platform has blue/green deploys or instant rollback.

| Stage | Plan | Safe checkpoint |
|---|---|---|
| Before deploy | Confirm release identity, backup health, critical service status, and on-call/release owner | Record baseline artifact and data state |
| Database preparation | Run only separately approved, tested, compatible migrations | Confirm restore method and migration status |
| Deploy | Promote the approved immutable artifact through the documented delivery pipeline | Preserve last-known-good artifact reference |
| Smoke checks | Exercise representative UI/API/auth path, background work, and dependency connectivity | Collect observed health and error evidence |
| Observe | Evaluate metrics/logs against documented thresholds, if any | No unapproved implicit success or timeout |
| Complete | Confirm acceptance and note deployed SHA, evidence and open issues | Release owner acknowledges completion |

For multiple repositories, identify each artifact and version explicitly, with a dependency and sequencing plan. A frontend rollback might require a compatible API; database restoration must account for writes that occurred after the checkpoint.

## Rollback decision and execution boundary

Define triggers **before** deployment (for example a real health-check failure, new severe errors, or an unacceptable data integrity issue). Never invent thresholds, time limits or an incident owner.

When triggered, the approved human operator chooses the documented response:

1. Pause further rollout and identify observed impact; gather non-sensitive evidence.
2. Assess whether feature flags or a safe traffic switch mitigate impact without a binary rollback.
3. Confirm the previous artifact is compatible with the **current** schema, configuration, and data.
4. If compatible, restore the previous pinned artifact using provider-specific approved procedures.
5. If a migration is incompatible, stop and follow the separately approved data recovery plan. A restore can discard newer writes; do not do it automatically.
6. Re-run smoke checks, verify that the intended artifact is live, and document user impact and follow-up work.

Never run `terraform apply/destroy`, SQL schema changes, `git reset --hard`, release tag pushes, CI dispatches, or production rollback merely because an assessment recommends them.

## Different deployment shapes

- **Static frontend** (for example Cloudflare or Vercel): verify build SHA, environment variables, API compatibility and provider-specific deployment/rollback behavior.
- **Containerized API** (for example Railway, Render, or self-hosted Docker): verify pinned image digest, health checks, environment configuration, exposed ports, background worker compatibility and restart behavior.
- **Database** (for example PostgreSQL): identify migration forward/backward compatibility, preservation of data, backup snapshot/restore evidence, and the period of divergent writes.
- **Agent harness itself**: validate the GitHub tag candidate against `main`, both Linux/macOS CI, install/update/uninstall tests, distributable archive/checksum and the retained previous release. See [publishing instructions](./releasing.md).

These are categories of checks, not claims that a service has a specific feature or rollback mechanism.

## Read-only entry points

| Harness | Entry point |
|---|---|
| Claude Code | `/release-readiness` |
| Codex | `$release-readiness` |
| OpenCode | `/release-readiness` |
| GitHub Copilot CLI | `Release Readiness` |
| Antigravity | `/release-operations` shared skill |

Provide the target SHA/version, environment, current deployed baseline, and any observed CI/artifact evidence. If the target environment is unknown or mandatory evidence is missing, return `BLOCKED`. Execution remains a separate explicit user request and approval.
