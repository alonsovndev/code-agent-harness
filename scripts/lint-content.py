#!/usr/bin/env python3
"""Lint harness content that verify.sh does not cover.

Checks:
  1. Every skills/<name>/SKILL.md has frontmatter whose `name` matches the
     directory and a non-empty `description`.
  2. Every backticked skill or agent reference in commands, adapters, agents,
     orchestration, instructions, and skills names a skill or agent that exists
     (original skills, third-party skills listed in third-party/skills.txt, or
     agents under agents/claude/).

Usage: scripts/lint-content.py [repo_root]
Exits 0 when clean, 1 when problems are found.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

SCANNED_DIRS = (
    "commands",
    "adapters",
    "agents",
    "orchestration",
    "instructions",
    "skills",
)
SCANNED_SUFFIXES = {".md", ".toml", ".jsonc"}

# A run of backticked names followed by "skill", "agent", or "skill and agent",
# e.g. "`git-commit` skill", "`a`, `b`, and `c` skills", "`x`/`y` agent".
REFERENCE = re.compile(
    r"(?P<names>`[a-z0-9-]+`(?:\s*(?:,\s*(?:and\s+|or\s+)?|/|\s+and\s+|\s+or\s+)`[a-z0-9-]+`)*)"
    r"\s+(?P<kind>skill and agent|skills?|agents?)\b"
)
NAME = re.compile(r"`([a-z0-9-]+)`")
# Upstream attribution, e.g. "Anthropic's `frontend-design` skill", names
# skills that live in other projects.
POSSESSIVE = re.compile(r"'s\s*$")


def frontmatter(text: str) -> dict[str, str] | None:
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end == -1:
        return None
    fields: dict[str, str] = {}
    for line in text[4:end].splitlines():
        match = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if match:
            fields[match.group(1)] = match.group(2).strip().strip("\"'")
    return fields


def known_third_party(repo_root: Path) -> set[str]:
    listing = repo_root / "third-party" / "skills.txt"
    if not listing.is_file():
        return set()
    names = set()
    for line in listing.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            names.add(line.split()[0])
    return names


def main() -> int:
    repo_root = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent)
    problems: list[str] = []
    third_party = known_third_party(repo_root)

    skills: set[str] = set(third_party)
    for skill_file in sorted((repo_root / "skills").glob("*/SKILL.md")):
        skill_dir = skill_file.parent.name
        if skill_dir in third_party:
            continue  # Installed from upstream; not ours to lint.
        skills.add(skill_dir)
        fields = frontmatter(skill_file.read_text(encoding="utf-8"))
        relative = skill_file.relative_to(repo_root)
        if fields is None:
            problems.append(f"{relative}: missing frontmatter")
            continue
        if fields.get("name") != skill_dir:
            problems.append(
                f"{relative}: frontmatter name {fields.get('name')!r} does not match directory {skill_dir!r}"
            )
        if not fields.get("description"):
            problems.append(f"{relative}: missing frontmatter description")

    agents = {path.stem for path in (repo_root / "agents" / "claude").glob("*.md")}

    for directory in SCANNED_DIRS:
        for path in sorted((repo_root / directory).rglob("*")):
            if not path.is_file() or path.suffix not in SCANNED_SUFFIXES:
                continue
            if directory == "skills" and path.relative_to(repo_root / "skills").parts[0] in third_party:
                continue
            relative = path.relative_to(repo_root)
            for line_number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                for match in REFERENCE.finditer(line):
                    if POSSESSIVE.search(line[: match.start()]):
                        continue
                    kind = match.group("kind")
                    for name in NAME.findall(match.group("names")):
                        if kind.startswith("skill") and name not in skills:
                            problems.append(f"{relative}:{line_number}: unknown skill `{name}`")
                        if kind.startswith("agent") or kind == "skill and agent":
                            if name not in agents:
                                problems.append(f"{relative}:{line_number}: unknown agent `{name}`")

    for problem in problems:
        print(f"error: {problem}")
    if problems:
        print(f"\nContent lint found {len(problems)} problem(s).")
        return 1
    print("Content lint passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
