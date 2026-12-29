---
name: ui-polish
description: "Review usability and consistency of an existing interface, including screen layout, interactive states, small-screen behavior, and accessibility."
argument-hint: "Page or component to inspect, target devices, and any known usability concern."
user-invocable: true
---
# Interface Quality Review

When the user directly invokes this entry point for design review (including the original Antigravity equivalent), use the shared `ui-refinement` skill in forced --audit mode and preserve legacy review options. When another workflow loads this skill as its supporting checklist, apply the checklist below directly; do not re-enter the refinement workflow.

Use this first-party checklist when evaluating an interface already present in a project. Read the project's specifications and component code first. Make recommendations based on user tasks and observable behavior rather than personal styling preferences.

## Establish context

- Identify the intended audience, key task, and primary action.
- Review existing components, design tokens, and navigation patterns.
- Compare against approved screen references when available.
- State what could not be inspected or executed.

## Explore realistic scenarios

Check a normal workflow and at least one difficult state: an empty result, a validation error, long content, slow response, or interrupted action.

- Comprehension: Can users find the next action?
- Consistency: Do similar controls behave consistently across screens?
- Legibility: Are labels, messages, and action priorities distinguishable?
- Navigation: Can someone reach all essential controls with a keyboard?
- Adaptability: Does the task work with increased text size and narrow layouts?
- Feedback: Can people understand loading, error, disabled, and success states without relying only on color?

## Boundaries

Prefer the project's existing UI components. Correct usability defects before adjusting nonfunctional decoration. Preserve business logic and public APIs during a review. Do not add dependencies for purely cosmetic changes.

For transitions and interactions, inspect rapid repeated input, interruptions, and reduced-motion preferences. Ensure that essential information does not require hover.

## Report

For each issue give the observable symptom, affected screen or file, user impact, and one verifiable correction. Label an issue blocking only when it prevents an important user task; otherwise call it an improvement. For implementation requests, apply the smallest practical changes and run the repository's UI checks.
