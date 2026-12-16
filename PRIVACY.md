# Privacy notice

Last updated: 2026-12-15

Code Agent Harness (CAH) is an independent local configuration toolkit maintained through [this GitHub repository](https://github.com/alonsovndev/code-agent-harness). This notice describes CAH itself, not separately installed AI assistants, package managers, community skills or other tools it can interact with.

## Local processing and storage

CAH's setup, status, doctor, verification and configuration removal operate on local files and installed executable paths. CAH does not implement an analytics service, background telemetry collection, an account database, or a service that uploads your prompts or repository contents to the maintainer. It does not require a CAH account or collect payment information.

Depending on installation channel and selected tools, CAH creates or maintains:

- Installed release files, configuration links or copies, and local command launchers.
- An ownership ledger, installation/version metadata, paths and, on Windows, fingerprints of managed files.
- Backups of displaced user configuration files. These can contain sensitive material already present in the original configuration, including personal paths or secrets entered by the user. Treat them as sensitive.

Default standalone data is under ~/.local/share/code-agent-harness and state under ~/.local/state/code-agent-harness on macOS/Linux/WSL2 (XDG or CAH overrides may change these), and under %LOCALAPPDATA%/CodeAgentHarness on native Windows. Managed vendor configurations and adjacent backups are stored in their respective user configuration paths. Package managers maintain their own install directories.

Diagnostic commands may display local paths, installed executables and configuration state in your terminal. CAH does not automatically send reports to the maintainer. Review and redact reports you choose to share.

## External services and user-directed operations

- Standalone installation and update download release metadata, archives and checksums from GitHub or a configured release source. Homebrew, WinGet and GitHub separately handle their own downloads, source requests, diagnostics and telemetry settings. Network services may receive IP addresses and normal request metadata according to their own policies.
- If explicitly requested, the optional skills.sh bridge invokes an independently installed CLI. That tool may contact registries or upstream repositories, perform audits, and install or update skills. Its own privacy terms, telemetry choices and downloaded code apply. CAH's catalog and plan commands only read bundled metadata and print suggestions.
- AI assistants run with their own account, settings, permissions and terms. When you use a CAH workflow in an assistant, that assistant may read project files or send prompts and code to its model provider, or invoke tools and external services (such as GitHub). CAH cannot control or guarantee what a provider, skill or model does. Review permissions, privacy settings and employer policies before using it with sensitive work.
- Public issue and PR submissions are handled by GitHub. Anything you post publicly may be visible to others; redact credentials, personal data, confidential code, prompts and machine-specific details.

CAH does not sell personal information or operate advertising or tracking services. The maintainer does not receive routine local usage data from CAH. Information voluntarily shared in an issue or private report is used to respond to the report and maintain the project; the hosting service's policies and retention also apply.

## Retention and removal

Local state and backups remain under your control until you remove them. Use cah uninstall --all --dry-run and then cah uninstall --all to restore tracked backups before uninstalling the distribution package. State, previously installed release copies, unresolved backups, logs and independently installed tools or skills may remain. Review and remove residual data only after confirming restoration; do not delete the ledger or vendor directories blindly. CAH cannot delete data held by third-party providers.

For privacy questions or requests about information voluntarily shared with the maintainer, contact the project via [GitHub](https://github.com/alonsovndev/code-agent-harness). Do not publish sensitive details; request a private contact channel if needed. Report security vulnerabilities according to [SECURITY.md](SECURITY.md). Changes to this notice are recorded in Git history.
