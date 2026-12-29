# Orchestration Router

Routes work to the appropriate domain subagent. Prefer one primary subagent at a time; add quality/contract subagents only when triggers match.

## Primary Domain Routing

| Domain | Trigger | Primary Subagent | Skills to Load |
|---|---|---|---|
| **Frontend UI** | React web components, hooks, state, AntD usage, type safety, accessibility | `react-ui` | `react-vite-antd`, `component-design`, `state-management` |
| **Mobile App** | React Native, Expo/native builds, device UX, offline persistence, sync | `react-native` | `react-native-expo`, `test-strategy`, `state-management` |
| **Python Backend** | FastAPI routes, use cases, domain logic, DI wiring, layer placement | `python-api` | `python-fastapi-ddd`, `clean-architecture-ddd`, `api-design` |
| **Java Backend** | Spring Boot controllers, use cases, DI, persistence boundaries, JVM services | Current assistant; `clean-architecture` for scoped review | `java-spring-boot`, `clean-architecture-ddd`, `api-design` when applicable |
| **Other Backend Services** | Backend work in other stacks or non-HTTP services | Current assistant; `tech-lead` for planning when needed | Project conventions, `programming-principles`, `test-strategy` |
| **Agent Systems** | MCP tool contracts, delegated workers, job state, multi-project routing and sandbox policies | `agent-systems` | `agent-systems-design`, `secure-code-generation`, `quality-gates` |
| **Database** | Schema design, SQL, migrations, indexing, ORM models, repository persistence | `postgresql` | `relational-db-orm`, `database-design` |
| **Infrastructure** | Terraform/OpenTofu modules, providers, state, IAM, CI/CD workflow | `terraform` | `terraform` |
| **Cross-stack Architecture** | Layer boundaries, dependency direction, ports & adapters, DDD aggregates | `clean-architecture` | `clean-architecture-ddd`, `design-patterns` |
| **Visual/UX Review** | Visual hierarchy, animation, responsive behavior, polish | `ui-polish` | `ui-polish`, `component-design` |
| **Requirements** | Backlog, acceptance criteria, user stories, prioritization | Current assistant; `product-ba` when needed | `idea-refinement`, `agile-planning`, `technical-writer` |
| **Architecture Planning** | C4 diagrams, ADRs, technical planning, sequencing, risk analysis | Current assistant; `tech-lead` when needed | `solution-design`, `diagram-author`, `technical-writer` |
| **Prompt Refinement** | Draft or review prompts without executing them | Current assistant; specialist only if independently authorized and useful | `prompt-refinement`, `context-efficiency` |
| **Post-change Review** | General correctness, standards, completeness, and verification evidence | `code-review` | `quality-gates`, `secure-code-generation` |
| **Test Engineering** | Regression reproduction, test gaps, flaky suites, contract/integration test selection | `test-engineer` | `test-strategy`, `quality-gates` |
| **Security Assessment** | Auth, authorization, secrets, untrusted inputs, dependency and agent-tool threats | `security-reviewer` | `secure-code-generation`, `security-basics` |
| **Release Readiness** | Version/tag preflight, deployment sequence, artifacts, health checks, rollback/recovery | `release-engineer` | `release-operations`, `quality-gates`, `github-actions` |
| **Refactor** | Behavior-preserving restructuring, renames, extractions, layer moves | Domain subagent for the touched layer (`clean-architecture` for cross-layer moves) | `programming-principles`, `code-generation-style`, `test-strategy` |
| **Bug Sweep** | Proactive correctness scan of a module/repo, not tied to a diff | `bug-finder` | `test-strategy` (for reproduction context) |
| **Documentation Maintenance** | Docs drifted from code, stale docs, updating docs after code changes | `doc-tracker` | `technical-writer`, `markdown-author` |

## Secondary (Triggered) Routing

| Trigger | Subagent / Skill |
|---|---|
| API request/response surface changes | `api-design` skill + `rest-api` skill |
| Auth, JWT, tokens, permissions, secrets, or trust-boundary changes | `security-reviewer` subagent + `secure-code-generation` skill + `security-basics` skill |
| Unknown regressions, flaky behavior | `test-engineer` subagent + `test-strategy` skill |
| Missing or weak tests for touched code | `test-engineer` subagent + `test-strategy` skill |
| User-controlled input in agent tools, sandbox permissions, or network access | `security-reviewer` subagent + `secure-code-generation` skill |
| Query or hot-path performance concerns | `postgresql` subagent (database) or `quality-gates` skill |
| Redux state, slices, selectors, RTK Query | `redux-logic` skill |
| Mobile offline sync, native permissions, device lifecycle | `react-native` subagent + `react-native-expo` skill; `test-engineer` for verification |
| MCP tools, agent worktree boundaries, project selection, model/tool routing | `agent-systems` subagent + `agent-systems-design` skill; `security-reviewer` when trust boundaries change |
| GitHub Actions workflow changes | `github-actions` skill |
| Production release, hotfix rollout, migration or rollback planning | `release-engineer` subagent + `release-operations` skill |
| Sentry/observability changes | `sentry-observability` skill |

## Routing Rules

1. **Start with scope**: Identify which domain the work touches first.
2. **One primary at a time**: Route to one domain subagent; add others only when findings reveal cross-domain concerns.
3. **Serial over fan-out**: When multiple stages are justified, hand off sequentially; skip unnecessary requirements, architecture or delegation steps for clear low-risk work. Keep required verification and approval boundaries.
4. **Do not over-delegate**: If the main agent can handle it directly with a skill, do so.
5. **Preserve conventions**: Do not impose architecture patterns on projects that don't use them unless explicitly requested. Route `react-native` and `agent-systems` only when the target project actually uses those stacks.
6. **Independent checks are conditional**: Use `test-engineer` to validate weak or missing regression evidence and `security-reviewer` for material security surfaces; don't invoke both on every small edit. A reviewer finding is not a passing automated check.
7. **Honor permissions**: `security-reviewer` and `release-engineer` stay read-only; `test-engineer` edits tests only after an explicit implementation task. No autonomous CI dispatch, credential use, releases or deployments.
8. **Separate release execution**: A readiness report never authorizes merge, tag, workflow dispatch, migration or rollback. Require a new explicit approval for each external action and environment.

## Platform Notes

- **Claude Code**: Subagents are defined in `agents/claude/*.md`. Skills in `skills/`.
- **opencode**: Subagents are defined in `agents/opencode/*.md`. Skills in `skills/`.
- **Copilot CLI**: Agents are defined in `agents/copilot/*.agent.md`, and every agent must also be listed in the Agent Registry in `adapters/copilot/instructions/copilot-instructions.md`. Skills in `skills/`.
- **Antigravity CLI**: Agents are defined in `agents/antigravity/<name>/agent.md`. Skills in `skills/`.
- **Codex CLI**: Agents are defined in `agents/codex/*.toml`. Skills in `skills/`; workflow skills in `adapters/codex/skills/`.

All five platforms share the same skill directory and instructions. Router logic is identical; only the agent file format differs. `scripts/verify.sh` fails if the agent sets diverge.
