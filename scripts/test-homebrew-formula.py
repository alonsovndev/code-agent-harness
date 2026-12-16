#!/usr/bin/env python3
"""Offline checks for pinned package metadata and Homebrew ownership."""
from pathlib import Path
import subprocess
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
render = [sys.executable, str(root / "scripts/render-homebrew-formula.py")]
formula = subprocess.check_output(render + ["--version", "v9.8.7", "--sha256", "a" * 64], text=True)
assert '/v9.8.7/code-agent-harness-v9.8.7.tar.gz"' in formula
assert 'version "9.8.7"' in formula and 'sha256 "' + "a" * 64 + '"' in formula
assert 'opt_libexec' in formula and '(bin/"cah")' in formula
assert 'def post_install' not in formula and 'system ' not in formula
assert 'cah-setup' not in formula
assert '@TAG@' not in formula and '@SHA256@' not in formula
for tag, checksum in [("v1.2.3-beta", "a"*64), ("../bad", "a"*64), ("v1.2.3", "b"*63), ("v1.2.3", "x"*64)]:
    result = subprocess.run(render + ["--version", tag, "--sha256", checksum], capture_output=True)
    assert result.returncode == 2 and not result.stdout
# Keep the standalone and packaged checklist interaction identical.
bootstrap = (root / "scripts/bootstrap.sh").read_text()
setup = (root / "scripts/brew-setup.sh").read_text()
def checklist(text):
    return text.split("prompt_checklist() {", 1)[1].split("\n}\n", 1)[0]
assert checklist(bootstrap) == checklist(setup)
print("PASS Homebrew formula and checklist contracts")
