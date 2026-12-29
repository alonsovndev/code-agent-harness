---
name: mobile-creation
description: "Plan and build a new mobile app with stack-appropriate native UX, storage, security, compatibility, tests and delivery after explicit plan approval."
argument-hint: "Mobile app purpose, users, supported platforms, requirements, destination and stack; optional --plan or --first-party-only"
user-invocable: true
---
# Create Mobile

Apply the `workflow-contracts`, `spec-planning` and `community-capabilities` skills. Use for a greenfield mobile app or independently scoped new app in a larger workspace.

## Plan before writing

- Inspect the destination, repository rules, existing apps, manifests, native projects, templates and architecture decisions without editing. If the scope would overwrite an existing mobile app, stop and suggest mobile audit or refinement. Clarify users, critical journeys, requirements, exclusions, branding, target Android/iOS versions, device classes and available test/build resources. Mark unknowns TBD.
- Prefer the simplest stack that meets platform APIs, performance, maintenance and team constraints. React Native with Expo and TypeScript is a suitable cross-platform starting point, not a requirement; apply `react-native-expo` only for React Native and Expo-specific checks only for Expo. Preserve an explicitly selected native, Flutter or other stack; use the corresponding project guidance. Prefer compatible pinned dependencies and a reproducible lockfile or equivalent. Verify current framework/platform requirements before selecting versions. A placeholder template is not a working starter.
- Resolve applicable architecture, design, ux, accessibility, performance, offline, security, compatibility, notifications, testing, observability, delivery and stack capabilities. Respect `--first-party-only`; use the first-party baseline in `mobile-audit` even if no community skill matches.
- Plan accessible native navigation and screen flows, including empty/loading/error/offline states, safe areas, keyboard, text scaling, touch targets, platform conventions and established branding. Do not copy web-only UI or assume identical Android/iOS behavior.
- Define feature boundaries, state ownership, API contracts when relevant, local data durability and migrations, permissions, account/logout behavior, privacy and secure storage. Choose local-only, connected or offline-first by requirement; no automatic backend, account, SQLite, Firebase or synchronization. Where synchronization is needed, design durable pending writes, acknowledgement, conflict policy, idempotency, reconnect and recovery.
- Identify native dependencies, permissions, deep links, background limits, hardware requirements, notifications and build mode when applicable; distinguish Expo Go from an actual development build. Plan Android/iOS compatibility, signed release candidate checks, update/runtime compatibility and distribution channels only for supported platforms.
- Plan feature slices, unit/component/integration tests and representative emulator/device checks (including interrupted operations and upgrades where relevant). Define quality gates, safe test data, privacy-aware crash reporting if justified, release version/build numbers and recovery strategy. Keep CI checks distinct from installation and physical-device evidence.
- Present scope, platforms, stack rationale, architecture, user journeys, data/privacy model, delivery constraints, phased plan, acceptance criteria, selected capabilities and verification limits. **Stop for explicit approval before writing files, scaffolding, installing dependencies or creating a branch.** With `--plan`, stop after the plan regardless of approval; continue only via a new implementation request.

## Implement after approval

Follow project rules and `git-repo-flow`; implement approved scope in small feature slices. Apply `test-strategy`, `quality-gates`, `security-basics` and relevant stack guidance. Keep native permissions minimal and never embed privileged credentials. No automatic third-party skill installation, commit, push, PR, signing, device installation, build submission, paid cloud build, OTA update, notification to real users or release. Approval of the plan does not separately authorize dependency changes, external services, secret access or distribution.

When the current assistant supports authorized delegation, the existing React Native specialist can help with matching native work; security or release specialists can review their respective boundaries. Never launch another provider.

Run authorized local lint/type/compile, unit/component/integration checks and applicable local build checks. Record each supported platform's actual results; no assumptions of native correctness based on JS tests or Expo Go. Run emulator/device checks only within authorized isolated resources. Review changed code, configs, contracts, migration and upgrade safety and docs. Report unverified checks without weakening gates.

## Required output

Scope, platform/stack decisions, UX and data/security considerations, plan or implementation outcome, approval status, actual capability usage, changed files (if any), separate platform-specific verification evidence, risks and next action.
