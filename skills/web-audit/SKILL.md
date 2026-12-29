---
name: web-audit
description: "Read-only audit of an existing website for design, UX, accessibility, SEO, performance, content and conversion with evidence and prioritized recommendations."
argument-hint: "Website, local repository or page; optional --focus seo, design, ux, accessibility, performance, content or conversion; --first-party-only"
user-invocable: true
---
# Audit Web

Apply the `workflow-contracts` skill and the `community-capabilities` skill. This is an assessment of an existing website, not an implementation workflow.

## Scope and evidence

Accept a target page, route, URL or existing repository; establish the audience, site purpose, public/private boundaries, stack, language variants and checks available. If no existing website is present, report that and suggest the creation workflow. Default to all applicable capabilities; `--focus <area>` limits the report to seo, design, ux, accessibility, performance, content or conversion. Reject unsupported focus values with the supported choices. Respect `--first-party-only`. Inspect local source and rendered pages where available; use network or authenticated resources only with authorization. Never submit real forms or modify live data. No file edits, installations, commits, PRs or deployments; avoid checks with side effects unless separately authorized.

## First-party baseline

Use the `ui-polish` skill for design, responsive behavior and UX. Assess the selected applicable areas even when no external skills are available:

- Design/UX: identifiable visual hierarchy, brand, consistent components, task flows, navigation, responsive layouts, useful feedback; flag generic patterns only when they impair identity or usability.
- Accessibility: semantic markup, labels, focus and keyboard flow, contrast, text resizing, reduced motion, error states. Distinguish manual checks and automated tests; do not certify conformance from static review alone.
- SEO: public route metadata, titles, headings, canonical and redirect behavior, sitemap, robots and indexing directives, structured data, internal links, locale alternates and geographically relevant content when applicable. Validate against observed responses where possible; never invent rankings, crawl data or index status.
- Performance: assets, image sizing, fonts, hydration and request costs; measure where tools and authorization permit. Distinguish measured Core Web Vitals from static hypotheses; no fabricated metrics.
- Content and conversion: accurate messaging, relevant calls to action, consistent translations, trust signals and form friction. Do not invent reviews, claims, conversions or analytics.
- Stack: respect detected architecture; report actionable framework-specific risks only when evidence supports them.

## Required output

- Scope, stack, evidence and limitations.
- Capability usage report (used, first-party fallback, not applicable).
- Overall and per-applicable-area scores from 1 to 10 with rationale and confidence. Mark unassessed areas N/A; do not manufacture scores from missing evidence.
- Findings with severity, exact path/route or rendered evidence, user/business impact and one proposed correction.
- Prioritized improvement plan with effort, acceptance criteria and verification steps. Separate confirmed failures from hypotheses.
- Verification status and next action: suggest the supported start-work entry point for approved implementation; do not apply findings in this workflow.
