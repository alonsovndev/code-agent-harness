---
description: "Explore and refine an idea or requirement without implementation"
name: "Refine Idea"
argument-hint: "Idea, problem or requirement; optional --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `idea-refinement` skill as the source of truth. Pass all requirements and options. Read-only for the invocation. Clarify only decision-changing unknowns, challenge assumptions and propose a scoped outcome without writing files. Apply the shared capability resolver; do not automatically advance to solution design or implementation.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
