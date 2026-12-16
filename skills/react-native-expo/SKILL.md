---
name: react-native-expo
description: "Use for React Native and Expo mobile feature work, navigation, native-module compatibility, accessibility, offline-first state, local persistence, sync, Android/iOS testing, and build readiness."
argument-hint: "Describe the mobile feature, platform targets, Expo or bare workflow, existing state/navigation/storage libraries, and expected verification."
user-invocable: true
---

# React Native and Expo

Apply this skill **only** when the target project actually uses React Native. Expo-specific steps apply only to projects that use Expo. Do not impose a global mobile architecture on unrelated repositories.

## Establish project facts

1. Inspect `package.json`, lockfile, `app.json`/`app.config.*` if present, `android/` and `ios/` when present, navigation, tests and CI. Record Expo managed/development-build/prebuild/bare workflow from observed files.
2. Identify React Native/Expo versions from dependencies instead of copying version-specific commands from memory. Check the project's documented commands and toolchain; avoid unapproved upgrades or installs.
3. Confirm platform support and concrete functional requirements. Do not assume that a demo in Expo Go proves native module compatibility in a development or distribution build.

## Design and implementation

- Follow the project's navigation framework. Use typed parameters, predictable screen lifecycle, and stable component boundaries; avoid unnecessary shared abstractions.
- Keep rendering separate from data access and persistence as needed for testability. Preserve the existing state manager (Redux, context, or equivalent).
- Handle safe areas, Android system navigation, keyboard avoidance, interactive hit targets, dynamic font sizes, and accessible labels. Verify modal/tab layouts on device-sized screens.
- Handle permission denial, background/foreground transitions, interrupted requests, low memory, and app restarts where the feature requires it.
- For offline-first behavior, document the local source of truth, durable writes, pending operations, sync checkpoints, conflict policy, and duplicate prevention.
- Distinguish client-side config from secrets. Never embed privileged API credentials in an app package. Secure tokens with the project's supported secure storage; confirm session expiration and logout behavior.
- Do not assume SQLite, Supabase, Firebase, notifications, camera, or background sync are available or needed. Use the existing stack and add dependencies only with approval.

## Test and delivery checks

- Test behavior at the cheapest useful level: component, hooks, reducer/state, persistence, API contract, or real-device scenario as appropriate.
- Test both offline and online paths if sync is relevant: reconnect, retry, conflict, duplicate submission, interrupted upload, and persisted state after restart.
- Report platform-specific verification honestly: typecheck, lint, unit tests, Android build, iOS build, simulator, and physical-device execution are **different** checks.
- An APK/IPA build, installation, signing, store submission, and production rollout are separate user-approved operations.
- Use `test-strategy`, `quality-gates`, `secure-code-generation`, and `release-operations` when triggered.

## Expected result

Give affected files/changes, preserved conventions, tests actually run, platform-specific blockers, and a small practical follow-up. No claim of successful device testing or release without evidence.
