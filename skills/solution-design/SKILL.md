---
name: solution-design
description: "Design or review a proposed technical solution, compare options, challenge unnecessary complexity, and recommend the simplest correct approach. Read-only."
argument-hint: "Problem, requirements, target or proposed design; optional --review, --focus simplicity or --first-party-only"
user-invocable: true
---
# Design Solution

Apply `workflow-contracts`, `programming-principles`, `code-generation-style` and `community-capabilities`. This is a read-only decision workflow, not implementation. Use `--review` to critique an existing proposal or design; `--focus simplicity` emphasizes avoidable complexity. Reject other focus values. Respect `--first-party-only`. No file edits, branch, installs, probes, experiments, external-service calls, commits, PRs or deployments; suggest experiments rather than executing them.

## Assess and recommend

- Establish the actual outcome, scope, constraints, current architecture, interfaces, stakeholders and decision uncertainty. Read only relevant local instructions, code, tests, contracts and ADRs. Reuse already confirmed requirements; ask only what changes the recommendation. Clearly separate observed architecture and assumptions from proposals.
- For small reversible choices, offer a direct recommendation with rationale and checks; no forced alternatives, C4 diagrams, formal ADR or full architecture design. For consequential choices, compare feasible alternatives (including reuse, no change or a simpler approach if valid) by correctness, security, compatibility, maintainability, cost, reliability, delivery risk and reversibility. Explain tradeoffs and rejected options; avoid fabricated numbers or benchmarks.
- Select relevant guidance by approved installed capability (architecture, simplicity, requirements, security, reliability, testing, delivery), not fixed external skill names; use first-party baseline. Use the existing tech-lead or relevant specialist only if valuable and authorized. Apply `clean-architecture-ddd`, `design-patterns` or `agent-systems-design` only if the actual problem merits them.
- Prefer existing local patterns, direct functions and feature boundaries. For a new service where suitable, prefer a modular monolith; separate services, queues, Kubernetes, caching, layers, generic interfaces or new dependencies only for a concrete current need. Follow the abstraction decision test in `programming-principles`: show the actual boundary, reuse, variation or testability need. Preserve compatibility and existing conventions; do not remove essential security, resilience, data integrity or verification to simplify.
- Define minimum viable scope, explicitly deferred features and what evidence would justify revisiting the design. Identify real contracts, state/data ownership, failure modes and migration/recovery where relevant. Provide a concise test/validation plan, not unverified claims.
- If uncertainty would materially change the decision, propose a time-boxed spike with question, acceptance criteria, scope and approval needed. Do not create a prototype or make a commitment. For significant decisions offer a proposed ADR inline; diagrams only when requested or genuinely clarifying. No automatic file writes or implementation.

## Required output

Use the `workflow-contracts` **technical-decision** output contract, proportionate to complexity. Include observed context, proposed decision, meaningful alternatives/tradeoffs, complexity avoided or justified, risks/assumptions, validation and next action; report actual capability usage/fallback. Label design decisions Proposed unless accepted by observed evidence. A review should lead with confirmed concerns and evidence, separating hypotheses from findings. Do not treat design approval as permission to implement or release.
