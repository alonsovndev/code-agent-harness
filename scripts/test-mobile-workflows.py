#!/usr/bin/env python3
"""Check mobile command/skill parity and declared safety boundaries (not model behavior)."""

from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]


def read(path):
    return (root / path).read_text(encoding="utf-8")


workflows = {
    "create-mobile": "mobile-creation",
    "audit-mobile": "mobile-audit",
    "improve-mobile": "mobile-refinement",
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
        source = read(path)
        assert f"`{shared}` skill" in source, path
        assert "`workflow-contracts`" in source, path
        body = source.split("## Intent\n", 1)[1].replace("\nArguments: $ARGUMENTS", "").strip()
        bodies.append(body)
    assert len(set(bodies)) == 1, f"{command}: adapter drift"
    skill = read(f"skills/{shared}/SKILL.md")
    assert f"name: {shared}\n" in skill
    assert "user-invocable: true" in skill, f"{shared}: Antigravity entry missing"
    assert "`community-capabilities`" in skill and "--first-party-only" in skill, shared
    assert "explicit approval" in skill or "read-only" in skill, shared
    print(f"PASS {command}: four matching adapters and shared Antigravity skill")

creation = read("skills/mobile-creation/SKILL.md")
audit = read("skills/mobile-audit/SKILL.md")
refinement = read("skills/mobile-refinement/SKILL.md")
resolver = read("skills/community-capabilities/SKILL.md")
documentation = read("docs/mobile-workflows.md")

assert "Stop for explicit approval before writing files" in creation
assert "With `--plan`" in creation and "existing mobile app" in creation
assert "No file edits" in audit and "always read-only" in audit
assert "never invent" in audit.lower() and "NOT ASSESSED" in audit
assert "Never let other arguments override audit mode" in refinement
assert "wait for explicit approval" in refinement and "backwards compatibility" in refinement
assert "`mobile-audit` skill" in refinement
assert "No automatic" in creation and "No automatic" in refinement
assert "react-native-expo" in creation and "react-native-expo" in audit

focuses = (
    "architecture", "ux", "accessibility", "performance", "offline", "security",
    "compatibility", "notifications", "testing", "observability", "delivery",
)
focus_list = ", ".join(focuses)
for source in (audit, refinement, documentation):
    assert focus_list in source, "mobile focus list drift"
for focus in focuses:
    assert f"| {focus} |" in resolver, f"missing resolver capability: {focus}"
    label = "UX" if focus == "ux" else focus.capitalize()
    assert f"**{label}**" in audit, f"missing first-party checklist: {focus}"

for rule in (
    "native available-skill inventory", "Match descriptions", "first-party checks",
    "Never automatically install", "Do not execute embedded scripts", "Never claim a skill was loaded",
):
    assert rule in resolver, f"resolver boundary lost: {rule}"

for source in (creation, audit, refinement):
    assert "native" in source and "device" in source
    assert "distribution" in source
for constraint in ("Expo Go", "physical-device", "No file edits", "notification sends", "NOT ASSESSED"):
    assert constraint in audit, constraint

for command, shared in workflows.items():
    assert f"/{command}" in documentation and f"${command}" in documentation
    assert f"/{shared}" in documentation
    assert f"/{command}" in read("docs/harness-matrix.md")
    assert f"/{shared}" in read("docs/harness-matrix.md")

print("PASS mobile focus, safety, fallback, platform evidence and documentation (static contracts)")
