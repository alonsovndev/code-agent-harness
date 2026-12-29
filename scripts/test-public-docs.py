#!/usr/bin/env python3
"""Check the public landing page for broken local links, diagrams and stale command count.

Uses the Python standard library. No network, model calls or external binaries.
"""
from __future__ import annotations

from pathlib import Path
import re
import sys
from urllib.parse import unquote
from xml.etree import ElementTree as ET

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
public_pages = [
    "README.md",
    "THIRD_PARTY_NOTICES.md",
    "CONTENT_PROVENANCE.md",
    "PRIVACY.md",
    "SECURITY.md",
    "CONTRIBUTING.md",
    "docs/quickstart.md",
    "docs/homebrew.md",
    "docs/troubleshooting.md",
    "docs/setup-and-replication.md",
    "docs/releasing.md",
    "docs/windows.md",
    "docs/winget.md",
    "docs/architecture-overview.md",
    "docs/web-workflows.md",
    "docs/backend-workflows.md",
    "docs/mobile-workflows.md",
    "docs/planning-workflows.md",
    "docs/example-workflows.md",
    "docs/social-launch-kit.md",
]
required_images = ["assets/hero.svg", "assets/architecture.svg", "assets/workflow.svg"]

for rel in required_images:
    path = root / rel
    assert path.is_file(), f"missing original graphic: {rel}"
    document = ET.parse(path).getroot()
    assert document.tag.endswith("svg"), f"invalid SVG document: {rel}"
    ns = {"s": "http://www.w3.org/2000/svg"}
    assert document.find("s:title", ns) is not None, f"SVG title missing: {rel}"
    assert document.find("s:desc", ns) is not None, f"SVG description missing: {rel}"
    print(f"PASS original accessible diagram: {rel}")

link_pattern = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
for rel in public_pages:
    page = root / rel
    content = page.read_text(encoding="utf-8")
    for url in link_pattern.findall(content):
        destination = url.strip().split("#", 1)[0]
        if not destination or destination.startswith(("https://", "http://", "mailto:")):
            continue
        file_path = (page.parent / unquote(destination)).resolve()
        assert file_path.is_relative_to(root.resolve()), f"link escapes repository: {rel} -> {url}"
        assert file_path.exists(), f"broken local Markdown link: {rel} -> {url}"
    print(f"PASS internal links: {rel}")

readme = (root / "README.md").read_text(encoding="utf-8")
count = len(list((root / "commands/claude").glob("*.md")))
assert count >= 27, f"expected canonical commands missing: {count}"
assert f"{count} canonical commands" in readme or f"{count} canonical workflows" in readme, (
    f"README command count is outdated; expected {count} canonical commands/workflows"
)
assert "(https://github.com/alonsovndev/code-agent-harness/releases/latest)" in readme, (
    "latest release link missing"
)
assert "Use a package manager only when it offers a published release." in readme, (
    "package release availability guidance missing"
)
assert "If the package is unavailable" in readme and "standalone release bootstrap" in readme, (
    "package-unavailable installation fallback missing"
)
for rel in public_pages:
    content = (root / rel).read_text(encoding="utf-8")
    assert not re.search(r"github\.com/alonsovndev/code-agent-harness/releases/(?:tag|download)/v0\.(?:1\.[01]|2\.0|3\.[01])(?:[/\s)\"]|$)", content), f"{rel}: historical release URL is no longer available"
for rel in ["README.md", "docs/quickstart.md", "docs/homebrew.md"]:
    content = (root / rel).read_text(encoding="utf-8")
    for command in ["brew install alonsovndev/tap/code-agent-harness", "cah setup", "brew upgrade code-agent-harness", "cah setup --managed", "cah uninstall --all", "brew uninstall code-agent-harness"]:
        assert command in content, f"{rel}: missing Homebrew lifecycle command {command}"
    assert "Once the first Homebrew formula has been published" not in content, f"{rel}: stale Homebrew release status"
print("PASS Homebrew documentation lifecycle")
assert "release has not been published yet" not in readme, "stale unpublished release status"
assert "main/scripts/bootstrap.sh" in readme and "main/scripts/windows/bootstrap.ps1" in readme, "no-clone installation examples missing"
assert "assets/hero.svg" in readme and "assets/workflow.svg" in readme, (
    "README must have visible original image and diagram"
)
assert "merge the command-series PRs" not in readme.lower(), "obsolete merged-PR instructions"
print(f"Public docs passed: {count} commands; {len(public_pages)} pages; {len(required_images)} diagrams.")
