# Bug Template

Use for a defect or regression. Describe the observed symptom rather than an unconfirmed root cause.

```markdown
# [Bug title]

## Description
[Issue and user or system impact.]

## Environment
[Version, environment and relevant platform details.]

## Severity
[Critical / High / Medium / Low / TBD]

## Steps to Reproduce
1. [First step]
2. [Next step]

## Expected Behavior
[What should happen.]

## Actual Behavior
[What happens instead.]

## Acceptance Criteria

Scenario: [Reported defect is resolved]
  Given [Reproduction context]
  When [Action that triggered the defect]
  Then [Expected observable behavior]

## Evidence (optional)
[Sanitized error, screenshot, logs or related work item.]
```

Example acceptance criterion (illustrative):

```gherkin
Scenario: Reject a missing required field
  Given a configuration is missing a required field
  When the developer runs validation
  Then validation rejects the configuration
  And identifies the missing field
```

Add regression coverage or document how the fix was verified. Do not include secrets or sensitive data in evidence.
