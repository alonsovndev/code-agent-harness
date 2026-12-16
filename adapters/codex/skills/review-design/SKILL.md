---
name: review-design
description: "Review UI code for visual polish, animation quality, and responsive behavior using the `ui-polish` skill and agent."
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Use this skill when the user invokes `$review-design` or asks for this workflow. Apply any scope, options, and details supplied with the invocation.

Review UI code for visual polish, animation quality, and responsive behavior using the `ui-polish` skill and agent.

## How To Use This Command

- `$review-design` — review the current diff or the component the user points to for visual polish, animation, and responsive behavior together.
- `$review-design --animation` — focus only on motion: timing, easing, purpose, `prefers-reduced-motion`.
- `$review-design --responsive` — focus only on breakpoints, fluid sizing, touch targets, and layout adaptation.
- `$review-design --full` — review the whole page/feature, not just the diff.

## Required Skill

Use the `ui-polish` skill before reviewing. Treat it as the source of truth for:

- Visual hierarchy and polish heuristics.
- Animation property choice, timing/easing table, and `prefers-reduced-motion` handling.
- Responsive breakpoint strategy, fluid sizing, input-method detection, and layout-adaptation patterns.

## Scope

This command reviews visual design, motion, and responsive layout only. Component architecture, hooks correctness, state management, and type safety are out of scope — defer those to the `react-ui` agent (React/Vite/AntD projects) or the `code-review` agent.

## After Reviewing

Report each finding as:

1. Category (visual hierarchy, animation, or responsive).
2. Exact file/component and, where relevant, the specific CSS property or breakpoint.
3. One concrete fix — not a list of alternatives.
4. Severity: **blocking** (breaks mobile usability, ignores `prefers-reduced-motion`, or makes core functionality touch-inaccessible) or **advisory** (polish/consistency issue).

Do not produce an exhaustive inventory unless asked — one finding, one fix.
