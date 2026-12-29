---
description: "Compare technical options and recommend a proportionate solution"
name: "Design Solution"
argument-hint: "Problem or proposal; optional --review, --focus simplicity or --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `solution-design` skill as the source of truth. Pass all requirements and options. Read-only for the invocation. Assess the actual context, compare meaningful alternatives and avoid unnecessary complexity; report a proposed decision, evidence and tradeoffs. Apply the shared capability resolver. No implementation.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
