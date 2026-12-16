# User Story Template

Use for a small, independently valuable increment. For technical work, describe the engineering outcome directly if a user persona is not useful.

```markdown
# [User story title]

## User Story
As a [user or stakeholder],
I want [capability],
so that [benefit].

## Description
[Context and scope.]

## Acceptance Criteria

Scenario: [Expected behavior]
  Given [Context]
  When [Action]
  Then [Observable result]

Scenario: [Relevant failure or edge case, if applicable]
  Given [Context]
  When [Action]
  Then [Observable result]

## Tasks (optional)
- [ ] [Implementation step]

## Dependencies (optional)
[Parent epic or related work, if applicable.]
```

Example acceptance criterion (illustrative):

```gherkin
Scenario: Validate configuration
  Given a valid configuration file
  When the developer runs validation
  Then validation succeeds
  And the configuration file remains unchanged
```
