#!/usr/bin/env python3
"""Check first-party daily command workflows for provider-to-provider text parity.

No model calls. Commands can land in separate independent PRs: each present
command must have all four adapters and one existing first-party skill.
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
DAILY = {
    "resume-work": "session-continuity",
    "handoff-work": "session-continuity",
    "review-pr": "pr-review",
    "verify-changes": "quality-gates",
    "debug-ci": "ci-debugging",
    "impact-analysis": "change-impact",
    "generate-tests": "test-strategy",
    "review-dependencies": "dependency-review",
}
CONTRACT = "**Portable workflow contract:**"
SECTIONS = ("## Intent", "## Procedure", "## Required output")


def extract_body(content: str) -> str:
    assert content.startswith("---\n"), "missing Markdown frontmatter"
    assert content.count(CONTRACT) == 1, "missing or duplicate portable contract declaration"
    assert "No cross-provider invocation is implied." in content, "provider boundary missing"
    # Some commands use Steps rather than Procedure: enforce intent + output and
    # equality of the actual body, not headings specific to one workflow.
    assert "## Intent\n" in content, "missing workflow intent"
    assert "## Required output\n" in content, "missing output format contract"
    body = content.split("## Intent\n", 1)[1]
    body = body.replace("\nArguments: $ARGUMENTS", "").strip()
    return body


count = 0
for name, required_skill in DAILY.items():
    claude = ROOT / "commands" / "claude" / f"{name}.md"
    if not claude.is_file():
        continue  # The independent PR for this command is not merged yet.
    skill = ROOT / "skills" / required_skill / "SKILL.md"
    assert skill.is_file(), f"{name}: missing first-party skill {required_skill}"
    skill_text = skill.read_text(encoding="utf-8")
    assert f"name: {required_skill}\n" in skill_text, f"{name}: invalid skill identity"

    paths = {
        "claude": claude,
        "opencode": ROOT / "commands" / "opencode" / f"{name}.md",
        "copilot": ROOT / "commands" / "copilot-prompts" / f"{name}.prompt.md",
        "codex": ROOT / "adapters" / "codex" / "skills" / name / "SKILL.md",
    }
    bodies = {}
    for provider, path in paths.items():
        assert path.is_file(), f"{name}: missing {provider} adapter"
        src = path.read_text(encoding="utf-8")
        assert f"`{required_skill}`" in src, f"{name}: {provider} lost its skill reference"
        bodies[provider] = extract_body(src)
    assert len(set(bodies.values())) == 1, f"{name}: providers have different workflow steps"
    count += 1
    print(f"PASS {name}: four adapters share an identical workflow and first-party skill")

assert count >= 2, "expected at least two daily workflow commands"
print(f"Daily workflow guard passed: {count} commands x 4 providers")
