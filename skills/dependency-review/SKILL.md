---
name: dependency-review
description: "Use for read-only dependency health audits of manifests, lockfiles, vulnerabilities, maintenance, licenses and provenance; never auto-update or invent advisory data."
argument-hint: "Give project path, manifest, runtime/dev scope or dependency name; optional approved security/advisory data sources."
user-invocable: true
---

# Dependency Review

Use first-party-only guidance to evaluate dependencies of an existing project; **do not download community skills or package plugins**.

1. Inspect project instructions, manifests (pyproject.toml, requirements, package.json, lockfiles, Gradle/Maven/Podfile where applicable), CI dependency policy and provenance/license information explicitly present.
2. List observable **direct** and lockfile-transitive versions separately. Missing version pin or missing lockfile is a reproducibility risk, not a security vulnerability on its own.
3. Assess version constraints, supported runtimes, transitive changes, unused dependency **candidates** (never claim unused without checking imports/build), license obligations and security advisories. For online CVEs, versions or license changes, use an authorized source; without it say NOT RUN/BLOCKED and avoid invented claims.
4. Do not run package managers that write lockfiles, install dependencies or fetch registries without explicit permission. Never automatically bump versions, disable advisories, weaken CI or rewrite code.
5. Output table: component and observed version, risk category/severity, concrete supporting file/advisory, confidence, suggested action and compatibility/test plan. Include PASS/FAIL/BLOCKED/SKIPPED/NOT RUN statuses from the `workflow-contracts` skill.

Use `/dependency-review` in Antigravity, `/review-dependencies` in Claude/OpenCode, `$review-dependencies` in Codex and Review Dependencies in Copilot.
