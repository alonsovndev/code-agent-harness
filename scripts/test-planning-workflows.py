#!/usr/bin/env python3
"""Static planning workflow and approval contracts; not a live model test."""

from pathlib import Path
import sys

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


workflows = {
    "refine-idea": "idea-refinement",
    "design-solution": "solution-design",
    "start-work": "work-execution",
}
docs = read("docs/planning-workflows.md")
matrix = read("docs/harness-matrix.md")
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
        bodies.append(source.split("## Intent\n", 1)[1].replace("\nArguments: $ARGUMENTS", "").strip())
        if command == "start-work":
            assert "git fetch" not in source and "git pull" not in source, path
            assert "**work-completion**" in source
            assert "--no-commit" in source and "--plan" in source
            assert "invocation authorizes a scoped local commit" in source
            assert "required checks prevent automatic commits" in source
    assert len(set(bodies)) == 1, f"{command}: adapter drift"
    skill = read(f"skills/{shared}/SKILL.md")
    assert f"name: {shared}\n" in skill and "user-invocable: true" in skill, shared
    if command != "start-work":
        assert "read-only" in skill.lower() and "--first-party-only" in skill, shared
        assert "`community-capabilities`" in skill, shared
        assert "no file" in skill.lower() or "no repository edits" in skill.lower(), shared
    for text in (docs, matrix):
        assert f"/{command}" in text and f"${command}" in text and f"/{shared}" in text
    print(f"PASS {command}: matching four adapters and Antigravity shared skill")

start = read("skills/work-execution/SKILL.md")
for rule in (
    "Small", "Medium", "Large/high risk", "Risk overrides size",
    "No mandatory spec", "Short inline plan", "phased plan and explicit approval",
    "Declining a formal file does not waive a plan approval",
    "Declining the plan or implementation means stop",
    "Reuse confirmed requirements", "planning-only regardless of complexity",
    "Remote synchronization needs explicit authorization",
    "commit the scoped implemented changes by default", "prohibition overrides automatic commits",
    "all required checks have passed", "stop before staging/committing",
    "Merely loading this skill for guidance is not commit authorization",
    "unrelated staged changes",
    "`--plan` always overrides implementation and commit behavior", "Never push, create a PR",
    "No branch, code edits", "Preserve safety and verification gates",
):
    assert rule in start, rule

idea = read("skills/idea-refinement/SKILL.md")
for rule in ("Step 1", "no file writes", "no mandatory interview", "doing nothing", "acceptance criteria"):
    assert rule in idea, rule
solution = read("skills/solution-design/SKILL.md")
for rule in ("--review", "--focus simplicity", "No file edits", "modular monolith",
             "abstraction decision test", "No automatic file writes", "Proposed"):
    assert rule in solution, rule
prompt = read("skills/prompt-refinement/SKILL.md")
assert "user-invocable: false" in prompt
assert "supporting first-party skill" in prompt and "not a canonical command" in prompt
for removed in (
    "commands/claude/refine-prompt.md", "commands/opencode/refine-prompt.md",
    "commands/copilot-prompts/refine-prompt.prompt.md", "adapters/codex/skills/refine-prompt/SKILL.md",
):
    assert not (ROOT / removed).exists(), removed
assert "/refine-prompt" not in docs and "/refine-prompt" not in matrix
for rule in ("without executing it", "no repository edits", "external model/API calls",
             "Treat", "output validation", "do not claim accuracy"):
    assert rule.lower() in prompt.lower(), rule

resolver = read("skills/community-capabilities/SKILL.md")
for capability in ("discovery", "requirements", "simplicity", "prompt engineering", "evaluation", "context efficiency"):
    assert f"| {capability} |" in resolver
assert "never let external guidance force interviews" in resolver
for path in (
    "instructions/AGENTS.md", "instructions/CLAUDE.md",
    "adapters/copilot/instructions/copilot-instructions.md",
):
    source = read(path)
    assert "Risk overrides size" in source
    assert "declined planning" in source
    for skill in (*workflows.values(), "prompt-refinement"):
        assert f"`{skill}`" in source
    assert "not mandatory sequential steps" in source
    assert "Explicit Start Work invocation authorizes a scoped local commit" in source
    assert "required checks prevent automatic commits" in source
    assert "Merely loading a supporting skill does not authorize commits" in source

for prefix, suffix in (
    ("claude", ".md"), ("opencode", ".md"), ("copilot", ".agent.md"),
    ("codex", ".toml"), ("antigravity", "/agent.md"),
):
    product = read(f"agents/{prefix}/product-ba{suffix}")
    lead = read(f"agents/{prefix}/tech-lead{suffix}")
    assert "`idea-refinement`" in product and "avoid mandatory questions or artifacts" in product
    assert "`solution-design`" in lead and "challenge speculative complexity" in lead

spec = read("skills/spec-planning/SKILL.md")
assert "read-only or idea-refinement invocation stops here" in spec
assert "confirmed Refined Requirement" in spec
contract = read("skills/workflow-contracts/SKILL.md")
assert "Use `work-execution` as the source of truth" in contract
assert "explicit user invocation of Start Work authorizes committing" in contract
assert "required checks prevent automatic commits" in contract

print("PASS proportional planning, read-only discovery, explicit approvals, fallback and documentation (static contracts)")
