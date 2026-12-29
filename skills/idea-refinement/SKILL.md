---
name: idea-refinement
description: "Explore, challenge and clarify a raw idea, feature, problem or requirement before deciding whether to implement it. Read-only."
argument-hint: "Idea, problem, requirement, ticket text or existing proposal; optional --first-party-only"
user-invocable: true
---
# Refine Idea

Apply `workflow-contracts`, `spec-planning` Step 1, `programming-principles` and `community-capabilities`. This is independent discovery, not a development or specification-writing command. Always read-only: no file writes, branch, installation, ticket mutation, external calls, commits, or implementation. Pass unresolved decisions to the user; a recommendation is not authorization.

- Understand the actual problem, affected users, intended outcome and why it matters. Distinguish a requested solution from the underlying need. Inspect existing project instructions and relevant local code/docs when available; ground claims in evidence, not guesses. Do not require a repository for a new idea.
- Scale discovery to uncertainty and risk. For a small, clear problem, a brief recap and recommendation may suffice; no mandatory interview, specialist or document. Reuse confirmed requirements. Ask only decision-changing questions (at most five, fewer where possible); mark unknowns TBD and identify what would invalidate assumptions.
- Explore viable approaches including reuse, a smaller MVP, process/configuration changes or doing nothing when sensible. Compare user value, feasibility, effort/cost drivers, dependencies, risk and reversibility; do not invent estimates, demand speculative infrastructure or force multiple alternatives when only one is viable. Challenge a premise respectfully if evidence suggests a simpler approach.
- Separate must-have outcomes, optional enhancements, non-goals and deferred work. Define observable acceptance criteria, relevant constraints (including security/privacy, accessibility, data integrity, compatibility and operations when applicable), evidence and risks. Recommend proceed, narrow, investigate or defer. Do not claim product demand without evidence.
- Resolve approved installed discovery, requirements, architecture or product guidance by capability, using first-party checks when missing. Support `--first-party-only`. Use the existing product BA specialist only when available, authorized and genuinely useful; no cross-provider invocation. Use `agile-planning` only when a work-item draft is requested, without posting it.

## Required output

As concise as the problem permits: objective, clarified scope/non-goals, assumptions and evidence, relevant options/tradeoffs, recommended direction, acceptance criteria and decision(s) needed. Report actual community capability usage/fallback. If more technical uncertainty remains, suggest solution design; otherwise suggest start-work or no action. Do not automatically advance to either.
