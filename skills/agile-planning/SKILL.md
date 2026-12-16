---
name: agile-planning
description: "Use when creating or refining epics, user stories, bugs and backlogs with BDD acceptance criteria. Keywords: agile, scrum, epic, story, bug, backlog, planning."
argument-hint: "Describe the work item type (epic/story/bug), goal and context."
user-invocable: true
---

# Agile Planning

Create concise, actionable work items using the project's terminology and tracker conventions.

## Choose a template

- [Epic](./assets/epic-template.md): a larger outcome delivered through related stories.
- [User story](./assets/story-template.md): a small increment that delivers user or engineering value.
- [Bug](./assets/bug-template.md): a defect with reproducible or observable behavior.

## Workflow

1. Identify the goal, context and scope. Ask only questions that block meaningful planning.
2. Use the corresponding template. Mark unknowns as `TBD`; omit optional fields that do not apply.
3. Write acceptance criteria in BDD format: Given / When / Then. Use short scenarios for success and relevant failure or edge cases.
4. Link related work and dependencies when relevant. Use relative estimates only if the team requires them; distinguish proposed from agreed estimates.
5. Check that the item is clear, testable and appropriately sized. Flag unresolved blockers instead of declaring it ready.

## BDD acceptance criteria

```gherkin
Scenario: Reject invalid configuration
  Given a configuration is missing a required field
  When the developer runs validation
  Then validation identifies the missing field
  And returns a nonzero exit status
```

Describe observable behavior, not implementation details. Keep epic scenarios at outcome level and story or bug scenarios focused on specific behavior. Separate optional implementation tasks from acceptance criteria.

Draft work items by default. Create or update tracker items only when explicitly requested and authorized. Do not invent IDs, estimates or evidence; sanitize sensitive information and report security vulnerabilities privately.
