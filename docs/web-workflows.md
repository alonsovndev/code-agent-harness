# Website and UI workflows

Three supported workflows cover greenfield websites, existing website audits, and improvements to an existing UI. For read-only UI reviews, use improve-ui --audit.

| Workflow | Claude Code / OpenCode | Codex CLI | Copilot CLI named prompt | Antigravity CLI shared skill |
| --- | --- | --- | --- | --- |
| Create a site | /create-web | $create-web | Create Web | /web-creation |
| Audit a site | /audit-web | $audit-web | Audit Web | /web-audit |
| Improve existing UI | /improve-ui | $improve-ui | Improve UI | /ui-refinement |
| Read-only UI review | /improve-ui --audit | $improve-ui --audit | Improve UI with --audit | /ui-refinement --audit |

Antigravity uses the shared first-party skill names rather than separate command adapters. On other providers the named commands are installed using the existing CAH configuration mechanism. Invoke inside the relevant assistant, not a shell. Native skill discovery and invocation depend on the assistant version; no background provider orchestration is introduced.

## Examples

Claude Code or OpenCode:

```text
/create-web Build a bilingual consulting website from scratch.
/create-web --plan Plan a public portfolio.
/audit-web
/audit-web --focus seo
/audit-web --focus performance
/audit-web --focus conversion
/improve-ui --audit
/improve-ui --focus accessibility
/improve-ui
```

For Codex, substitute the dollar-prefixed skill entry point. For Copilot, select the named prompt and supply the options in its request. For Antigravity, use the shared skill from the table and pass the same intent/options.

- **Create Web:** assess the target, define brand, architecture, page structure and verification; wait for explicit plan approval before scaffolding. Never overwrite an existing site.
- **Audit Web:** read-only assessment covering design, UX, accessibility, technical/on-page/local SEO where applicable, performance, content and conversion. Report evidence, scores, prioritized fixes and follow-up implementation using start-work.
- **Improve UI:** use one shared workflow for review and implementation. Default to audit and plan, then wait for approval; --audit stops without edits. Preserve functionality and the existing stack. No unrelated redesign.
- **Migration:** review-design has been removed. Use improve-ui --audit (with --focus animation or --focus responsive where relevant). To inspect a whole page, specify that page as the target. The ui-polish checklist remains supporting guidance, not a separate named workflow.

## Optional skills and fallback

The shared community-capabilities first-party skill asks the current assistant to discover its locally available skills and select relevant, approved guidance by description and capability: design, UX, accessibility, SEO, performance, content, conversion and stack. It does not depend on particular community skill names, so replacing a skill requires no command change.

If skill discovery or loading is unsupported, an approved skill is unavailable, or the user requests --first-party-only, use the first-party checks. Include a capability usage report showing actual loaded guidance, fallback or not applicable. Installation is not an approval or a security audit. The workflow never installs, updates or removes external skills, launches another assistant, or grants additional permissions. Avoid embedded scripts and network calls without separate authorization.

Review and install optional external skills separately; see [Third-party skills](third-party-skills.md). The built-in catalog is advisory, not a runtime dependency.

## Verify and update

Use the repository's actual quality gates and inspect rendered evidence when available. For an existing site, distinguish static SEO findings from measured indexing, traffic and Core Web Vitals; never invent metrics. For new work, keep user approval, branch and verification requirements intact. No automatic push, PR, or deployment.

After upgrading CAH through your existing installation channel, refresh its managed configuration as documented in the [quickstart](quickstart.md) and run `cah verify`. Managed copies of the retired command are removed on refresh (including Codex on Windows); user-owned skills are preserved. Restart assistants that require it. Static parity is tested across the four named command adapters and Antigravity's shared skill entry points, not through live model execution.

### Manual provider smoke scenarios

Run these in a disposable application workspace after updating each assistant. These are not automated model tests.

| Scenario | Expected behavior |
| --- | --- |
| No community skills available | All three workflows remain usable; report first-party fallback. |
| Approved replacement design skill with a different name | Select by matching capability and report the actual loaded skill. |
| Skill is merely listed but cannot be loaded | Do not claim it was used; fall back. |
| Unapproved skill asks to run an external script | Skip the skill; no script or network call. |
| New website, no approved plan | Present scope and wait; no scaffolding or edits. |
| Existing site, audit-web --focus seo | SEO evidence and proposed fixes only; no source changes. |
| improve-ui --audit | Findings and plan only, including if conflicting write options are supplied. |
| Existing non-React site, improve-ui | Keep existing stack and use applicable guidance only. |
