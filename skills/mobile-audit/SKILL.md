---
name: mobile-audit
description: "Evidence-based read-only mobile application review for native UX, architecture, performance, offline behavior, security, compatibility, testing and delivery."
argument-hint: "App, platform, feature or diff; optional --focus <area> or --first-party-only"
user-invocable: true
---
# Audit Mobile

Apply the `workflow-contracts` and `community-capabilities` skills. This workflow is always read-only, not a fix, build or distribution workflow.

## Scope and evidence

- Establish the target, users, supported platforms/versions, stack, runtime/build mode, critical workflows, data model and available evidence. Inspect repository rules, manifests/lockfiles, navigation, representative screens, native configurations/modules, persistence, network boundaries, tests, CI and release docs. Distinguish configured, planned and verified capabilities; never infer iOS support from Android evidence or vice versa.
- Default to all applicable areas. `--focus <area>` limits assessment to one of: architecture, ux, accessibility, performance, offline, security, compatibility, notifications, testing, observability, delivery. Reject unsupported values and list choices. Accept a specific app, platform, feature or diff; state exclusions. If no app exists, suggest mobile creation.
- Match installed approved capabilities by purpose; respect `--first-party-only`. Apply `react-native-expo` only to React Native, with Expo-specific guidance only when detected. Otherwise apply the portable baseline and actual stack conventions. Prefer native rather than web-only UI guidance.
- No file edits, branch creation, installations, builds, signing, device installation, commits, PRs, OTA updates, distribution, remote API calls, notification sends, data mutations or writes to any service. Inspect existing local or user-supplied evidence; do not run tests or tools that write artifacts, active probes or scripts in audit mode. Never access production, live devices, cloud accounts or secret files; redact sensitive values. Report missing evidence and propose later isolated verification.

## First-party baseline

Assess selected and applicable areas independently of external skill availability. These are review criteria, not instructions to edit.

| Area | Review criteria and supporting guidance |
| --- | --- |
| **Architecture** | Feature boundaries, thin routes/screens, state ownership, separation of presentation from data/native adapters, compatible API contracts and dependency direction. Apply `state-management` where relevant; prefer simplicity over speculative abstraction. |
| **UX** | Native visual hierarchy, navigation, branding consistency, gestures/back behavior, keyboard, safe areas, responsive device layouts, loading/error/empty/offline states and feedback. Distinguish source evidence from visual/device observations. |
| **Accessibility** | Screen-reader names/roles/state, accessible focus order, contrast, touch targets, text scaling and motion preferences; TalkBack/VoiceOver evidence per supported platform, not web-only audits. |
| **Performance** | Startup, navigation responsiveness, rendering/list virtualization, JS/native memory, image/video processing, battery, storage and network costs; distinguish measured results on representative hardware from hypotheses. |
| **Offline** | Required offline workflows, cache vs durable local source of truth, transactions/migrations, interrupted writes, account isolation, sync/outbox/checkpoints, duplicates, conflicts, reconnect and process death where applicable. Local-only apps do not need a sync engine. |
| **Security** | Apply `security-basics` and relevant OWASP MASVS controls: platform secure storage, untrusted client/server authorization, TLS, deep links, least-privilege permissions, local DB/media privacy and backup, session expiry, logout/account switching, no embedded privileged keys or sensitive telemetry. Never claim certification. |
| **Compatibility** | Supported OS/toolchain versions, native module/config-plugin compatibility, dependency lockfiles, development vs distribution builds, platform APIs, permissions, app lifecycle and background constraints; distinguish Expo Go from native binaries only for Expo. |
| **Notifications** | Permission denial, registration/token rotation, account binding, foreground/background/terminated behavior, deep links, duplicate handling, privacy and user preferences; inspect existing evidence only, no test sends. |
| **Testing** | Apply `test-strategy` and `quality-gates` to unit, component, integration, migration, regression and device E2E coverage; fresh install, upgrade, interrupted lifecycle, offline and denied permissions. Use platform-appropriate tools and present real results separately. |
| **Observability** | Actionable crash/error signals, release/build identity, redaction, failure context and recovery; `sentry-observability` when applicable without requiring a vendor or reading live telemetry. |
| **Delivery** | Reproducible build profiles, app version/build numbers, protected signing/secrets, CI gates, candidate installation/upgrade evidence, appropriate internal/store channels, backend/data compatibility, runtime/OTA compatibility and fix-forward recovery. Apply `release-operations`; no release action. |

## Required output

- Scope, detected stack and platform support, inspection evidence and limitations.
- Capability usage report (used, first-party fallback, not applicable).
- Per-area 1–10 scores where sufficiently evidenced: 1–3 critical gaps, 4–6 significant gaps, 7–8 adequate with improvements, 9–10 strong observed evidence. Mark inapplicable areas N/A and unassessed applicable areas NOT ASSESSED with reasons. Never invent metrics or treat missing evidence as passing. If enough evidence exists, report arithmetic mean of scored areas (one decimal), coverage and confidence; otherwise withhold overall score. Never average away a critical blocker.
- Findings by severity and impact, exact file/line or artifact evidence, consequence, proposed correction and confidence; separate defects from hypotheses/preferences.
- Prioritized improvement plan, acceptance criteria, suggested verification and risks. Separate compatibility, security, data-loss and release blockers from scores.
- Verification matrix per supported platform: source review, lint/type/compile, unit/component/integration, native build, emulator and physical-device checks, signed candidate installation/upgrade and distribution. Mark unverified/unavailable explicitly; do not claim CI or JS checks demonstrate native execution.
- Next action: suggest mobile refinement or start-work for approved fixes; do not implement findings.
