---
description: "Review, plan and refine an existing UI on its detected stack"
name: "Improve UI"
argument-hint: "Target page or component; optional --audit, --focus area or --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `ui-refinement` skill as the source of truth. Pass all options. Default to inspect and plan, then wait for explicit approval before implementation. --audit is permanently read-only for the invocation; --focus narrows the assessment. Use the shared capability resolver and retain existing architecture, functionality and brand.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
