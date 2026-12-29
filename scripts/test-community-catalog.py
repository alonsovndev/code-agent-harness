#!/usr/bin/env python3
"""Catalog contract tests (stdlib only, no network or provider invocation)."""
from __future__ import annotations

import copy
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "scripts/community-catalog.py"
spec = importlib.util.spec_from_file_location("cah_community_catalog", SCRIPT)
assert spec and spec.loader
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


def expect_invalid(data: dict, reason: str) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "catalog.json"
        path.write_text(json.dumps(data), encoding="utf-8")
        try:
            module.read_catalog(path)
        except module.CatalogError:
            print(f"PASS rejected invalid catalog: {reason}")
        else:
            raise AssertionError(f"Accepted invalid catalog: {reason}")


def main() -> None:
    data, skills, profiles = module.read_catalog()
    assert len(skills) >= 10
    assert set(profiles) == {"frontend", "backend", "mobile", "devops", "ai-agents", "planning"}
    assert skills["impeccable"]["recommended_scope"] == "global"
    assert skills["seo"]["recommended_scope"] == "project"
    assert "impeccable" in profiles["frontend"]["skill_ids"]
    assert "mcp-builder" in profiles["ai-agents"]["skill_ids"]
    assert "github-actions-efficiency" in profiles["devops"]["skill_ids"]
    assert "eas-workflows" not in profiles["devops"]["skill_ids"]
    assert "expo-cicd-workflows" not in skills and "building-native-ui" not in skills
    print("PASS catalog schema, first-party exclusions and profile references")

    def invoke(*args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run([sys.executable, str(SCRIPT), *args], capture_output=True, text=True)

    listing = invoke("catalog")
    assert listing.returncode == 0 and "skills.sh/pbakaus/impeccable/impeccable" in listing.stdout
    profiles_output = invoke("profiles")
    assert profiles_output.returncode == 0 and "backend" in profiles_output.stdout

    plan = invoke("plan", "frontend", "--agent", "claude", "--agent", "codex")
    assert plan.returncode == 0, plan.stderr
    assert "cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex" in plan.stdout
    assert "cah skills add addyosmani/web-quality-skills --skill seo --project --agent claude --agent codex" in plan.stdout
    override = invoke("plan", "frontend", "--agent", "claude", "--scope", "project")
    assert override.returncode == 0 and "--skill impeccable --project" in override.stdout
    assert "--skill impeccable --global" not in override.stdout
    for invalid in [("plan", "frontend"), ("profile", "missing"), ("catalog", "--global"),
                    ("plan", "frontend", "--agent", "unknown"), ("plan", "frontend", "--scope", "global")]:
        result = invoke(*invalid)
        assert result.returncode != 0, invalid
    backend_plan = invoke("plan", "backend", "--agent", "claude", "--agent", "codex", "--agent", "opencode")
    assert backend_plan.returncode == 0, backend_plan.stderr
    recommended = [
        ("supabase/agent-skills", "supabase-postgres-best-practices", "global"),
        ("obra/superpowers", "systematic-debugging", "global"),
        ("github/awesome-copilot", "security-review", "project"),
    ]
    commands = [line.strip() for line in backend_plan.stdout.splitlines() if line.startswith("  cah skills add")]
    assert commands[:3] == [
        f"cah skills add {source} --skill {skill} --{scope} --agent claude --agent codex --agent opencode"
        for source, skill, scope in recommended
    ]
    assert "clean-architecture" in profiles["backend"]["skill_ids"]
    assert "test-driven-development" in profiles["backend"]["skill_ids"]
    print("PASS recommended backend skills, scopes, ordering and optional supplements")
    mobile_plan = invoke("plan", "mobile", "--agent", "claude", "--agent", "codex")
    assert mobile_plan.returncode == 0, mobile_plan.stderr
    mobile_ids = [
        "vercel-react-native-skills", "expo-native-ui", "expo-design-system", "expo-router",
        "expo-data-fetching", "expo-dev-client", "expo-upgrade", "eas-workflows", "expo-module",
    ]
    assert profiles["mobile"]["skill_ids"] == mobile_ids
    expected = [
        "cah skills add vercel-labs/agent-skills --skill vercel-react-native-skills --global --agent claude --agent codex"
    ] + [
        f"cah skills add expo/skills --skill {skill} --project --agent claude --agent codex"
        for skill in mobile_ids[1:]
    ]
    commands = [line.strip() for line in mobile_plan.stdout.splitlines() if line.startswith("  cah skills add")]
    assert commands == expected
    for skill in mobile_ids:
        assert skill in (ROOT / "docs/mobile-workflows.md").read_text(encoding="utf-8")
    print("PASS mobile catalog references, project scopes and read-only plan")
    planning_plan = invoke("plan", "planning", "--agent", "claude", "--agent", "codex")
    assert planning_plan.returncode == 0, planning_plan.stderr
    planning_ids = ["brainstorming", "prompt-engineering-patterns", "architecture-decision-records"]
    assert profiles["planning"]["skill_ids"] == planning_ids
    expected = [
        "cah skills add obra/superpowers --skill brainstorming --global --agent claude --agent codex",
        "cah skills add wshobson/agents --skill prompt-engineering-patterns --global --agent claude --agent codex",
        "cah skills add wshobson/agents --skill architecture-decision-records --project --agent claude --agent codex",
    ]
    commands = [line.strip() for line in planning_plan.stdout.splitlines() if line.startswith("  cah skills add")]
    assert commands == expected
    for skill in planning_ids:
        assert skill in (ROOT / "docs/planning-workflows.md").read_text(encoding="utf-8")
    print("PASS planning catalog references, scopes and read-only plan")
    print("PASS read-only commands, explicit agents, scopes, rejection paths")

    invalid = copy.deepcopy(data)
    invalid["skills"].append(copy.deepcopy(invalid["skills"][0]))
    expect_invalid(invalid, "duplicate skill")
    invalid = copy.deepcopy(data)
    invalid["skills"][0]["url"] = "https://evil.example/skill"
    expect_invalid(invalid, "untrusted URL")
    invalid = copy.deepcopy(data)
    invalid["skills"][0]["recommended_scope"] = "everywhere"
    expect_invalid(invalid, "invalid scope")
    invalid = copy.deepcopy(data)
    invalid["profiles"][0]["skill_ids"].append("nonexistent")
    expect_invalid(invalid, "missing profile reference")
    invalid = copy.deepcopy(data)
    invalid["profiles"][0]["skill_ids"].append(invalid["profiles"][0]["skill_ids"][0])
    expect_invalid(invalid, "duplicate profile reference")
    invalid = copy.deepcopy(data)
    invalid["skills"][0]["skill"] = "workflow-contracts"
    invalid["skills"][0]["url"] = "https://skills.sh/pbakaus/impeccable/workflow-contracts"
    expect_invalid(invalid, "first-party collision")
    print("Community catalog self-tests passed.")


if __name__ == "__main__":
    main()
