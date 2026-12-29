---
name: audit-backend
description: "Read-only evidence-based audit of an existing backend"
---

Use this skill when the user invokes $audit-backend or asks for this workflow.

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `backend-audit` skill as the source of truth. Pass the target and options. The workflow is always read-only; apply the shared capability resolver and provide evidence-based findings, scores where supported, prioritized recommendations and verification limits. Suggest backend refinement or start-work for approved fixes.

## Required output

Follow the shared skill output contract and report the selected capabilities, findings, approval status where applicable, and verification evidence.
