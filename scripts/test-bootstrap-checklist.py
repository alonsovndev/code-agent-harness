#!/usr/bin/env python3
"""Exercise the public Bash bootstrap checklist via an isolated pseudo-terminal."""
import errno
import os
from pathlib import Path
import pty
import select
import subprocess
import sys
import tempfile
import time

repo, work, downloads = map(Path, sys.argv[1:])
PROMPT = b"a: all/none | Esc or q: cancel"

def run_case(label, keys, expected):
    home = Path(tempfile.mkdtemp(prefix="checklist-", dir=work))
    root = home / "releases"
    env = dict(os.environ, HOME=str(home), TERM="xterm",
               CAH_INSTALL_ROOT=str(root), CAH_BIN_DIR=str(home / "bin"),
               CAH_RELEASE_BASE_URL=downloads.as_uri())
    master, slave = pty.openpty()
    proc = subprocess.Popen(
        ["bash", str(repo / "scripts/bootstrap.sh"), "--version", "v0.1.0", "--no-path"],
        stdin=slave, stdout=slave, stderr=slave, env=env,
    )
    os.close(slave)
    out = bytearray()
    sent = 0
    deadline = time.monotonic() + 60
    try:
        while time.monotonic() < deadline:
            if not select.select([master], [], [], 0.1)[0]:
                if proc.poll() is not None:
                    break
                continue
            try:
                chunk = os.read(master, 65536)
            except OSError as exc:
                if exc.errno == errno.EIO:
                    break
                raise
            if not chunk:
                break
            out.extend(chunk)
            if sent < len(keys) and out.count(PROMPT) > sent:
                os.write(master, keys[sent])
                sent += 1
        else:
            raise AssertionError(f"{label}: terminal timed out: {out.decode(errors='replace')}")
        assert proc.wait(timeout=3) == 0, out.decode(errors="replace")
        assert sent == len(keys), f"{label}: missing key events"
        markers = {
            "claude": ".claude/AGENTS.md",
            "codex": ".codex/AGENTS.md",
            "opencode": ".config/opencode/opencode.jsonc",
            "copilot": ".copilot/agents",
            "antigravity": ".gemini/config/AGENTS.md",
        }
        if not expected:
            assert not root.exists(), f"{label}: cancellation created release files"
        for name, marker in markers.items():
            assert (home / marker).exists() == (name in expected), f"{label}: incorrect {name} state"
        print(f"PASS public checklist: {label}")
    finally:
        os.close(master)
        if proc.poll() is None:
            proc.kill()
            proc.wait()

run_case("choose Claude and Codex", [b" ", b"\x1b[B", b" ", b"\r"], {"claude", "codex"})
run_case("empty Enter, wrap and toggle", [b"\r", b"\x1b[A", b" ", b" ", b"\x1b[B", b" ", b"\r"], {"claude"})
run_case("all tools", [b"a", b"\r"], {"claude", "codex", "opencode", "copilot", "antigravity"})
run_case("clear all and cancel", [b"a", b"a", b" ", b"q"], set())
run_case("escape cancels", [b"\x1b"], set())
