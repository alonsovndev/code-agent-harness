# Content provenance and release compliance

This document records evidence and outstanding questions, not a legal opinion, copyright assignment, or certification of independent authorship.

## Distribution policy

The intended release is original Code Agent Harness configuration, documentation and tooling under [MIT](LICENSE). No third-party skills, vendor binaries or copied proprietary instructions may enter the runtime payload without a documented rights review. General technical concepts, public API interfaces and factual compatibility references do not by themselves establish rights to reproduce another project's expression.

Contributors must disclose copied or adapted text/code, upstream URL and exact revision, license and copyright notices, changes, and applicable NOTICE or redistribution requirements. Review AI-assisted contributions for recognizable third-party material, secrets and employer/client-owned content. Do not treat AI-generated output, a public Git repository or an automated check as proof of rights. Obtain necessary permissions before merging.

## Historical review record

Historical evidence is retained in an access-restricted archive of the prior repository. The old public commit, tag and workflow URLs do not resolve in the recreated repository. Identifiers below refer to archived evidence; they are not a claim of public access or clearance.

| Evidence | Status |
|---|---|
| Historical notices (`889fa09a227def660dd44b85a9f8d26d595a91dd`, `THIRD_PARTY_NOTICES.md`) | Identified earlier MIT and Apache-2.0 adaptations and on-demand external skills. Exact upstream versions and applicable rights remain to be checked. |
| Replacement commit (`f65459133af1d2e39e25c5dfde688a0a9aedadb1`) | Replaced identified adapted skill guidance. A replacement commit is evidence of an edit, not proof of independent authorship. |
| First-party cleanup notices (`d619de8d2a6e98e6fa7eccd774097670dbeaa1f1`) | Recorded intended first-party distribution. |
| Archived v0.3.1 source | Reviewed identified replacement git-commit skill, ui-polish skill and five ui-polish agent adapters; earlier supplemental UI guidance and external installer manifests absent from current tracked payload. No exhaustive similarity audit or upstream revision verification completed. |
| [Third-party notices](THIRD_PARTY_NOTICES.md) | Retains historical attribution and separates reference metadata from bundled code. |
| Archived v0.3.1 WinGet smoke test (run 49698073356) | Installation and uninstallation passed. Technical validation is not legal clearance. |

## Current-tree screening (2026-12-15)

Baseline: commit `05b4cd91fb80c7adefba23c5ba929c060a9bfe8e` on main. The tree inventory contained 358 tracked blobs and 54 canonical skill definitions. This is a preliminary screening, not a complete authorship or similarity audit.

| Area | Evidence and outcome |
|---|---|
| Skill definitions and supporting assets | All 54 definitions and eight supporting asset/reference files were fetched and screened for selected legacy identifiers, attribution markers and environment-specific references. One fixed CI check example was removed; documentation guidance was generalized as a precaution. Keyword screening does not establish ownership. |
| Agile planning | The epic, story and bug assets were replaced in PR #40 with generic BDD examples. Current templates were read; no identified legacy project names remain in them. Prior versions are not cleared by replacement. |
| Previously identified external adaptations | Current git-commit and ui-polish definitions and five ui-polish agent variants were read. No explicit upstream attribution or license frontmatter was found in those current files. The historical sources, exact upstream revisions and protected-expression comparison still require review. |
| Other agents, commands, instructions and tooling | Repository code searches for selected legacy identifiers were performed; shared instruction files were screened. A full file-by-file ownership and similarity review of these categories, scripts, diagrams and packaging remains open. |
| Community integration | Catalog and documentation reviewed: references and optional external CLI delegation are distinct from bundled skill implementations. Existing historical notices are retained pending rights review. No change to the bridge or catalog is proposed. |
| Validation | Repository tree and selected files were read via GitHub. Local checkout was blocked by network DNS; full tests and local review of every file were not run. CI is still required. |

Do not include confidential legacy examples, employer documents, raw diffs or private contractual material in public PRs or audit records. Record sensitive evidence through an authorized private process.

## Repository cutover record (2026-12-16)

The owner recreated the repository privately, preserved the previous repository privately and chose to continue release numbering. All 355 non-workflow tracked files matched the archived snapshot by blob hash and mode. Three missing workflow files were restored in PR #1; main CI passed (run [49771411481](https://github.com/alonsovndev/code-agent-harness/actions/runs/49771411481)). The owner reports restoring the Homebrew secret. No new release or public visibility change was performed in this cutover review. These technical facts do not resolve rights or ownership questions.

## Owner attestation (2026-12-16)

The repository owner confirmed completion of the ownership and licensing checklist for the current baseline (`f9b2792fdd9fc8bdbc8da103eef999744115cb27`), including:

- Ownership of, or permission to distribute, the project's source code and documentation.
- Review of employment agreements and applicable intellectual property restrictions.
- Absence of confidential employer or client material.
- Respect for applicable third-party licenses and attribution requirements.
- Authorization to distribute the project publicly under MIT, subject to the remaining release gates.

This records the owner's statements, not independent verification of contractual rights, historical upstream revisions, similarity or trademark clearance. The owner attestation does not certify that every outstanding technical review item below has been completed. Preserve applicable third-party notices and resolve any remaining material rights questions before publication. Tag creation and external catalog submission remain separate approval steps.

## Owner review before public distribution

The private recreation has occurred; do not publicly distribute the snapshot until these items are resolved. Keep an authorized, access-restricted evidence record of historical source revisions, applicable licenses/notices, previous releases and the review decisions. If retention itself is restricted, consult the rights holder or counsel on lawful handling.

- [x] Owner confirmation of distribution rights and review of applicable employment/client IP restrictions (see owner attestation above).
- [ ] Compare historical external adaptations against exact upstream revisions and determine what notice or redistribution duties survive for current and prior releases. Keep applicable notices in every relevant distribution.
- [ ] Complete the outstanding file-by-file review and record decisions for retained content. Do not label unreviewed content independently authored.
- [ ] Address known forks, clones, prior packages, public history and cached references with affected parties as appropriate. A new root commit does not remove existing copies or resolve prior obligations.
- [ ] Approve the exact audited snapshot for public distribution and verify fresh installs/upgrades. Never move existing release tags or silently replace assets.
- [ ] Preserve the repository name, CLI and tap. Restore remaining repository settings and publish a new unused version (v0.3.2) with a new archive/checksum only after approval. Update and test the tap formula separately; never reuse the old digest for a changed archive.

Keep historical attribution and evidence until their disposition is approved; do not remove required notices to make the new repository appear first-party.

## Release-owner gate (before further public catalog submission)

Record actual review outcomes in the release PR. An unchecked item is not approval. Do not submit to a third-party package catalog while material ownership or license questions remain unresolved.

- [x] Owner confirmation of rights to original contributions, applicable IP restrictions and absence of confidential employer/client material (see owner attestation above).
- [ ] Verify historical upstream revisions, licenses, copyright and NOTICE requirements; assess existing public history, forks and prior distributions. Preserve required notices and obtain counsel or permissions if necessary. Do not rewrite history or replace published assets as an assumed legal remedy.
- [ ] Compare replacement skills, related commands and all five agent adapters with identified upstream material; document provenance and address any retained protected expression. Review remaining release content for other third-party or AI-assisted material.
- [ ] Confirm availability of the product name, similar names and package identifier. Search public software projects and relevant trademark registers (e.g. [WIPO Global Brand Database](https://www.wipo.int/en/web/global-brand-database) and [USPTO trademark search](https://www.uspto.gov/trademarks/search)); include relevant national registers. A simple web or WinGet search is not trademark clearance.
- [ ] Review actual data handling, [privacy disclosure](PRIVACY.md), security reporting, provider terms and optional external skills bridge. Enable private vulnerability reporting in GitHub if available.
- [ ] Review unsigned Windows packaging and process-scoped PowerShell execution-policy override. Decide whether signing or launcher changes are required by the organization, distribution channel or threat model. Do not weaken OS security controls, require security-scan overrides or imply the archive checksum is a digital signature.
- [ ] Verify [WinGet repository policies](https://learn.microsoft.com/en-us/windows/package-manager/package/windows-package-manager-policies) and [first-contribution requirements](https://github.com/microsoft/winget-pkgs/blob/master/doc/FirstContribution.md), use the repository's currently supported submission schema, validate manifests and confirm the identifier and version are not already submitted. The builder's tested schema is not a guarantee of catalog acceptance.
- [ ] Confirm runtime archives contain the license, applicable notices and privacy/security/provenance documents; compare exact asset hash to its manifest. Run CI and fresh Windows smoke tests on the new immutable release. Check an actual upgrade separately.
- [ ] Obtain explicit owner approval before tag publication or catalog submission. Complete any required Microsoft CLA personally; this document does not accept it.

## Automated checks

The release layout guard rejects known historical external-content paths, unexpected file types and symlinks in configuration payload directories and missing policy files. It does not compare text against all external sources, verify authorship, clear trademarks, scan secrets comprehensively, or certify legal compliance. Human review remains required. A new legitimate file type or third-party exception requires explicit review, updated notices and a reviewed change to the guard rather than bypassing it.

When legal or privacy documentation bundled in archives changes, publish a new immutable release. Never silently substitute an existing asset or move its tag.
