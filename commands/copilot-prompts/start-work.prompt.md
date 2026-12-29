---
description: "Start work with proportional planning and explicit implementation and commit boundaries"
name: "Start Work"
argument-hint: "Task or ticket; optional --plan, --commit or --no-commit"
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules and its **work-completion** output contract. Preserve this workflow's explicit approvals and provider-specific syntax. No cross-provider invocation is implied.

## Intent

Use the `work-execution` skill as the source of truth. Pass all requirements and options. Classify complexity and risk, reuse confirmed requirements and apply the shared small/medium/large planning rules. Medium and large work stop for explicit plan approval. --plan stops after planning. Do not stage or commit unless explicitly requested (including --commit); --no-commit or a prohibition overrides it; never synchronize remotes or push without authorization.

## Required output

Follow the shared work-completion output contract; report complexity, proposal/implementation status, approval, actual verification and next action.

Arguments: $ARGUMENTS
