#!/usr/bin/env bash
set -euo pipefail

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
usage() { printf '%s\n' 'Usage: cah setup [--harness NAME]... [--all | --managed]'; }
package="${CAH_HOMEBREW_ROOT:-}"
[ -n "$package" ] && [ -f "$package/.cah-package-version" ] || die 'setup requires the Homebrew package'
root="${CAH_INSTALL_ROOT:-${XDG_DATA_HOME:-$HOME/.local/share}/code-agent-harness}"
current="$root/current"
bin="${CAH_BIN_DIR:-$HOME/.local/bin}"
harness_args=()
has_selection=0
managed_only=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --harness)
      case "${2:-}" in
        claude|codex|opencode|copilot|antigravity) ;;
        *) usage >&2; exit 2 ;;
      esac
      harness_args+=(--harness "$2"); has_selection=1; shift 2 ;;
    --all) harness_args+=(--all); has_selection=1; shift ;;
    --managed) managed_only=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
  esac
done
[ "$managed_only" -eq 0 ] || [ "$has_selection" -eq 0 ] || { usage >&2; exit 2; }

# Fail closed rather than displacing another installation or a standalone launcher.
if [ -e "$current" ] || [ -L "$current" ]; then
  [ -L "$current" ] && [ "$(readlink "$current")" = "$package" ] ||
    die 'another installation owns the current source; uninstall and migrate explicitly first'
fi
if [ -e "$bin/cah" ] || [ -L "$bin/cah" ]; then
  [ "$bin/cah" = "${CAH_HOMEBREW_BIN:-}" ] ||
    die 'an existing local cah launcher may shadow Homebrew; inspect and migrate explicitly first'
fi
if [ "$managed_only" -eq 1 ]; then
  [ -L "$current" ] || die 'no active configuration; run cah setup first'
  source "$package/scripts/lib/managed-tools.sh"
  managed="$(cah_managed_tools "$current")"
  [ -n "$managed" ] || die 'no managed tools; run cah setup to select them'
  # shellcheck disable=SC2086
  for tool in $managed; do harness_args+=(--harness "$tool"); done
  has_selection=1
fi

prompt_checklist() {
  local cursor=0 redraw=0 i key next direction mark pointer count message=""
  local names=(claude codex opencode copilot antigravity)
  local labels=("Claude Code" "Codex" "OpenCode" "GitHub Copilot" "Antigravity")
  local checked=(0 0 0 0 0)
  while :; do
    [ "$redraw" -eq 0 ] || printf '\033[8A'
    printf '\r\033[2KSelect tools:\n'
    for ((i=0; i<5; i++)); do
      pointer=' '; mark=' '
      if [ "$i" -eq "$cursor" ]; then pointer='>'; fi
      if [ "${checked[i]}" -eq 1 ]; then mark='x'; fi
      printf '\r\033[2K %s [%s] %s\n' "$pointer" "$mark" "${labels[i]}"
    done
    printf '\r\033[2KUp/Down: move | Space: toggle | Enter: confirm\n'
    printf '\r\033[2Ka: all/none | Esc or q: cancel%s\n' "$message"
    redraw=1
    message=""
    if ! IFS= read -rsn 1 key; then return 1; fi
    case "$key" in
      $'\033')
        # CSI and SS3 sequences cover standard terminals. A lone Esc cancels.
        if ! IFS= read -rsn 1 -t 1 next; then return 1; fi
        case "$next" in
          '['|'O')
            if ! IFS= read -rsn 1 -t 1 direction; then return 1; fi
            case "$direction" in
              A) cursor=$(((cursor + 4) % 5)) ;;
              B) cursor=$(((cursor + 1) % 5)) ;;
            esac
            ;;
          *) return 1 ;;
        esac
        ;;
      ' ') checked[cursor]=$((1 - checked[cursor])) ;;
      a|A)
        count=0
        for ((i=0; i<5; i++)); do count=$((count + checked[i])); done
        for ((i=0; i<5; i++)); do
          if [ "$count" -eq 5 ]; then checked[i]=0; else checked[i]=1; fi
        done
        ;;
      ''|$'\r')
        count=0
        for ((i=0; i<5; i++)); do
          if [ "${checked[i]}" -eq 1 ]; then
            harness_args+=(--harness "${names[i]}")
            count=$((count + 1))
          fi
        done
        if [ "$count" -gt 0 ]; then
          if [ "$count" -eq 5 ]; then harness_args=(--all); fi
          return 0
        fi
        message=' | Select at least one tool.'
        ;;
      q|Q|$'\004') return 1 ;;
      *) ;;
    esac
  done
}

if [ "$has_selection" -eq 0 ]; then
  [ -t 0 ] && [ -t 1 ] && [ "${TERM:-dumb}" != dumb ] ||
    die 'interactive checklist requires a terminal; use --harness NAME or --all'
  if ! prompt_checklist; then
    printf 'Cancelled; no changes made.\n'
    exit 0
  fi
fi

mkdir -p "$root"
if [ ! -L "$current" ]; then ln -s "$package" "$current"; fi
# Keep the alias even if installation fails partway: backups and partially
# configured paths must remain recoverable through the same source.
"$current/scripts/install.sh" "${harness_args[@]}"
