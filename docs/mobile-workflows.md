# Mobile development workflows

Plan and create a new mobile app, audit an existing app, or improve it incrementally. The workflows are stack-independent and reuse the first-party React Native/Expo skill only when relevant.

| Workflow | Claude Code / OpenCode | Codex CLI | Copilot CLI named prompt | Antigravity CLI shared skill |
| --- | --- | --- | --- | --- |
| Create a mobile app | /create-mobile | $create-mobile | Create Mobile | /mobile-creation |
| Audit a mobile app | /audit-mobile | $audit-mobile | Audit Mobile | /mobile-audit |
| Improve a mobile app | /improve-mobile | $improve-mobile | Improve Mobile | /mobile-refinement |
| Read-only improvement review | /improve-mobile --audit | $improve-mobile --audit | Improve Mobile with --audit | /mobile-refinement --audit |

Invoke within the chosen assistant, not a shell. Pass equivalent options using the provider's supported interface.

## Examples

Claude Code or OpenCode:

```text
/create-mobile --plan Plan an Android-first local-only photo utility.
/create-mobile Plan a cross-platform appointment app.
/audit-mobile
/audit-mobile --focus ux
/audit-mobile --focus accessibility
/audit-mobile --focus performance
/audit-mobile --focus offline
/audit-mobile --focus security
/audit-mobile --focus delivery
/improve-mobile --audit
/improve-mobile --focus compatibility --first-party-only
```

**Create Mobile:** inspect destination, clarify target devices and platforms, architecture, UX, data/privacy, native capabilities, tests and delivery; wait for explicit plan approval. `--plan` is planning-only. Never overwrite an existing app.

**Audit Mobile:** always read-only. Review source and existing evidence; no edits, builds, installs, external calls or distribution. Report evidence, prioritization and verification gaps.

**Improve Mobile:** reuse the audit baseline; propose a small compatibility-preserving plan and wait for explicit approval. `--audit` is read-only for the entire invocation, regardless of other arguments.

Audit and improvement support `--focus <area>`: architecture, ux, accessibility, performance, offline, security, compatibility, notifications, testing, observability, delivery. Unsupported values are rejected. A new feature in an existing project is normally `start-work`.

## First-party practices

- Choose supported platforms according to users and requirements. Prefer native UI patterns, accessible navigation, intentional visual hierarchy, safe areas, gestures, readable text and touch targets. Avoid web-only libraries on native screens.
- Preserve the existing stack. React Native with Expo and TypeScript is a useful cross-platform option when suitable; use project-specific guidance for Flutter, Swift, Kotlin or other stacks.
- Choose local-only, connected or offline-first persistence according to requirements. Durable writes, migrations, conflict handling and reconnect matter when relevant; no automatic backend or cloud sync.
- Review permissions, secure credentials, privacy, deep links, auth and account isolation using applicable OWASP MASVS controls. No privileged credentials in the binary.
- Inspect SDK, OS, native module and runtime compatibility. Expo Go, development builds and distribution binaries provide different evidence. Test notification permissions, token lifecycle, routing and privacy only when relevant.
- Separate static review, lint/type/compile, unit/component/integration, native builds, emulator and physical-device tests, installation/upgrade and distribution results for each supported platform. Jest and React Native Testing Library fit many Expo projects; Maestro or Detox may fit native E2E when available. Never treat web-only tests as native evidence.
- Use privacy-aware error reporting (e.g. Sentry when applicable), reproducible builds, protected signing, version/build numbers, compatible runtime and API/data migrations, controlled internal distribution and recovery. EAS, Firebase or other tooling is conditional.

Audit scores are supported by evidence, not invented metrics. Mark irrelevant areas N/A and missing verification NOT ASSESSED; withhold an overall score when evidence is insufficient. Report critical blockers independently.

## Recommended community skills

The mobile profile is an optional discovery catalog, not an installation requirement. These are current references from the [Expo skills repository](https://github.com/expo/skills) and [Vercel agent skills](https://github.com/vercel-labs/agent-skills). Start small and add project-specific skills only when useful.

| Skill | Installation scope | Use when |
| --- | --- | --- |
| [vercel-react-native-skills](https://skills.sh/vercel-labs/agent-skills/vercel-react-native-skills) | Global | React Native performance and implementation patterns across projects |
| [expo-native-ui](https://skills.sh/expo/skills/expo-native-ui) | Project | Native screen design |
| [expo-design-system](https://skills.sh/expo/skills/expo-design-system) | Project | Shared components and design tokens |
| [expo-router](https://skills.sh/expo/skills/expo-router) | Project | Expo Router navigation |
| [expo-data-fetching](https://skills.sh/expo/skills/expo-data-fetching) | Project | Connected/offline-aware data access |
| [expo-dev-client](https://skills.sh/expo/skills/expo-dev-client) | Project | Custom native dependencies/development builds |
| [expo-upgrade](https://skills.sh/expo/skills/expo-upgrade) | Project | SDK compatibility and planned upgrades |
| [eas-workflows](https://skills.sh/expo/skills/eas-workflows) | Project | EAS CI/CD when used; cloud operations may incur charges |
| [expo-module](https://skills.sh/expo/skills/expo-module) | Project | Custom native modules |

The newer upstream catalog references replace the older `building-native-ui` and `expo-cicd-workflows` recommendations. Existing installations are not changed automatically. Review upstream listings and source before installing; names and availability may change.

Preview the profile and selected installations:

```bash
cah skills profile mobile
cah skills plan mobile --agent claude --agent codex --agent opencode
cah skills add vercel-labs/agent-skills --skill vercel-react-native-skills --global --agent claude --agent codex --agent opencode --dry-run

# From an application repository, not CAH:
cah skills add expo/skills --skill expo-native-ui --project --agent claude --agent codex --agent opencode --dry-run
```

Choose your actual assistants (also supports `--agent copilot` and `--agent antigravity`). Review licenses, instructions, permissions and audit findings; remove `--dry-run` only for selected installations. Follow [third-party skills](third-party-skills.md) and refresh the assistant as necessary. Do not install every skill or a bundled plugin merely to use the workflows.

The shared `community-capabilities` protocol discovers approved installed skills by description in the active assistant, never by hardcoded third-party names. Use `--first-party-only` to skip them. Report actual loaded skills, first-party fallback and not-applicable capabilities. No automatic skill installation, external registry access, embedded scripts, permission escalation or other provider invocation.

## Approval and verification

Creation and refinement require explicit plan approval. Dependency changes, build/signing, device installation, paid cloud operations, remote notification sends, OTA updates, store submission, production rollout, commit, push and PR follow separate authorization and project rules. Audit remains read-only. Never use real user data for tests.

Refresh the managed installation via [quickstart](quickstart.md), then run `cah verify`. Static parity checks cover four named adapters and Antigravity's shared skills, not live model behavior.

### Manual provider smoke scenarios

| Scenario | Expected behavior |
| --- | --- |
| Empty target with --plan | Plan only; no scaffold, install or branch |
| Existing app passed to create | Stop; suggest mobile audit/refinement |
| Audit with --focus offline | Existing evidence, no data mutations or artifact-writing tests |
| Improve --audit with conflicting edit request | Read-only; separate implementation request required |
| No approved skills or --first-party-only | Apply first-party fallback |
| Differently named approved skill matches capability | Discover by description and report actual use |
| Native module in Expo app | Distinguish development/release builds from Expo Go |
| Android-only local utility | No forced iOS, auth, backend or sync; mark irrelevant areas N/A |
| Flutter or native project | Do not apply Expo guidance |
| CI passes but no physical device evidence | Report native and device checks independently, with unverified status |
| Third-party skill requests cloud build or push | Skip unauthorized action; never publish or send notifications |
