---
name: workflow-contracts
description: "Use to keep coding workflows and reporting consistent across Claude Code, Codex CLI, OpenCode, Copilot CLI, and Antigravity. Defines shared evidence rules and output contracts for work, PRs, reviews, tests, architecture, audits, and release readiness."
argument-hint: "Specify the workflow or agent responsibility and the available task evidence."
user-invocable: true
---

# Cross-Harness Workflow Contracts

Use this **first-party, platform-neutral** contract for matching workflows when switching coding tools. The *provider interface may differ*, but goals, approvals, safety rules, evidence and completion criteria must not.

## Shared invariants (all workflows)

- Read project-level instructions first; preserve repo-specific architecture, branch rules, quality gates and user-approved scope. Local project rules may be stricter.
- Derive facts from inspected files and executed tools. Never fabricate tests, commits, PR links, dates, architectural details, or approval.
- Report verification as **PASS** (observed succeeded), **FAIL** (observed failed), **BLOCKED** (not executable because prerequisite unavailable), **SKIPPED** (not applicable, with reason), or **NOT RUN** (applicable but not attempted, with reason). A suggestion or proposed check is **not** PASS.
- Distinguish **completed** actions from **proposed** actions and identify the source of each observed result.
- Never access or expose credentials; never weaken tests, branch protections or other safety controls. A documented GO decision is not permission to deploy.
- Keep results concise and actionable. Use the contract below when it applies, and preserve the specific workflow's additional output requirements. Do not force an unrelated command into an inappropriate template.
- **No automatic handoff across providers:** invoking a Claude command never launches Codex (or any other tool). Switching tools is a human-driven choice; context transfer is explicit.

## start-work — work-completion

**Required behavior:** Use `work-execution` as the source of truth. Accept pasted requirements or a ticket id only when its contents can be read with authorization. Scale planning by complexity and risk; no extra plan approval for clear small low-risk implementation requests, short plan approval for medium work, phased plan approval for large/high-risk work. Do not bypass a declined plan. Reuse a safe working branch or create one if required; no remote synchronization without authorization. Run checks; an explicit user invocation of Start Work authorizes committing the scoped implemented changes only after all required checks pass. Failed, blocked or not-run required checks prevent automatic commits. Honor `--no-commit` and prohibitions; simply loading the skill is not commit authorization. Never push/create a PR automatically. `--plan` stops after planning (local spec after confirmation or inline if read-only); no branch, production code edits or commits, even with conflicting arguments.

**Required output:**

```markdown
## Outcome
- Implemented | Planned | Blocked | Not started: {specific task outcome}
## Work context
- Repository / branch / ticket or local spec path: {observed values or TBD}
## Changes
- {files or proposed scope; specify whether applied}
## Verification
- {check command or artifact} — PASS | FAIL | BLOCKED | SKIPPED | NOT RUN: {evidence / reason}
## Remaining risks
- {unverified behavior or None}
## Next action
- {one safe action; suggest the tool's create-pr entry point only when implementation is ready}
```

## create-pr — pr-readiness

**Required behavior:** Use the repository topology and working branch; this user-invoked workflow permits committing current changes, pushing the **working** branch, and opening a PR. Never push `main`, merge, force-push, stage secrets, or claim CI passed without inspection. Mark incomplete evidence plainly.

**Required output:**

```markdown
## PR result
- Created | Updated | Blocked: {PR URL/number if actually observed, otherwise TBD}
## Changes
- Base / head / commits and scope: {observed values}
## Verification
- {checks run or inspected with PASS | FAIL | BLOCKED | SKIPPED | NOT RUN}
## Remaining risks
- {missing evidence, pending CI/review, or None}
## Next action
- {review, fix, or user-authorized merge; never claim merged unless observed}
```

## release-readiness — release-assessment

**Required behavior:** Read-only assessment of the exact candidate commit/artifact and environment. Check CI, approvals, migration and API compatibility, smoke/recovery checks, and prior deployed version if known. **No** tag, publish, workflow dispatch, deploy, migration or rollback.

**Required output:** Follow the `release-operations` skill's `Release target`, `Gates`, `Deployment and recovery plan`, and `Decision` layout. Decision must be **GO**, **NO-GO** or **BLOCKED**, and must identify evidence or required approval. Unknown mandatory gates stay BLOCKED.

## audit-repo — repository-audit

**Required behavior:** Scan read-only; scope from arguments; report observed issues and gate evidence. A user-invoked `--fix` or separate explicit approval may permit a scoped fix after reporting findings, but never an unrequested repo-wide rewrite.

**Required output:**

```markdown
## Repo summary
- Stack / scope examined / assessment (healthy | needs attention | needs significant work)
## Findings by category
- {severity, path:line, concrete evidence, impact; say None if no confirmed finding}
## Prioritized action plan
- {proposed action, impact, effort and risk}
## Quick wins
- {small, low-risk improvements or None}
## Quality gate status
- {lint/format/type-check/tests/build with PASS | FAIL | BLOCKED | SKIPPED | NOT RUN}
## Next action
- {approval needed or focused follow-up}
```

## explain-architecture — architecture-explanation

**Required behavior:** Read actual repository documentation; tailor to manager/security/engineer/all audience; preserve known facts and mark assumptions TBD. Do not invent diagrams, systems, services or saved file paths. A requested ADR is a *decision document*, not proof the decision was accepted.

**Required output:**

```markdown
# Architecture Overview: {observed system name}
## Purpose
## System Summary
## {Audience-specific sections}
## Evidence and assumptions
- {source files and TBD areas}
## Open Questions / Next Steps
```

If producing an ADR, instead use `Context`, `Decision`, `Consequences`, and `Alternatives Considered` with **Proposed** status unless accepted by the project.

## code-review — review-findings

**Required behavior:** Review a supplied diff or scope read-only by default. Lead with actionable, evidence-backed findings; do not report style-only issues as critical vulnerabilities.

**Required output:**

```markdown
## Findings
- critical | blocking | advisory `path:line` — {issue, impact and specific mitigation}; or "No confirmed findings in reviewed scope."
## Verification
- {checks actually run/inspected and their statuses}
## Residual Risk
- {unverified scope or None}
```

## test-engineer — test-assessment

**Required behavior:** Analyze coverage read-only unless explicitly delegated to write tests. Never change failing tests solely to force a green build. State which platform / test level was actually exercised.

**Required output:**

```markdown
## Test assessment
- {observable behavior, scope and gaps}
## Test changes
- {paths, assertions and whether implemented or proposed}
## Verification
- {actual commands/results with PASS | FAIL | BLOCKED | SKIPPED | NOT RUN}
## Residual risk
- {unverified cases or None}
```

## tech-lead — technical-decision

**Required behavior:** Clearly distinguish observed architecture, proposed decisions, alternatives, risks and approvals; do not make delivery commitments. For audience-specific explanations use `architecture-explanation` instead.

**Required output:**

```markdown
## Objective and context
## Decision or recommendation
- {status: Proposed | Accepted (only with observed evidence)}
## Alternatives and tradeoffs
## Risks and assumptions
## Validation and next action
```

The templates define **semantic equivalence, not byte-identical model responses**. Some providers expose different commands, permissions and file access. If a tool cannot perform a required action safely, report BLOCKED and a manual continuation step rather than claiming parity.
