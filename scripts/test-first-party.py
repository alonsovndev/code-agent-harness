#!/usr/bin/env python3
"""Regression checks for the first-party release layout guard."""
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parent.parent
guard = root / "scripts/check-first-party.py"
required = ("LICENSE", "THIRD_PARTY_NOTICES.md", "CONTENT_PROVENANCE.md", "PRIVACY.md", "SECURITY.md")

with tempfile.TemporaryDirectory() as tmp:
    fixture = Path(tmp)
    for name in required:
        (fixture / name).write_text("fixture policy\n", encoding="utf-8")
    skill = fixture / "skills/original/SKILL.md"
    skill.parent.mkdir(parents=True)
    skill.write_text("# Original fixture\n", encoding="utf-8")

    def check(expected: bool, message: str = "") -> None:
        result = subprocess.run([sys.executable, str(guard), str(fixture)], capture_output=True, text=True)
        assert (result.returncode == 0) == expected, result.stdout + result.stderr
        if message:
            assert message in result.stdout, result.stdout + result.stderr

    check(True)
    for relative, content, message in [
        ("skills/ui-polish/animation.md", b"# old adaptation", "historical external content"),
        ("skills/vendor/LICENSE.md", b"license", "unexpected nested legal notice"),
        ("agents/vendor/plugin.dll", b"binary", "unreviewed payload file type"),
        ("skills/vendor/SKILL.md", b"\x00\xff", "payload is not readable UTF-8"),
    ]:
        candidate = fixture / relative
        candidate.parent.mkdir(parents=True, exist_ok=True)
        candidate.write_bytes(content)
        check(False, message)
        candidate.unlink()
    (fixture / "PRIVACY.md").unlink()
    check(False, "required release policy file missing")
    (fixture / "PRIVACY.md").write_text("fixture policy\n", encoding="utf-8")
    check(True)
print("First-party layout guard regression tests passed.")
