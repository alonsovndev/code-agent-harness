---
name: technical-writer
description: "Draft or review software engineering documentation, including ADRs, system specifications, API and integration guides, runbooks, onboarding, and planning summaries."
argument-hint: "Describe the document, audience, and objective (draft/rewrite/review)."
user-invocable: true
---

# Technical Writing

Create concise documentation that helps readers make decisions, use software, or operate a system.

## Workflow

1. Identify the audience, purpose, scope and required format.
2. Read relevant project files and verified sources. Mark missing facts as `TBD`.
3. Choose the smallest useful structure from the table below.
4. Explain observable behavior and verified procedures. Include examples only when helpful.
5. Check terminology, links, instructions, assumptions and unresolved decisions.

## Suggested structures

| Document | Essential sections |
|---|---|
| ADR | Context, decision, alternatives, consequences |
| System or integration specification | Goal, scope, interfaces, constraints, acceptance criteria |
| API guide | Purpose, authentication, inputs, outputs, errors, example |
| Runbook or onboarding | Prerequisites, steps, verification, failure handling |
| Planning or status summary | Objective, progress, blockers, next actions |

Use existing repository templates when appropriate. Add security, data quality or operational requirements only when relevant.

## Quality rules

- Prefer clear headings, short sentences and project terminology.
- Separate confirmed facts from assumptions. Do not invent owners, dates, SLAs, links or test results.
- Use relative links for repository files. Verify examples and commands where possible.
- Use fictional examples instead of copying another organization's artifacts.
- Do not include confidential information, credentials or unauthorized third-party material.
- Report changed documents, unresolved questions and verification gaps.
