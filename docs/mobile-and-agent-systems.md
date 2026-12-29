# Mobile and Agent Systems Specializations

Code Agent Harness provides **optional** stack-focused guidance. Neither specialization is globally enabled for unrelated projects. Route only after the target repository and its actual runtime are identified.

| Work observed in target repository | Domain agent | First-party skill | Typical independent verification |
|---|---|---|---|
| React Native app, Expo, Android/iOS behavior, mobile persistence | `react-native` | `react-native-expo` | `test-engineer` for tests; `security-reviewer` for auth or sensitive storage; `release-engineer` for distribution |
| MCP servers/clients, agent orchestrators, per-project worker jobs, tool permissions | `agent-systems` | `agent-systems-design` | `security-reviewer` for trust boundaries; `test-engineer` for denied paths and retries |

## Mobile checklist

Inspect the app's actual navigation, native dependencies, build workflow and runtime versions before selecting commands or packages. For mobile UI changes, check safe areas, gesture navigation, keyboard, accessibility, and real-device behavior. For offline features, identify local write durability, sync and conflict policy; test reconnect and interrupted operations. Keep separate evidence for lint, tests, Android/iOS builds, installation and device-level verification.

## Agent-system checklist

Identify project/worktree boundaries and validate per-project path policies in a sandbox or tool boundary. Document tool input schemas, side effects, human approval, timeouts, idempotency, cancellation, cost limits and redacted audit evidence. Check injection handling when issue bodies, PR descriptions, Telegram messages or tool output enter the task context. Do not claim model instructions alone enforce security.

## Example handoffs

### React Native UI regression

```text
Task: Fix the agenda bottom-tab overlap on Android, preserving existing navigation.
Context: Actual React Native repository, relevant navigation and screen files.
Constraints: Existing dependencies; no APK publishing or production push.
Primary: react-native + react-native-expo.
Verification: test-engineer assesses regression tests; real-device verification marked NOT RUN until performed.
```

### MCP workflow for multiple projects

```text
Task: Plan a project-scoped "open PR" tool workflow for an orchestrated agent.
Context: Existing coordinator, MCP tool contracts, worker sandbox and GitHub permissions.
Constraints: No live push or ticket mutation without separate human approval.
Primary: agent-systems + agent-systems-design.
Verification: security-reviewer checks project isolation and prompt injection; test-engineer checks denied calls and retries.
```

Use `orchestration/router.md` and `orchestration/handoff-contract.md` for the canonical generic delegation contract. These are guidance samples, not executable remote workflows.

For greenfield planning, read-only audits and approved improvements, use the consolidated [mobile workflows](mobile-workflows.md). The React Native specialist remains a supporting option for stack-specific work.
