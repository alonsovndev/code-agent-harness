#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '%s\n' 'Usage: cah doctor [--harness NAME]... [--all] [--verbose]'
}
data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
root="${CAH_INSTALL_ROOT:-$data_home/code-agent-harness}"
current="$root/current"
bin="${CAH_BIN_DIR:-$HOME/.local/bin}"
supported='claude codex opencode copilot antigravity'
selected=''
verbose=0
all=0
failures=0
warnings=0

add_tool() {
  case " $selected " in
    *" $1 "*) ;;
    *) selected="${selected:+$selected }$1" ;;
  esac
}
while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      case "${2:-}" in
        claude|codex|opencode|copilot|antigravity) add_tool "$2" ;;
        *) usage >&2; exit 2 ;;
      esac
      shift 2 ;;
    --all) all=1; shift ;;
    --verbose) verbose=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done

printf 'Code Agent Harness doctor (read-only)\n'
printf 'Platform: %s\n' "$(uname -s)"
if [ ! -L "$current" ] || [ ! -f "$current/scripts/verify.sh" ] ||
   [ ! -f "$current/scripts/lib/managed-tools.sh" ]; then
  printf 'FAIL active release missing or incomplete: %s\nReview the public bootstrap and reinstall the intended release.\n' "$current"
  exit 1
fi
if [ -n "${CAH_HOMEBREW_ROOT:-}" ]; then
  printf 'Installed: %s\nDistribution: Homebrew\n' "$(cat "$CAH_HOMEBREW_ROOT/.cah-package-version")"
else
  printf 'Installed: %s\n' "$(basename "$(readlink "$current")")"
fi
printf 'Configuration: %s\n' "$current"
source "$current/scripts/lib/managed-tools.sh"
managed="$(cah_managed_tools "$current")"
printf 'Managed tools: %s\n' "${managed:-none}"
if [ "$all" -eq 1 ]; then selected="$supported"; fi
if [ -z "$selected" ]; then selected="$managed"; fi

resolved="$(command -v cah || true)"
if { [ -n "${CAH_HOMEBREW_ROOT:-}" ] && [ "$resolved" = "${CAH_HOMEBREW_BIN:-}" ]; } ||
   { [ "$resolved" = "$bin/cah" ] && [ -L "$bin/cah" ] &&
     [ "$(readlink "$bin/cah")" = "$current/scripts/cah.sh" ]; }; then
  printf 'PASS cah launcher on PATH\n'
else
  printf 'WARN cah launcher not resolved to %s; inspect PATH or invoke the managed launcher directly.\n' "${CAH_HOMEBREW_BIN:-$bin/cah}"
  warnings=$((warnings + 1))
fi

for command in git python3 skills; do
  if command -v "$command" >/dev/null 2>&1; then
    printf 'INFO optional %s: available\n' "$command"
  else
    printf 'INFO optional %s: not found (some workflows may require it)\n' "$command"
  fi
done

if [ -z "$selected" ]; then
  printf 'FAIL No managed tools detected. Use cah install --harness NAME, or select a tool explicitly for diagnosis.\n'
  failures=$((failures + 1))
fi
# Provider identifiers are fixed, whitespace-free names.
# shellcheck disable=SC2086
for tool in $supported; do
  case " $selected " in
    *" $tool "*) ;;
    *)
      case " $managed " in
        *" $tool "*) printf 'INFO %s: not selected\n' "$tool" ;;
        *) printf 'INFO %s: not managed\n' "$tool" ;;
      esac
      continue ;;
  esac
  cli="$tool"
  [ "$tool" != antigravity ] || cli=agy
  if command -v "$cli" >/dev/null 2>&1; then
    printf 'PASS %s executable (%s)\n' "$tool" "$cli"
  else
    printf 'FAIL %s executable (%s) not found on PATH; install the vendor CLI separately.\n' "$tool" "$cli"
    failures=$((failures + 1))
  fi
  if details="$("$current/scripts/verify.sh" --harness "$tool" --skip-cli-check 2>&1)"; then
    printf 'PASS %s configuration\n' "$tool"
    if [[ "$details" == *"Verification passed with warnings."* ]]; then
      printf 'WARN %s verifier reported optional checks; use --verbose for details.\n' "$tool"
      warnings=$((warnings + 1))
    fi
    if [ "$verbose" -eq 1 ]; then printf '%s\n' "$details"; fi
  else
    printf 'FAIL %s configuration\n' "$tool"
    # Keep the default report concise: show failed checks, not successful paths.
    if [ "$verbose" -eq 1 ]; then printf '%s\n' "$details"
    else
      printf '%s\n' "$details" | awk '/^(missing|wrong|unexpected|stale|invalid|error:|Verification found issues)/'
    fi
    printf 'Use --verbose for full details; preserve local edits before reinstalling %s.\n' "$tool"
    failures=$((failures + 1))
  fi
done

if [ "$failures" -gt 0 ]; then
  printf 'Doctor: %d blocking issue(s), %d warning group(s).\n' "$failures" "$warnings"
  exit 1
fi
printf 'Doctor: no blocking issues (%d warning group(s)).\n' "$warnings"
