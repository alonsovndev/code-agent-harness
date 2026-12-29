---
name: web-creation
description: "Plan and build an original website from scratch, using appropriate design, content, accessibility, SEO and performance capabilities with an explicit implementation approval gate."
argument-hint: "Website purpose, audience, brand, requirements and target stack; optional --plan or --first-party-only"
user-invocable: true
---
# Create Web

Apply the `workflow-contracts`, `spec-planning` and `community-capabilities` skills. Use this for a genuine greenfield website or a new independently scoped site; if an existing site would be overwritten, stop and suggest the UI improvement or audit workflow instead.

## Plan before writing

- Inspect the target directory, repository instructions, branch and existing files without editing. Confirm a new site or separate agreed scope; clarify essential missing requirements, conflicting designs or ownership.
- Establish audience, primary tasks, value proposition, pages, locale needs, content, brand, visual direction and accessibility goals. Use provided assets and verified claims; avoid generic template patterns and unnecessary decoration.
- Recommend a stack based on requirements (static or dynamic, content, SEO, integration, deployment constraints); honor explicit preferences. Do not force React, Astro, Tailwind or any other framework.
- Resolve applicable design, UX, accessibility, SEO, performance, content, conversion and stack guidance; use first-party fallback where necessary. Support `--first-party-only`.
- Plan semantic structure, navigation, responsive layouts, accessible controls and forms, metadata and indexing for public pages, privacy-conscious lead capture, asset strategy and quality gates. Do not invent testimonials or promise rankings or business outcomes.
- Present design direction, sitemap, stack rationale, phased scope, acceptance criteria and capability usage. **Stop for explicit approval before writing files, scaffolding, installing dependencies or creating a branch.** With `--plan`, stop after the plan regardless of approval; continue only via a new implementation request.

## Implement after approval

Where a repository exists, follow the `git-repo-flow` skill and repository authorization rules; use the existing start-work workflow where applicable. Build the approved site in the agreed location; do not overwrite unrelated files. Use the `component-design` and `ui-polish` skills as applicable. No automatic third-party skill installation, deployment, push, PR or release. Any dependency installation or network use must respect project/user permissions.

Verify the actual repository lint, type-check, build and relevant test commands, plus responsive layouts, keyboard and form states, public SEO and performance checks where possible. Do not claim tests or browser checks that did not run.

## Required output

Plan or implementation outcome, site scope, design and stack decisions, capability usage, files changed (if any), evidence-backed verification, remaining limitations and next action.
