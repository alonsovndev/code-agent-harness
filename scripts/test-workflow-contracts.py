#!/usr/bin/env python3
"""Static cross-harness contract guard for canonical commands and specialist reports.

Checks that every named command adapter imports common evidence/permission rules,
that critical commands share a named output contract, and that review/test/lead
agents and their underlying skills reference the matching format.

This guards configuration drift. It does NOT run any LLM or prove runtime parity.
"""

from __future__ import annotations

import json
from pathlib import Path
import re
import sys
import tomllib


ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
CONTRACTS = ROOT / "skills/workflow-contracts"
MAP = json.loads((CONTRACTS / "references/contract-map.json").read_text(encoding="utf-8"))
SKILL = (CONTRACTS / "SKILL.md").read_text(encoding="utf-8")
TAG = "**Portable workflow contract:**"


def require(ok: bool, message: str) -> None:
    if not ok:
        raise AssertionError(message)


def command_paths(command: str) -> dict[str, Path]:
    return {
        "claude": ROOT / f"commands/claude/{command}.md",
        "opencode": ROOT / f"commands/opencode/{command}.md",
        "copilot": ROOT / f"commands/copilot-prompts/{command}.prompt.md",
        "codex": ROOT / f"adapters/codex/skills/{command}/SKILL.md",
    }


def adapter_contract(source: str, identity: str, contract: str | None) -> str:
    require(source.startswith("---\n"), f"{identity}: missing frontmatter")
    end = source.find("\n---\n", 4)
    require(end >= 0, f"{identity}: unclosed frontmatter")
    body = source[end + 5 :]
    lines = [line for line in body.splitlines() if line.startswith(TAG)]
    require(len(lines) == 1, f"{identity}: expected one portable contract reference")
    line = lines[0]
    require("`workflow-contracts`" in line, f"{identity}: shared workflow skill missing")
    require("no cross-provider invocation" in line.lower(), f"{identity}: provider-execution boundary missing")
    if contract is not None:
        require(f"**{contract}**" in line, f"{identity}: expected contract {contract}")
    else:
        require("shared evidence rules" in line and "output structure" in line,
                f"{identity}: generic evidence/output contract missing")
    return line


require(MAP.get("schema_version") == 1, "contract map version must be 1")
require(set(MAP) == {"schema_version", "description", "commands", "agents"}, "unexpected contract map shape")
require("name: workflow-contracts\n" in SKILL, "missing canonical workflow skill")
require("No automatic handoff across providers" in SKILL, "provider separation rule missing")
for phrase in ("PASS", "FAIL", "BLOCKED", "SKIPPED", "NOT RUN"):
    require(phrase in SKILL, f"shared evidence status missing: {phrase}")

canonical_commands = {p.stem for p in (ROOT / "commands/claude").glob("*.md")}
require(len(canonical_commands) >= 19, "expected canonical commands missing")
require(set(MAP["commands"]).issubset(canonical_commands), "contract map references unknown commands")

for name in sorted(canonical_commands):
    contract = MAP["commands"].get(name)
    if contract:
        require(f"## {name} — {contract}" in SKILL, f"missing contract section for {name}")
    declarations = []
    for harness, path in command_paths(name).items():
        require(path.is_file(), f"missing {harness} command {name}")
        declaration = adapter_contract(path.read_text(encoding="utf-8"), f"{harness}:{name}", contract)
        declarations.append(declaration)
    require(len(set(declarations)) == 1, f"{name}: provider adapters import different contracts")
    print(f"PASS {name}: four adapters share {'specific '+contract if contract else 'generic'} contract")

agent_paths = lambda name: {
    "claude": ROOT / f"agents/claude/{name}.md",
    "opencode": ROOT / f"agents/opencode/{name}.md",
    "copilot": ROOT / f"agents/copilot/{name}.agent.md",
    "antigravity": ROOT / f"agents/antigravity/{name}/agent.md",
    "codex": ROOT / f"agents/codex/{name}.toml",
}
required_skill = {
    "code-review": "skills/pr-review/SKILL.md",
    "test-engineer": "skills/test-strategy/SKILL.md",
    "tech-lead": "skills/quality-gates/SKILL.md",
}
for agent, contract in sorted(MAP["agents"].items()):
    require(f"## {agent} — {contract}" in SKILL, f"agent contract missing {agent}")
    for harness, path in agent_paths(agent).items():
        require(path.is_file(), f"missing {harness} agent {agent}")
        source = path.read_text(encoding="utf-8")
        if harness == "codex":
            source = tomllib.loads(source)["developer_instructions"]
        require("Portable output contract" in source and "`workflow-contracts`" in source,
                f"{harness}:{agent}: missing portable output contract reference")
        require(f"**{contract}**" in source,
                f"{harness}:{agent}: expected output contract {contract}")
    skill_source = (ROOT / required_skill[agent]).read_text(encoding="utf-8")
    require("`workflow-contracts`" in skill_source,
            f"{agent}: supporting skill not linked to shared output contracts")
    print(f"PASS {agent}: five agents refer to {contract}")

for skill_path in (
    "skills/spec-planning/SKILL.md",
    "skills/git-create-pr/SKILL.md",
    "skills/release-operations/SKILL.md",
    "skills/quality-gates/SKILL.md",
):
    require("`workflow-contracts`" in (ROOT / skill_path).read_text(encoding="utf-8"),
            f"shared skill missing contract reference: {skill_path}")

guide = (ROOT / "docs/switching-ai-tools.md").read_text(encoding="utf-8")
for essential in ("cah install", "cah verify", "Claude Code", "Codex CLI",
                  "OpenCode", "Copilot CLI", "Antigravity CLI", "Portable handoff template"):
    require(essential in guide, f"switching guide missing {essential}")
require("does not" in guide.lower() or "not" in guide.lower(), "switching limitations missing")

# Self-test the guard's negative case; a missing reference must fail deterministically.
try:
    adapter_contract("---\ndescription: example\n---\n\nNo contract link here.\n",
                     "negative:missing-reference", None)
except AssertionError:
    pass
else:
    raise AssertionError("guard did not reject an adapter missing its shared contract")

print(f"Workflow contracts passed: {len(canonical_commands)} commands x 4 adapters; "
      f"{len(MAP['agents'])} output roles x 5 harnesses.")
