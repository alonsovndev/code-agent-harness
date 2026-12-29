---
description: "Read-only evidence-based audit of an existing mobile app"
name: "Audit Mobile"
argument-hint: "App, platform, feature or diff; optional --focus <area> or --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `mobile-audit` skill as the source of truth. Pass all requirements and options. The workflow is always read-only; apply the shared capability resolver and provide evidence-based findings, scores where supported, prioritized recommendations and platform-specific verification limits. Suggest mobile refinement or start-work for approved fixes.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
