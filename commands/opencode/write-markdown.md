---
description: Write or improve structured Markdown documentation.
agent: build
---

**Portable workflow contract:** Apply the `workflow-contracts` skill's shared evidence rules; preserve this workflow's existing output structure, explicit approvals, and provider-specific syntax. No cross-provider invocation is implied.

Usage: Action (new, improve, review) and document type (adr, runbook, spec, readme).

Write, improve, or review Markdown documentation using the `markdown-author` skill as the canonical formatting standard.

Use `commands/claude/write-markdown.md` only for command usage examples and document templates. Treat the skill as the source of truth for formatting, links, anchors, inline code, tables, blank lines, trailing spaces, and final newline checks.

Arguments: $ARGUMENTS
