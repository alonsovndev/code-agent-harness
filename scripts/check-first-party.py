#!/usr/bin/env python3
"""Release-layout guard, not a copyright, legal or security clearance scan."""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path, PurePosixPath

root = (Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent).resolve()
blocked_paths = (
    "third-party/skills.txt",
    "scripts/install-skills.sh",
    "scripts/install-plugins.sh",
    "plugins/claude-plugins.txt",
    "skills/ui-polish/LICENSE",
    "skills/ui-polish/animation.md",
    "skills/ui-polish/responsive.md",
    "skills/vercel-react-best-practices",
    "skills/vite",
    "skills/find-skills",
    "skills/tdd",
    "skills/ant-design",
)
required = ("LICENSE", "THIRD_PARTY_NOTICES.md", "CONTENT_PROVENANCE.md", "PRIVACY.md", "SECURITY.md")
payload_roots = {"adapters", "agents", "catalog", "commands", "instructions", "skills", "assets"}
allowed_suffixes = {".md", ".json", ".jsonc", ".toml", ".svg"}
notice_prefixes = ("license", "licence", "copying", "copyright", "notice", "third_party", "third-party")

# Builds use git archive. Review tracked files, not ignored community installs.
# In extracted archives or isolated fixtures, review the actual on-disk payload.
if (root / ".git").exists():
    raw = subprocess.check_output(["git", "-C", str(root), "ls-files", "--cached", "-z"])
    paths = [os.fsdecode(item) for item in raw.split(b"\0") if item]
else:
    paths = [p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file() or p.is_symlink()]

errors: list[str] = []
tracked = set(paths)
for name in required:
    if name not in tracked or not (root / name).is_file() or (root / name).is_symlink():
        errors.append(f"required release policy file missing or invalid: {name}")
for rel in paths:
    folded = rel.casefold()
    if any(folded == blocked.casefold() or folded.startswith(blocked.casefold() + "/") for blocked in blocked_paths):
        errors.append(f"historical external content or installer present: {rel}")
    parts = PurePosixPath(rel).parts
    if not parts or parts[0].casefold() not in payload_roots:
        continue
    path = root / rel
    if path.is_symlink() or not path.is_file():
        errors.append(f"payload must be a regular source file: {rel}")
        continue
    if path.name.casefold().startswith(notice_prefixes):
        errors.append(f"unexpected nested legal notice; review provenance before bundling: {rel}")
    if path.suffix.casefold() not in allowed_suffixes:
        errors.append(f"unreviewed payload file type: {rel}")
        continue
    try:
        content = path.read_text(encoding="utf-8")
        if "\0" in content:
            errors.append(f"binary data in text payload: {rel}")
    except (UnicodeError, OSError):
        errors.append(f"payload is not readable UTF-8 source: {rel}")
if errors:
    for error in errors:
        print(f"error: {error}")
    sys.exit(1)
print("First-party release layout and required policy files passed (not legal clearance).")
