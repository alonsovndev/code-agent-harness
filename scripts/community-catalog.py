#!/usr/bin/env python3
"""Read-only catalog and technology-profile planner for third-party skills.

Requires Python 3 (stdlib only); never invokes skills.sh or writes to disk.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import shlex
import sys

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "catalog/community-skills.json"
NAME = re.compile(r"^[a-z0-9][a-z0-9._-]*$")
SOURCE = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
AGENTS = ("claude", "codex", "opencode", "copilot", "antigravity")
ALIASES = {"claude-code": "claude", "github-copilot": "copilot"}


class CatalogError(ValueError):
    pass


def read_catalog(path: Path = CATALOG) -> tuple[dict, dict, dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    if data.get("schema_version") != 1:
        raise CatalogError("unsupported catalog schema")
    entries = {}
    for item in data["skills"]:
        ident, source, skill = (item[k] for k in ("id", "source", "skill"))
        if not NAME.fullmatch(ident) or not NAME.fullmatch(skill) or not SOURCE.fullmatch(source):
            raise CatalogError(f"invalid skill reference: {ident}")
        if ident in entries:
            raise CatalogError(f"duplicate skill id: {ident}")
        if item["url"] != f"https://skills.sh/{source}/{skill}":
            raise CatalogError(f"unexpected upstream URL: {ident}")
        if item["recommended_scope"] not in ("global", "project"):
            raise CatalogError(f"invalid recommended scope: {ident}")
        if (ROOT / "skills" / skill).is_dir() or (ROOT / "adapters/codex/skills" / skill).is_dir():
            raise CatalogError(f"first-party name collision: {skill}")
        entries[ident] = item

    profiles = {}
    for profile in data["profiles"]:
        ident = profile["id"]
        if not NAME.fullmatch(ident) or ident in profiles:
            raise CatalogError(f"invalid or duplicate profile: {ident}")
        ids = profile["skill_ids"]
        if not ids or len(set(ids)) != len(ids) or any(x not in entries for x in ids):
            raise CatalogError(f"profile references invalid skills: {ident}")
        profiles[ident] = profile
    return data, entries, profiles


def valid_agent(value: str) -> str:
    mapped = ALIASES.get(value, value)
    if mapped not in AGENTS:
        raise argparse.ArgumentTypeError(f"unsupported agent: {value}")
    return mapped


def arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(prog="cah skills", description="Read-only third-party skill catalog and install plans")
    sub = parser.add_subparsers(dest="action", required=True)
    sub.add_parser("catalog", help="List curated references")
    sub.add_parser("profiles", help="List available technology profiles")
    detail = sub.add_parser("profile", help="Show a technology profile")
    detail.add_argument("name")
    plan = sub.add_parser("plan", help="Print reviewable install commands; never execute them")
    plan.add_argument("name")
    plan.add_argument("--agent", action="append", type=valid_agent, required=True)
    plan.add_argument("--scope", choices=("global", "project"), help="Override recommended scope for all planned skills")
    return parser.parse_args()


def main() -> int:
    opts = arguments()
    data, skills, profiles = read_catalog()

    print(f"Third-party skill references (listing verified {data['verified_listing_date']}; not security audited)")
    if opts.action == "catalog":
        for item in skills.values():
            print(f"  {item['id']:<29} {item['recommended_scope']:<7} {item['source']}")
            print(f"    {item['url']}")
    elif opts.action == "profiles":
        for profile in profiles.values():
            print(f"  {profile['id']:<12} {profile['description']}")
    else:
        if opts.name not in profiles:
            raise CatalogError(f"unknown profile '{opts.name}'; use 'cah skills profiles'")
        profile = profiles[opts.name]
        print(f"Profile: {profile['id']} — {profile['description']}")
        for ident in profile["skill_ids"]:
            item = skills[ident]
            print(f"  {ident} ({item['recommended_scope']}): {item['description']}")
            print(f"    {item['url']}")
        if opts.action == "plan":
            seen_agents = list(dict.fromkeys(opts.agent))
            print("\nSuggested commands (review before executing; no installation performed):")
            for ident in profile["skill_ids"]:
                item = skills[ident]
                scope = opts.scope or item["recommended_scope"]
                cmd = ["cah", "skills", "add", item["source"], "--skill", item["skill"], f"--{scope}"]
                for agent in seen_agents:
                    cmd.extend(("--agent", agent))
                print("  " + shlex.join(cmd))
            print("For --project commands, run from the target application's directory, not the harness checkout.")
    print("Inspect upstream code, scripts, licenses, permissions and audit findings before installing.")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (CatalogError, ValueError, KeyError, OSError, json.JSONDecodeError) as error:
        print(f"error: {error}", file=sys.stderr)
        sys.exit(2)
