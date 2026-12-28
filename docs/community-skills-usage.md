# Using community skills with Code Agent Harness

Use CAH for engineering standards, planning, verification and delivery. Independently installed community skills can add specialist guidance to a particular task. They are optional, not part of the first-party payload, and do not override repository instructions or approval boundaries.

This guide uses a public service website as an example, but the prompts can be adapted to any project. For installation details, supported agents and ownership boundaries, see [Third-party skills](third-party-skills.md).

## Choose and install what you need

Upgrade CAH first. Review the upstream `skills` CLI and each selected skill's current source, license, scripts, permissions and audit results before installation. Neither a catalog listing nor a dry-run is a security or licensing approval.

| Skill | Use it for | Upstream reference |
| --- | --- | --- |
| Impeccable | Visual design, typography and brand consistency | [impeccable](https://skills.sh/pbakaus/impeccable/impeccable) |
| Web Design Guidelines | Usability and responsive UI review | [web-design-guidelines](https://skills.sh/vercel-labs/agent-skills/web-design-guidelines) |
| Accessibility | Accessible navigation, forms and content | [accessibility](https://skills.sh/addyosmani/web-quality-skills/accessibility) |
| SEO Audit | Search discoverability and technical SEO | [seo-audit](https://skills.sh/coreyhaines31/marketingskills/seo-audit) |
| Copywriting | Clear, accurate marketing messaging | [copywriting](https://skills.sh/coreyhaines31/marketingskills/copywriting) |
| Page CRO | Lead generation and page conversion review | [page-cro](https://skills.sh/coreyhaines31/marketingskills/page-cro) |

Some examples are additional upstream references, not entries in the built-in catalog. Check current availability before installing; external names and behavior can change.

```bash
cah skills catalog
cah skills profiles
cah skills plan frontend --agent claude --agent codex --agent opencode
```

The plan prints commands only. Skip irrelevant recommendations (for example, React guidance on an Astro-only site). To reuse reviewed skills across projects, install the upstream CLI separately if needed, preview the operation, and then run only the selected commands.

```bash
npm install --global skills
cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex --agent opencode --dry-run
```

After reviewing the selected sources and previewing each command with `--dry-run`, example global installations are:

```bash
cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex --agent opencode
cah skills add vercel-labs/agent-skills --skill web-design-guidelines --global --agent claude --agent codex --agent opencode
cah skills add addyosmani/web-quality-skills --skill accessibility --global --agent claude --agent codex --agent opencode
cah skills add coreyhaines31/marketingskills --skill seo-audit --global --agent claude --agent codex --agent opencode
cah skills add coreyhaines31/marketingskills --skill copywriting --global --agent claude --agent codex --agent opencode
cah skills add coreyhaines31/marketingskills --skill page-cro --global --agent claude --agent codex --agent opencode
```

These commands explicitly override project-scope defaults for reuse. For a project-scoped installation, enter the application checkout (not the CAH checkout) and replace `--global` with `--project`. Review local changes before committing; do not redistribute third-party implementations without permission. Global installations are per machine/user and should remain outside the CAH checkout.

```bash
cah skills list --global
cah skills check
cah doctor
cah verify
```

Restart your assistant and confirm the skills appear in its own discovery interface. CAH diagnostics check the harness; they do not prove that a third-party skill loaded or is safe.

## Invoke the skills inside your assistant

Launch your preferred assistant from the application repository. A portable request is: "Use the installed impeccable skill to review the current homepage." Ask the assistant to confirm it can find the named skill, and do not assume it was loaded if it cannot confirm.

| Assistant | CAH planning entry point |
| --- | --- |
| Claude Code / OpenCode | `/start-work --plan` |
| Codex CLI | `$start-work --plan` |
| Copilot CLI | Select the corresponding named start-work prompt |
| Antigravity CLI | Request the related first-party planning guidance by name |

For community skills, use the assistant's supported discovery and invocation mechanism or explicitly request the installed skill by name. Shortcut availability varies by provider and version. See the [harness matrix](harness-matrix.md).

## Focused prompts

Use one specialist for a focused task; combine only the relevant skills for larger audits. The following are original example requests, not copies of third-party skill instructions.

### Impeccable — design

> Use the installed impeccable skill to evaluate this website's visual design. Preserve its brand, typography and existing design tokens. Prioritize hierarchy, consistent spacing and responsive behavior. Avoid decorative clutter and generic layouts. Report evidence and proposed improvements before editing.

### Web Design Guidelines — interface review

> Use the installed web-design-guidelines skill to review navigation, interaction states, layout, typography and responsive behavior. Identify affected pages and components, classify findings by severity, and propose improvements without changing code.

### Accessibility — inclusive experiences

> Use the installed accessibility skill to assess WCAG 2.2 AA issues. Review keyboard navigation, focus, contrast, semantic HTML, accessible names and forms. Distinguish automated findings from checks that need manual testing. Report evidence and suggested fixes; do not claim conformance from an automated scan alone.

### SEO Audit — public pages

> Use the installed seo-audit skill to review metadata, canonical URLs, redirects, sitemap, robots directives, structured data, localization and performance for the public website. Separate observed problems from recommendations. Do not invent traffic, ranking or indexing data.

### Copywriting — clear messaging

> Use the installed copywriting skill to improve the site's service descriptions and calls to action. Keep the existing brand voice, verified facts and language variants consistent. Avoid unsupported claims, fabricated testimonials and generic marketing language. Suggest copy for review before replacing existing text.

### Page CRO — conversion

> Use the installed page-cro skill to assess the path from landing page to a qualified inquiry or booking. Review value propositions, trust signals, calls to action and form friction. Rank improvements by likely impact and effort; label hypotheses and avoid unsupported conversion estimates.

## Combine skills with the CAH workflow

1. Plan with the appropriate start-work entry point and request only applicable external skills.
2. Ask for findings with evidence, severity, affected files and a prioritized backlog. Require explicit approval before implementation.
3. Implement an approved phase on a dedicated branch, following the project's architecture and rules.
4. Verify with the appropriate CAH verify-changes entry point and the repository's actual tests, accessibility checks and browser checks where applicable.
5. Review the change and create a PR only under the normal CAH approval boundaries. External skill advice never grants extra permissions.

Example planning request for Claude Code or OpenCode (replace the entry point with the Codex equivalent when using Codex):

```text
/start-work --plan

Audit this public-facing website using the installed impeccable,
web-design-guidelines, accessibility, seo-audit, copywriting and
page-cro skills only where relevant.

Preserve the existing stack, brand identity, language variants and
repository conventions. Avoid unnecessary dependencies. Follow AGENTS.md.

Return:
- An overall and per-area score from 1 to 10, with criteria and limitations.
- Observed findings with severity, evidence and affected files.
- A prioritized backlog with estimated effort and phased implementation.
- Acceptance criteria and verification steps.

Identify unavailable skills or missing data. Make no application changes,
commits or PRs until I approve the plan.
```

For an internal dashboard, SEO and conversion guidance may not be relevant. For public-facing service sites, landing pages and portfolios, the full selection may be useful. Mobile-native apps need their own appropriate skills; do not assume web-specific checks apply.

## Maintain external skills independently

```bash
cah skills list --global
cah skills check
cah skills update impeccable --global --dry-run
```

After reviewing upstream changes and applicable licenses, optionally run:

```bash
cah skills update impeccable --global
```

Repeat for other selected skills as needed. The check command reports update availability, not security. CAH installation, update and uninstall do not automatically install, update or remove community skills. Keep external skill files out of the first-party source tree.
