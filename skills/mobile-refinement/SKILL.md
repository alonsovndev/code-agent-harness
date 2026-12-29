---
name: mobile-refinement
description: "Review, plan and incrementally improve an existing mobile app while preserving native behavior, stack, data and runtime compatibility. Use --audit for read-only review."
argument-hint: "App, platform, feature or diff; optional --audit, --focus <area> or --first-party-only"
user-invocable: true
---
# Improve Mobile

Apply `workflow-contracts` and `community-capabilities`. Reuse the assessment checklist, scores and output rules from the `mobile-audit` skill; do not introduce a second review procedure.

## Modes and scope

- Default: inspect, report findings and an incremental plan, then wait for explicit approval before implementing.
- `--audit`: read-only for the entire invocation; never edit, branch, install, build, sign, distribute, push, send notifications, publish OTA updates or mutate data. Never let other arguments override audit mode. Stop after assessment and plan even if unrelated work was previously approved.
- `--focus <area>`: restrict to architecture, ux, accessibility, performance, offline, security, compatibility, notifications, testing, observability, delivery. Reject unsupported values; include only necessary context. Respect `--first-party-only`.
- Inspect the requested app, platform, feature or diff. Preserve the existing stack, theme, navigation, supported platforms, user behavior, native modules and API/local data contracts. If no app exists, suggest mobile creation.

## Assess and plan

1. Inspect project rules and relevant code/config, existing tests, device/build evidence, native and data contracts. Apply the mobile audit baseline, read-only restrictions, capability discovery and evidence rules. Do not use real user data or contact external systems.
2. For failures, match root-cause guidance by capability, trace failing boundaries, use existing authorized evidence and isolate hypotheses. Consider native lifecycles, network/permission failures and platform differences. Do not add instrumentation in planning mode. Distinguish device-measured performance and observed UX from static hypotheses.
3. Plan the smallest coherent changes with concrete files, acceptance criteria and safe regression checks. Preserve backwards compatibility of API/local schemas, installed native runtime, deep links, stored credentials and pending operations. If migration or upgrade is required, plan recovery and test an older installed version with disposable data. Breaking changes, platform expansion or stack migration need specific approval.
4. Report findings, scores where evidence allows, capability usage, plan, risk and verification limits. **Stop and wait for explicit approval before modifying the app.** `--audit` stops here and needs a separate implementation request.

## Implement after approval

Follow `git-repo-flow` and repository rules. Reuse existing libraries and native patterns. Apply `react-native-expo` only for matching stacks, `test-strategy`, `quality-gates` and relevant security and release guidance; do not mix unrelated refactors. No automatic community skill installation, dependency changes, commit, push, PR, signing, device installation, paid cloud build, store submission, OTA publication, live migration or real notification sends. Separate authorization is required for external-system changes and distribution.

When authorized and available within the current assistant, use the existing React Native specialist for matching native issues or the security/test/release specialists for scoped review. Never launch another provider.

Run actual authorized local checks; add regressions for approved fixes, migrations and affected lifecycle cases. Test supported platforms independently where resources permit, measure before/after when possible, distinguish emulator vs physical-device results and report missing checks without weakening gates. Review final diff, native/runtime compatibility, data integrity, permissions and docs.

## Required output

Scoped audit findings and plan with approval status; after approval, changed files, preserved/changed behavior and contracts, capability usage, platform-specific verification evidence, risks, remaining gaps and next action.
