#!/usr/bin/env python3
"""Static command parity and approval-boundary regression checks (no provider calls)."""
from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
workflows = {
    "create-web": "web-creation",
    "audit-web": "web-audit",
    "improve-ui": "ui-refinement",
    "review-design": "ui-refinement",
}
for command, shared in workflows.items():
    paths = [
        f"commands/claude/{command}.md",
        f"commands/opencode/{command}.md",
        f"commands/copilot-prompts/{command}.prompt.md",
        f"adapters/codex/skills/{command}/SKILL.md",
    ]
    bodies = []
    for path in paths:
        text = (root / path).read_text()
        assert f"`{shared}` skill" in text, path
        body = text.split("## Intent\n", 1)[1].replace("\nArguments: $ARGUMENTS", "").strip()
        bodies.append(body)
    assert len(set(bodies)) == 1, f"{command}: adapter drift"
    skill = (root / f"skills/{shared}/SKILL.md").read_text()
    assert f"name: {shared}\n" in skill
    assert "`community-capabilities`" in skill and "--first-party-only" in skill
    assert "user-invocable: true" in skill, f"{shared}: Antigravity entry missing"
    if command == "review-design":
        assert "forced --audit" in bodies[0] and "No argument may enable implementation" in bodies[0]
        assert all(flag in bodies[0] for flag in ("--animation", "--responsive", "--full"))
    print(f"PASS {command}: four matching adapters and shared Antigravity skill")

legacy = (root / "skills/ui-polish/SKILL.md").read_text()
assert "forced --audit mode" in legacy and "do not re-enter" in legacy
creation = (root / "skills/web-creation/SKILL.md").read_text()
assert "Stop for explicit approval before writing files" in creation and "With `--plan`" in creation
audit = (root / "skills/web-audit/SKILL.md").read_text()
assert "No file edits" in audit and "SEO" in audit and "never invent" in audit
refine = (root / "skills/ui-refinement/SKILL.md").read_text()
assert "never edit files" in refine and "Never let other arguments override audit mode" in refine
resolver = (root / "skills/community-capabilities/SKILL.md").read_text()
for rule in ("native available-skill inventory", "Match descriptions", "first-party checks",
             "Never automatically install", "Do not execute embedded scripts", "Never claim a skill was loaded"):
    assert rule in resolver, f"resolver boundary lost: {rule}"
assert all(name not in resolver for name in ("impeccable", "seo-audit", "page-cro"))
print("PASS capability selection, fallback, read-only and approval gates (static contracts)")
