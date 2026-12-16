---
description: Generate Mermaid diagrams for architecture documentation.
agent: tech-lead
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Usage: Diagram type (flowchart, sequence, c4context, c4container, c4component, er, state, gantt) and embed vs standalone.

Generate, improve, or review Mermaid diagrams using the `mermaid-author` skill as the canonical syntax and rendering standard.

Use `commands/claude/diagram-mermaid.md` only for command usage and save-location guidance. Treat the skill as the source of truth for Mermaid syntax, renderer compatibility, diagram type selection, labels, links, and quality checks.

Arguments: $ARGUMENTS
