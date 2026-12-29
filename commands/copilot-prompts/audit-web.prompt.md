---
description: "Audit an existing website for SEO, UX, accessibility, design and performance without editing"
name: "Audit Web"
argument-hint: "Website or page, optional --focus area or --first-party-only"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `web-audit` skill as the source of truth. Pass the target and focus options. The workflow is always read-only; use the shared capability resolver and provide evidence-based findings, scores, prioritized recommendations and verification limits. Suggest start-work for approved fixes.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.

Arguments: $ARGUMENTS
