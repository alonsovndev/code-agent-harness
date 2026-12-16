#!/usr/bin/env python3
"""First-party specialist-agent parity and permission-contract checks."""

import pathlib
import sys
import tomllib


def require(condition: bool, description: str) -> None:
    if not condition:
        raise AssertionError(description)


def body(source: str, heading: str) -> str:
    marker = f"# {heading}\n"
    require(marker in source, f"missing agent heading: {heading}")
    return source.split(marker, 1)[1].strip()


root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parents[1])
for agent, heading in [
    ("test-engineer", "Test Engineer Agent"),
    ("security-reviewer", "Security Reviewer Agent"),
    ("release-engineer", "Release Engineer Agent"),
]:
    md = {
        "claude": (root / "agents" / "claude" / f"{agent}.md").read_text(),
        "opencode": (root / "agents" / "opencode" / f"{agent}.md").read_text(),
        "copilot": (root / "agents" / "copilot" / f"{agent}.agent.md").read_text(),
        "antigravity": (root / "agents" / "antigravity" / agent / "agent.md").read_text(),
    }
    codex = tomllib.loads((root / "agents" / "codex" / f"{agent}.toml").read_text())
    expected = body(md["claude"], heading)
    for harness, source in md.items():
        require(body(source, heading) == expected, f"{agent}: content diverged in {harness}")
    require(
        body(codex["developer_instructions"], heading) == expected,
        f"{agent}: content diverged in codex",
    )
    require(codex["name"] == agent, f"{agent}: invalid Codex agent name")
    require("mode: subagent" in md["opencode"], f"{agent}: invalid OpenCode mode")
    require("subagent: true" in md["antigravity"], f"{agent}: invalid Antigravity mode")
    require(f"name: {agent}\n" in md["copilot"], f"{agent}: invalid Copilot agent name")
    if agent in {"security-reviewer", "release-engineer"}:
        require(codex["sandbox_mode"] == "read-only", f"{agent} must have a Codex read-only sandbox")
        require("  edit: deny\n" in md["opencode"], f"{agent} must deny OpenCode edits")
        require("tools:" in md["claude"].split("---", 2)[1], f"Claude {agent} needs explicit tool list")
        claude_tools = md["claude"].split("tools:", 1)[1].split("\n", 1)[0]
        direct_tools = {tool.strip() for tool in claude_tools.split(",")}
        require(direct_tools.isdisjoint({"Edit", "Write", "MultiEdit"}), f"Claude {agent} must not receive direct editing tools")
        if agent == "security-reviewer":
            require("Remain read-only" in expected, "security-reviewer missing read-only instruction")
        else:
            require("Work read-only by default" in expected, "release-engineer missing read-only instruction")
            require("Never merge, create or push tags" in expected, "release-engineer missing delivery safety boundary")
    else:
        require(codex["sandbox_mode"] == "workspace-write", "test-engineer must permit explicitly delegated test edits")
        require("  edit: ask\n" in md["opencode"], "test-engineer edits require OpenCode confirmation")
        require("only when implementation is explicitly delegated" in expected, "test-engineer must limit edits")
    print(f"PASS {agent}: identical instructions across five harnesses and scoped permissions")

print("Specialist agent contract checks passed.")
