# Epic Template

Use for a larger outcome that can be delivered through related stories.

```markdown
# [Epic title]

## Description
[Problem, objective and business or engineering value.]

## Scope
- In scope: [Capabilities]
- Out of scope: [Boundaries]

## Acceptance Criteria

Scenario: [Expected epic outcome]
  Given [Context]
  When [Capability is used or delivered]
  Then [Observable outcome]

## User Stories
- [Story title or existing work item link]

## Dependencies (optional)
[Relevant dependencies, if any.]
```

Example acceptance criterion (illustrative):

```gherkin
Scenario: Complete contributor onboarding
  Given a new contributor has the documented prerequisites
  When they follow the setup instructions
  Then they can run the project's verification checks successfully
```
