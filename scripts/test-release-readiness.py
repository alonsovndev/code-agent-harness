#!/usr/bin/env python3
"""Contract checks for the read-only cross-harness release readiness workflow."""

from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]

wrappers = {
    "claude": root / "commands/claude/release-readiness.md",
    "opencode": root / "commands/opencode/release-readiness.md",
    "copilot": root / "commands/copilot-prompts/release-readiness.prompt.md",
    "codex": root / "adapters/codex/skills/release-readiness/SKILL.md",
}
shared = (root / "skills/release-operations/SKILL.md").read_text()
assert "name: release-operations" in shared
assert "GO" in shared and "NO-GO" in shared and "BLOCKED" in shared
assert "No automatic merge, tag" in shared
assert "previous" in shared.lower() and "rollback" in shared.lower()
assert "database" in shared.lower()
assert "No critical unknown" in shared
assert "## Readiness report" in shared

for harness, path in wrappers.items():
    text = path.read_text()
    assert "release-operations" in text, f"{harness} must reference shared skill"
    assert "BLOCKED" in text, f"{harness} must preserve blocked outcome"
    assert "tag" in text.lower() and "deploy" in text.lower(), f"{harness} must separate execution"
    assert "approval" in text.lower() or "authorization" in text.lower(), f"{harness} must require approval"
    if harness == "opencode":
        assert "agent: release-engineer" in text
        assert "Usage:" in text
    elif harness == "copilot":
        assert 'agent: "release-engineer"' in text
        assert "argument-hint:" in text
    elif harness == "claude":
        assert "argument-hint:" in text
    else:
        assert "name: release-readiness" in text
    print(f"PASS {harness}: non-executing release readiness contract")

runbook = (root / "docs/deployment-readiness.md").read_text()
for marker in ["## Safe release gate", "## Rollout plan template", "## Rollback decision and execution boundary", "## Read-only entry points"]:
    assert marker in runbook, f"runbook missing {marker}"
assert "Antigravity" in runbook and "/release-operations" in runbook

print("Release readiness contract tests passed.")
