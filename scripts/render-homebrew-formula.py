#!/usr/bin/env python3
"""Render a Homebrew formula for a checksummed stable release."""
import argparse
import re
from pathlib import Path

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", required=True)
    parser.add_argument("--sha256", required=True)
    args = parser.parse_args()
    if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+", args.version):
        parser.error("version must be a stable vX.Y.Z tag")
    if not re.fullmatch(r"[a-fA-F0-9]{64}", args.sha256):
        parser.error("sha256 must be exactly 64 hexadecimal characters")
    template = Path(__file__).resolve().parents[1] / "packaging/homebrew/code-agent-harness.rb.in"
    text = template.read_text(encoding="utf-8")
    for token, value in {"@TAG@": args.version, "@VERSION@": args.version[1:], "@SHA256@": args.sha256.lower()}.items():
        if token not in text:
            parser.error(f"missing template token {token}")
        text = text.replace(token, value)
    print(text, end="")

if __name__ == "__main__":
    main()
