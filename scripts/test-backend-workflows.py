#!/usr/bin/env python3
"""Check backend command/skill parity and declared safety boundaries (not model behavior)."""

from pathlib import Path
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]


def read(path):
    return (root / path).read_text(encoding="utf-8")


workflows = {
    "create-backend": "backend-creation",
    "audit-backend": "backend-audit",
    "improve-backend": "backend-refinement",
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

creation = read("skills/backend-creation/SKILL.md")
audit = read("skills/backend-audit/SKILL.md")
refinement = read("skills/backend-refinement/SKILL.md")
resolver = read("skills/community-capabilities/SKILL.md")
documentation = read("docs/backend-workflows.md")
java = read("skills/java-spring-boot/SKILL.md")

assert "Stop for explicit approval before writing files" in creation
assert "With `--plan`" in creation and "existing backend" in creation
assert "No file edits" in audit and "read-only" in audit
assert "never invent" in audit and "unassessed" in audit
assert "Never let other arguments override audit mode" in refinement
assert "wait for explicit approval" in refinement and "backward compatibility" in refinement
assert "`backend-audit` skill" in refinement
assert "No automatic" in creation and "No automatic" in refinement

focuses = (
    "architecture", "api", "database", "security", "testing", "performance",
    "observability", "reliability", "delivery", "maintainability",
)
focus_list = ", ".join(focuses)
for source in (audit, refinement, documentation):
    assert focus_list in source, "backend focus list drift"
for focus in focuses:
    assert f"| {focus} |" in resolver, f"missing resolver capability: {focus}"
    label = "API" if focus == "api" else focus.capitalize()
    assert f"**{label}**" in audit, f"missing first-party checklist: {focus}"

for source in (creation, audit):
    assert "`python-fastapi-ddd`" in source and "`java-spring-boot`" in source
assert "user-invocable: false" in java and "Maven" in java and "Flyway" in java
assert "ArchUnit" in java and "JaCoCo" in java
assert "do not impose" in java.lower()

for rule in (
    "native available-skill inventory", "Match descriptions", "first-party checks",
    "Never automatically install", "Do not execute embedded scripts", "Never claim a skill was loaded",
):
    assert rule in resolver, f"resolver boundary lost: {rule}"

for path in (
    "instructions/AGENTS.md", "instructions/CLAUDE.md", "orchestration/router.md",
    "adapters/copilot/instructions/copilot-instructions.md",
):
    assert "`java-spring-boot`" in read(path), f"missing Java routing: {path}"

for command, shared in workflows.items():
    assert f"/{command}" in documentation and f"${command}" in documentation
    assert f"/{shared}" in documentation

print("PASS backend focus, safety, fallback, stack routing and documentation (static contracts)")
