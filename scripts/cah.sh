#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Code Agent Harness (cah)
Usage:
  cah version
  cah status
  cah setup [--harness NAME]... [--all | --managed] (Homebrew)
  cah doctor [--harness NAME]... [--all] [--verbose]
  cah install [--harness NAME]... [--all] [--dry-run]
  cah verify [--harness NAME]... [--all] [--skip-cli-check]
  cah update [--version vX.Y.Z] [--harness NAME]... [--all]
             [--add-to-path | --no-path]
  cah uninstall [--harness NAME]... [--all] [--dry-run]
  cah skills catalog|profiles|profile|plan ... (read-only references)
  cah skills list|check|add|update ...    (optional external skills.sh CLI)

Update defaults to the latest stable release. Update and verify reuse tools
managed by this installation unless an explicit selection is supplied.
Use install to add tools. Homebrew installations use brew upgrade instead
of cah update; use cah setup --managed to refresh links after an upgrade.
Coding-agent applications are separate.
USAGE
}

data_home="$HOME/.local/share"
[ -z "${XDG_DATA_HOME:-}" ] || data_home="$XDG_DATA_HOME"
install_root="${CAH_INSTALL_ROOT:-$data_home/code-agent-harness}"
current="$install_root/current"

case "${1:---help}" in
  --help|-h|help) usage; exit 0 ;;
  *) ;;
esac

command_name="$1"
shift

# The Homebrew wrapper sets these paths to the stable opt prefix, not a keg.
if [ -n "${CAH_HOMEBREW_ROOT:-}" ]; then
  package="$CAH_HOMEBREW_ROOT"
  [ -f "$package/.cah-package-version" ] || { printf 'Invalid Homebrew package.\n' >&2; exit 1; }
  package_version="$(cat "$package/.cah-package-version")"
  case "$command_name" in
    version)
      [ "$#" -eq 0 ] || { usage >&2; exit 2; }
      printf '%s\n' "$package_version"; exit 0 ;;
    setup) exec "$package/scripts/brew-setup.sh" "$@" ;;
    update)
      printf 'Homebrew manages this installation. Run brew upgrade code-agent-harness, then cah setup --managed to refresh configuration links.\n' >&2
      exit 2 ;;
  esac
  if [ ! -L "$current" ] || [ "$(readlink "$current")" != "$package" ]; then
    case "$command_name" in
      status)
        [ "$#" -eq 0 ] || { usage >&2; exit 2; }
        printf 'Installed: %s\nDistribution: Homebrew\nConfiguration: not set up (run cah setup)\n' "$package_version"
        exit 0 ;;
      install) exec "$package/scripts/brew-setup.sh" "$@" ;;
      *) printf 'Homebrew configuration is not active. Run cah setup; do not mix installation channels.\n' >&2; exit 1 ;;
    esac
  fi
fi

if [ ! -L "$current" ] || [ ! -f "$current/scripts/install.sh" ]; then
  printf 'error: Code Agent Harness is not installed at %s\n' "$install_root" >&2
  exit 1
fi

if [ -z "${CAH_HOMEBREW_ROOT:-}" ] && [ -f "$current/.cah-package-version" ]; then
  printf 'This configuration belongs to Homebrew. Invoke the Homebrew cah launcher.\n' >&2
  exit 2
fi

source "$current/scripts/lib/managed-tools.sh"

case "$command_name" in
  version)
    [ "$#" -eq 0 ] || { usage >&2; exit 2; }
    basename "$(readlink "$current")"
    ;;
  status)
    [ "$#" -eq 0 ] || { usage >&2; exit 2; }
    if [ -n "${CAH_HOMEBREW_ROOT:-}" ]; then
      printf 'Installed: %s\nDistribution: Homebrew\n' "$package_version"
    else
      printf 'Installed: %s\n' "$(basename "$(readlink "$current")")"
    fi
    printf 'Directory: %s\n' "$install_root"
    printf 'Configuration: %s\n' "$current"
    managed="$(cah_managed_tools "$current")"
    printf 'Managed tools: %s\n' "${managed:-none}"
    ;;
  doctor) exec "$current/scripts/doctor.sh" "$@" ;;
  install) exec "$current/scripts/install.sh" "$@" ;;
  verify|update)
    explicit=0
    path_option=0
    for arg in "$@"; do
      case "$arg" in
        --all|--harness|--help|-h) explicit=1 ;;
        --add-to-path|--no-path) path_option=1 ;;
      esac
    done
    if [ "$explicit" -eq 0 ]; then
      managed="$(cah_managed_tools "$current")"
      if [ -z "$managed" ]; then
        printf 'No managed tools detected. Use cah install or specify --harness NAME or --all.\n' >&2
        exit 2
      fi
      # Only known, whitespace-free provider IDs are returned by discovery.
      # shellcheck disable=SC2086
      for tool in $managed; do set -- "$@" --harness "$tool"; done
      printf 'Using managed tools: %s\n' "$managed"
    fi
    if [ "$command_name" = update ]; then
      # Updating an installed release should not change shell startup files by default.
      [ "$path_option" -eq 1 ] || set -- "$@" --no-path
      exec "$current/scripts/bootstrap.sh" "$@"
    fi
    exec "$current/scripts/verify.sh" "$@"
    ;;
  uninstall) exec "$current/scripts/uninstall.sh" "$@" ;;
  skills) exec bash "$current/scripts/community-skills.sh" "$@" ;;
  *) usage >&2; exit 2 ;;
esac
