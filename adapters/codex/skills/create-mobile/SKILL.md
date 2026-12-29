---
name: create-mobile
description: "Plan and build a new mobile app after explicit approval"
---

Use this skill when the user invokes $create-mobile or asks for this workflow.

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `mobile-creation` skill as the source of truth. Pass all requirements and options. Inspect the destination and stop if the scope would overwrite an existing mobile app. Present the plan and wait for explicit approval before writing or installing anything; --plan is planning-only. Apply the shared capability resolver and report evidence and limitations.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.
