# Handoff Contract

Format for delegating work to subagents. Keep handoffs concise and self-contained.

## Handoff Format

```
## Task
{One sentence objective}

## Context
- Feature: {feature name or ticket}
- Files: {paths or patterns to focus on}
- Stack: {language, framework, key libraries}

## Constraints
- {Non-negotiable limits: no new dependencies, preserve API compatibility, etc.}
- {Architecture rules: layer boundaries, dependency direction, etc.}

## Inputs
- {Assumptions, existing patterns to follow, related files to read first}

## Expected Output
- {Exact format: findings list, code changes, diagrams, test files, etc.}

## Done Criteria
- {Measurable finish conditions: all tests pass, no blocking findings, gates green, etc.}
```

## Human switching between coding providers

Switching from Claude Code to Codex (or another coding assistant) is **not** a subagent delegation. Users explicitly launch the alternative tool and provide a context handoff; no automatic cross-provider invocation is permitted. Preserve task objective, acceptance criteria, actual repo/branch/worktree status, applied changes, verification evidence, restrictions, and next safe action. The `workflow-contracts` skill governs output and verification status; see `docs/switching-ai-tools.md` for a copyable handoff template. Never presume another provider can access the previous session or credentials.

## Delegation Rules

1. **One subagent at a time**: Serial handoffs. Wait for results before delegating to the next.
2. **Include context, not repetition**: Reference files and patterns; don't re-explain what the subagent already knows from its own instructions.
3. **Specify output format**: Tell the subagent exactly what format you need (findings, code, tests, diagrams).
4. **Preserve scope**: Don't expand the subagent's task beyond what was requested.
5. **Collect results**: After each handoff, summarize findings and decide whether to proceed, fix, or delegate further.

## Common Handoff Patterns

### Requirements → Architecture → Implementation → Review

```
1. product-ba: "Define acceptance criteria for {feature}"
2. tech-lead (if needed): "Plan architecture for {feature} given {constraints}"
3. clean-architecture (if needed): "Validate layer boundaries for {feature}"
4. Domain subagent (react-ui / python-api / postgresql): "Implement/review {specific files}"
5. test-engineer (when regression/test evidence is weak): "Assess test cases and verify {behavior}"
6. security-reviewer (when auth/trust boundaries/secrets are touched): "Read-only security assessment of {changed scope}"
7. code-review: "Review completed change, specialist findings, and verification evidence"
```

### Bug Fix

```
1. code-review or domain subagent: "Investigate {bug} in {files}"
2. Domain subagent: "Fix {bug} with minimal change"
3. code-review: "Verify fix and check for regressions"
```

### API Change

```
1. api-design skill: "Review/define contract for {endpoint}"
2. Domain subagent: "Implement {endpoint} following contract"
3. postgresql (if data changes): "Review schema/migration for {tables}"
4. test-engineer: "Check API contract and error-path regression coverage"
5. security-reviewer (if auth or trust boundaries change): "Review access controls and input paths"
6. code-review: "Verify contract compliance, risk findings, and completed checks"
```

### Mobile Feature or Regression

```
1. react-native: "Inspect {screen/navigation/storage} in the existing app and implement the requested change"
2. test-engineer (when regression or sync tests are relevant): "Validate {device/offline behavior} and report actual execution evidence"
3. security-reviewer (for mobile auth, secure storage or sensitive permissions): "Review data/credential boundaries"
4. code-review: "Review the patch and platform verification gaps"
```

### MCP Tool or Agent Worker Change

```
1. agent-systems: "Identify tool schemas, permissions, job isolation and side effects for {requested workflow}"
2. security-reviewer (if trust or sandbox boundaries change): "Review injection, credentials, path and network scope"
3. test-engineer: "Check malformed inputs, denied actions, idempotency, retries and cancellation"
4. code-review: "Review changes and verification evidence before PR readiness"
```

Tool-executing permissions and external actions require explicit user approval. A prompt rule does not replace a sandbox policy.

### Release or Hotfix Readiness

```
1. tech-lead (only if architecture/rollout decisions are unresolved): "Document constraints and release tradeoffs"
2. test-engineer (if evidence is missing): "Review regression and smoke-test coverage"
3. security-reviewer (if trust boundaries changed): "Review scoped release security risk"
4. release-engineer: "Assess {commit/tag} against {environment} baseline with the collected evidence"
5. Human release owner: "Approve or reject the proposed release; authorize any execution separately"
```

Readiness is read-only. A GO assessment is not authorization to create tags, deploy, or roll back.

## Platform Compatibility

- **opencode**: Subagents in `agents/opencode/*.md`. Use the `task` tool for delegation.
- **Claude Code**: Subagents in `agents/claude/*.md`. Use Claude's subagent mechanism.
- **Copilot CLI**: Agents in `agents/copilot/*.agent.md`. Use Copilot's agent invocation.
- **Codex CLI**: Custom subagents in `agents/codex/*.toml`; delegate with supported subagent facilities.
- **Antigravity CLI**: Agents in `agents/antigravity/<name>/agent.md`; read-only behavior is documented but not platform-enforced for review agents.

The handoff format is platform-agnostic. Invocation and permission enforcement vary by platform.
