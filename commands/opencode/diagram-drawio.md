---
description: Generate or update a Draw.io diagram for architecture documentation.
agent: tech-lead
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Usage: Action (generate, update, review), file path, and diagram type.

Generate, improve, or review Draw.io diagrams using the `drawio-author` skill as the canonical `.drawio` XML and layout standard.

Use `commands/claude/diagram-drawio.md` only for command usage and save-location guidance. Treat the skill as the source of truth for Draw.io XML, shape styles, labels, layout, links, and quality checks.

Arguments: $ARGUMENTS
