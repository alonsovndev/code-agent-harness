# Security policy

## Supported releases

The latest stable release is the primary target for security fixes. Older releases may not receive backports; use the newest reviewed release when feasible. This is a best-effort open-source project, not a guaranteed response-time or support agreement.

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/alonsovndev/code-agent-harness/security/advisories/new) if enabled. If unavailable, ask the maintainer via the [repository](https://github.com/alonsovndev/code-agent-harness) for a private reporting channel without disclosing the vulnerability in a public issue. Include the affected version, platform, minimal reproduction, expected and actual behavior, and relevant redacted logs. Do not include real tokens, credentials, private repository content or personal data. Give the maintainer a reasonable opportunity to investigate before publishing exploit details.

## Trust and distribution boundaries

- Download official release artifacts from the [project releases](https://github.com/alonsovndev/code-agent-harness/releases), verify expected SHA-256 and review source/configuration before installation. A matching checksum is not an Authenticode signature or independent proof of publisher identity.
- The native Windows launcher is currently unsigned. It invokes Windows PowerShell using `-NoProfile -ExecutionPolicy Bypass` for the child process to run the bundled script; the standalone Windows command wrapper also uses a process-scoped override. This is a defense-in-depth tradeoff, not a security guarantee. It does not set a persistent execution policy or override higher-precedence Group Policy. Review source and organizational requirements. Do not disable Defender, SmartScreen, application control, or WinGet's archive scanning to run CAH.
- CAH is not a sandbox or enforcement layer for AI assistants. Instructions and tool permissions are guidance; vendor configuration may grant broad capabilities, including shell execution. Review generated configuration and provider permissions before use.
- Third-party skills and AI assistants are independently installed and operate under their own trust and permission boundaries. Audit actual version and content before enabling them. A catalog listing or successful audit is not a safety guarantee.
- Review backup locations, restore tracked configuration before removing the package, and keep sensitive backups local. See the [privacy notice](PRIVACY.md).

See [Content and contribution policy](CONTENT_PROVENANCE.md) for release requirements.
