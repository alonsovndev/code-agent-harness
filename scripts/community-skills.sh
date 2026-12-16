#!/usr/bin/env bash
set -euo pipefail

# Explicit, opt-in bridge to the independent skills.sh CLI.
# This script never installs the CLI itself or writes to first-party skills.
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  cat <<'USAGE'
Usage:
  cah skills catalog
  cah skills profiles
  cah skills profile NAME
  cah skills plan NAME --agent NAME [--agent NAME]... [--scope global|project]
  cah skills list --global|--project [--agent NAME]...
  cah skills check
  cah skills add SOURCE --skill NAME --global|--project --agent NAME [--agent NAME]... [--dry-run]
  cah skills update NAME --global|--project [--dry-run]

Agent names: claude, codex, opencode, copilot, antigravity
Aliases accepted: claude-code, github-copilot.
Source and skill selection are explicit; third-party installs are never automatic.
The independent 'skills' executable must be installed separately.
USAGE
}

die() { printf 'error: %s\n' "$*" >&2; exit 2; }

map_agent() {
  case "$1" in
    claude|claude-code) printf '%s' claude-code ;;
    codex) printf '%s' codex ;;
    opencode) printf '%s' opencode ;;
    copilot|github-copilot) printf '%s' github-copilot ;;
    antigravity) printf '%s' antigravity ;;
    *) die "unsupported agent: $1" ;;
  esac
}

is_first_party_name() {
  local name="$1"
  [ -d "$repo_root/skills/$name" ] ||
    [ -d "$repo_root/adapters/codex/skills/$name" ]
}

[ "$#" -gt 0 ] || { usage >&2; exit 2; }
case "$1" in
  --help|-h|help) usage; exit 0 ;;
  catalog|profiles|profile|plan)
    command -v python3 >/dev/null 2>&1 ||
      { printf 'error: catalog commands require Python 3 (standard library only)\n' >&2; exit 1; }
    exec python3 "$repo_root/scripts/community-catalog.py" "$@"
    ;;
  list|check|add|update) action="$1"; shift ;;
  *) die "unknown skills action: $1" ;;
esac

scope=""
source_name=""
skill_name=""
agents=()
agent_count=0
dry_run=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --global|--project)
      [ -z "$scope" ] || die "specify exactly one scope: --global or --project"
      scope="$1"
      shift ;;
    --agent)
      [ "$action" = list ] || [ "$action" = add ] || die "--agent only applies to list or add"
      [ "$#" -gt 1 ] || die "--agent requires a name"
      agents+=("$(map_agent "$2")")
      agent_count=$((agent_count + 1))
      shift 2 ;;
    --skill)
      [ "$action" = add ] || die "--skill only applies to add"
      [ "$#" -gt 1 ] || die "--skill requires a name"
      [ -z "$skill_name" ] || die "only one skill may be added at a time"
      skill_name="$2"
      shift 2 ;;
    --dry-run)
      [ "$action" = add ] || [ "$action" = update ] || die "--dry-run only applies to add or update"
      dry_run=1
      shift ;;
    -*)
      die "unknown option: $1" ;;
    *)
      [ "$action" = add ] || [ "$action" = update ] || die "unexpected positional argument: $1"
      [ -z "$source_name" ] || die "only one source or skill may be specified"
      source_name="$1"
      shift ;;
  esac
done

args=()
case "$action" in
  list)
    [ -n "$scope" ] || die "list requires --global or --project"
    args=(list)
    [ "$scope" != --global ] || args+=(-g)
    if [ "$agent_count" -gt 0 ]; then
      for agent in "${agents[@]}"; do args+=(-a "$agent"); done
    fi
    ;;
  check)
    [ -z "$scope" ] || die "check uses the upstream CLI's read-only default scope"
    [ "$agent_count" -eq 0 ] || die "check does not accept --agent"
    args=(check)
    ;;
  add)
    [ -n "$scope" ] || die "add requires --global or --project"
    [ -n "$source_name" ] || die "add requires a source"
    [ -n "$skill_name" ] || die "add requires --skill NAME"
    [ "$agent_count" -gt 0 ] || die "add requires at least one --agent NAME"
    case "$source_name" in -*) die "invalid source name" ;; esac
    args=(add "$source_name" --skill "$skill_name")
    [ "$scope" != --global ] || args+=(-g)
    [ "$scope" != --project ] || args+=(-p)
    # macOS ships Bash 3.2: an empty array expansion fails under nounset.
    # This branch is guarded by agent_count, so the expansion is always nonempty.
    for agent in "${agents[@]}"; do args+=(-a "$agent"); done
    args+=(--audit)
    ;;
  update)
    [ -n "$scope" ] || die "update requires --global or --project"
    [ -n "$source_name" ] || die "update requires an explicit skill name"
    [ "$agent_count" -eq 0 ] || die "update does not accept --agent"
    skill_name="$source_name"
    args=(update "$skill_name")
    [ "$scope" != --global ] || args+=(-g)
    [ "$scope" != --project ] || args+=(-p)
    ;;
esac

if [ -n "$skill_name" ]; then
  [[ "$skill_name" =~ ^[a-z0-9][a-z0-9._-]*$ ]] ||
    die "skill name must be a literal lowercase name (no wildcards): $skill_name"
  if is_first_party_name "$skill_name"; then
    die "refusing to manage first-party skill '$skill_name' through skills.sh"
  fi
fi

if [ "$dry_run" -eq 1 ]; then
  printf 'Would run third-party CLI: skills'
  printf ' %q' "${args[@]}"
  printf '\n'
  exit 0
fi

if ! command -v skills >/dev/null 2>&1; then
  printf 'error: skills.sh CLI not found; install it separately (Node.js 22.20+): npm install -g skills\n' >&2
  exit 1
fi

if [ "$action" = add ] || [ "$action" = update ]; then
  printf 'Third-party operation: review source, license, scripts, permissions and any audit findings.\n' >&2
fi

exec skills "${args[@]}"
