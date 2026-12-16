#!/usr/bin/env python3
"""Verify first-party domain-agent parity and minimal mobile/MCP safety contracts."""

from pathlib import Path
import sys
import tomllib

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def extract_body(source: str, title: str) -> str:
    marker = f"# {title}\n"
    require(marker in source, f"missing agent heading: {title}")
    return source.split(marker, 1)[1].strip()


specs = {
    "react-native": {
        "title": "React Native Agent",
        "skill": "react-native-expo",
        "must_mention": ["offline", "Android", "iOS", "permission", "approval", "device"],
    },
    "agent-systems": {
        "title": "Agent Systems Agent",
        "skill": "agent-systems-design",
        "must_mention": ["MCP", "untrusted", "sandbox", "project", "approval", "idempotent"],
    },
}

for name, spec in specs.items():
    paths = {
        "claude": root / f"agents/claude/{name}.md",
        "opencode": root / f"agents/opencode/{name}.md",
        "copilot": root / f"agents/copilot/{name}.agent.md",
        "antigravity": root / f"agents/antigravity/{name}/agent.md",
    }
    sources = {harness: path.read_text() for harness, path in paths.items()}
    config = tomllib.loads((root / f"agents/codex/{name}.toml").read_text())
    canonical = extract_body(sources["claude"], spec["title"])

    require(config["name"] == name, f"{name}: Codex name does not match")
    require(config["sandbox_mode"] == "workspace-write", f"{name}: Codex work sandbox missing")
    require(extract_body(config["developer_instructions"], spec["title"]) == canonical, f"{name}: Codex body drift")

    for harness, source in sources.items():
        require(extract_body(source, spec["title"]) == canonical, f"{name}: {harness} body drift")
    require(f"name: {name}\n" in sources["claude"], f"{name}: Claude name missing")
    require("mode: subagent" in sources["opencode"], f"{name}: OpenCode subagent mode missing")
    require("  edit: ask\n" in sources["opencode"], f"{name}: OpenCode edit confirmation missing")
    require(f"name: {name}\n" in sources["copilot"], f"{name}: Copilot name missing")
    require("'edit'" in sources["copilot"], f"{name}: Copilot implementation tool missing")
    require("subagent: true" in sources["antigravity"], f"{name}: Antigravity subagent marker missing")
    require(f"`{spec['skill']}`" in canonical, f"{name}: shared skill not referenced")
    for phrase in spec["must_mention"]:
        require(phrase.lower() in canonical.lower(), f"{name}: missing {phrase} safeguard")
    require("Do not" in canonical or "Never" in canonical, f"{name}: missing operational restrictions")
    print(f"PASS {name}: 5 platform bodies, edit permissions, and workflow guardrails")

for name, spec in specs.items():
    skill = (root / f"skills/{spec['skill']}/SKILL.md").read_text()
    require(f"name: {spec['skill']}\n" in skill, f"{spec['skill']}: skill name missing")
    require("user-invocable: true" in skill, f"{spec['skill']}: invocability missing")
    require("approval" in skill.lower(), f"{spec['skill']}: approvals missing")
    print(f"PASS {spec['skill']}: first-party opt-in skill contract")

router = (root / "orchestration/router.md").read_text()
registry = (root / "adapters/copilot/instructions/copilot-instructions.md").read_text()
budget = (root / "adapters/copilot/instructions/PERFORMANCE-BUDGET.md").read_text()
docs = (root / "docs/mobile-and-agent-systems.md").read_text()
for name in specs:
    require(f"`{name}`" in router, f"router missing {name}")
    require(f"`{name}` (`agents/{name}.agent.md`)" in registry, f"Copilot missing {name}")
    require(f"| `{name}` |" in budget, f"Copilot budget missing {name}")
    require(f"`{name}`" in docs, f"specialization docs missing {name}")
require("optional" in docs.lower(), "specializations must be opt-in")
print("Domain agent integration checks passed.")
