---
description: "Plan and build a new website from scratch after explicit approval"
name: "Create Web"
argument-hint: "Website brief or target; optional --plan or --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `web-creation` skill as the source of truth. Pass the entire request and options. Inspect the destination and stop if the scope would overwrite an existing site. Present the plan and wait for explicit approval before writing or installing anything; --plan is planning-only. Apply the shared capability resolver and report evidence and limitations.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
