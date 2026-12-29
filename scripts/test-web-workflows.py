#!/usr/bin/env python3
"""Static command parity and approval-boundary regression checks (no provider calls)."""
from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
workflows = {
    "create-web": "web-creation",
    "audit-web": "web-audit",
    "improve-ui": "ui-refinement",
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
    print(f"PASS {command}: four matching adapters and shared Antigravity skill")

for removed in (
    "commands/claude/review-design.md",
    "commands/opencode/review-design.md",
    "commands/copilot-prompts/review-design.prompt.md",
    "adapters/codex/skills/review-design/SKILL.md",
):
    assert not (root / removed).exists(), f"removed command still present: {removed}"
checklist = (root / "skills/ui-polish/SKILL.md").read_text()
assert "user-invocable: false" in checklist and "supporting guidance" in checklist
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
