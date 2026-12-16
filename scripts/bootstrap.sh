#!/usr/bin/env bash
set -euo pipefail

# Installs a checksummed release archive without Git or a repository checkout.
usage() {
  cat <<'USAGE'
Usage: bootstrap.sh [--version vX.Y.Z] [--harness NAME]... [--all]
                    [--add-to-path | --no-path]

Downloads a Code Agent Harness GitHub Release, verifies its SHA-256 checksum,
and configures selected coding-agent tools. Omit --version for the latest
stable GitHub Release. Requires curl, tar, and sha256sum (or shasum).
With no tool selection, an interactive terminal shows a checklist; scripts must
specify --harness or --all. PATH changes are optional and require consent.
USAGE
}

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

version=""
version_given=0
path_choice=""
harness_args=()
has_selection=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --version)
      [ "$#" -ge 2 ] || die "--version requires an argument"
      [ "$version_given" -eq 0 ] || die 'specify --version only once'
      version="$2"
      version_given=1
      shift 2
      ;;
    --harness)
      [ "$#" -ge 2 ] || die "--harness requires an argument"
      case "$2" in
        claude|codex|opencode|copilot|antigravity) ;;
        *) die "unsupported harness: $2" ;;
      esac
      harness_args+=(--harness "$2")
      has_selection=1
      shift 2
      ;;
    --all) harness_args+=(--all); has_selection=1; shift ;;
    --add-to-path|--no-path)
      [ -z "$path_choice" ] || die 'specify only one PATH option'
      path_choice="$1"; shift ;;
    --help|-h) usage; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

valid_version() { [[ "$1" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; }
if [ "$version_given" -eq 1 ]; then
  valid_version "$version" || die 'version must be in the form vX.Y.Z'
fi

# Choose tools before any download or installation; cancellation is read-only.
# Standalone and compatible with the Bash 3.2 shipped on macOS.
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

for program in curl tar mktemp awk; do
  command -v "$program" >/dev/null 2>&1 || die "missing prerequisite: $program"
done
if ! command -v sha256sum >/dev/null 2>&1 &&
   ! command -v shasum >/dev/null 2>&1; then
  die "missing SHA-256 utility (sha256sum or shasum)"
fi

base_url="${CAH_RELEASE_BASE_URL:-https://github.com/alonsovndev/code-agent-harness/releases/download}"
if [ "$version_given" -eq 0 ]; then
  # The official latest-release redirect excludes drafts/prereleases. Offline
  # fixtures use a local latest.txt rather than making an external request.
  case "$base_url" in
    file://*) version="$(curl -fsSL "$base_url/latest.txt")" || die "cannot resolve fixture latest version" ;;
    https://github.com/alonsovndev/code-agent-harness/releases/download)
      latest_url="$(curl -fsSL --retry 2 --connect-timeout 10 --max-time 30 -o /dev/null -w '%{url_effective}' https://github.com/alonsovndev/code-agent-harness/releases/latest)" ||
        die "cannot resolve the latest release; try --version vX.Y.Z"
      case "$latest_url" in
        https://github.com/alonsovndev/code-agent-harness/releases/tag/*) version="${latest_url##*/}" ;;
        *) die "unexpected latest release URL; specify --version explicitly" ;;
      esac
      [ "$latest_url" = "https://github.com/alonsovndev/code-agent-harness/releases/tag/$version" ] || die "unexpected latest release URL"
      ;;
    *) die "custom release sources require --version" ;;
  esac
  valid_version "$version" || die "latest release is not a stable vX.Y.Z tag; specify --version"
  printf 'Latest stable release: %s\n' "$version"
fi

data_home="$HOME/.local/share"
[ -z "${XDG_DATA_HOME:-}" ] || data_home="$XDG_DATA_HOME"
install_root="${CAH_INSTALL_ROOT:-$data_home/code-agent-harness}"
bin_dir="${CAH_BIN_DIR:-$HOME/.local/bin}"
releases_dir="$install_root/releases"
release_dir="$releases_dir/$version"
current="$install_root/current"
# Never replace a Homebrew or other external package's active source.
if [ -L "$current" ]; then
  case "$(readlink "$current")" in
    "$releases_dir"/v*) ;;
    *) die 'active source is not a standalone release; use its package manager or explicitly migrate first' ;;
  esac
fi
cli_link="$bin_dir/cah"
cli_source="$current/scripts/cah.sh"

# Never replace a user's unrelated executable.
if [ -e "$cli_link" ] || [ -L "$cli_link" ]; then
  if [ ! -L "$cli_link" ] || [ "$(readlink "$cli_link")" != "$cli_source" ]; then
    die "refusing to replace existing CLI path: $cli_link"
  fi
fi
if [ -e "$current" ] && [ ! -L "$current" ]; then
  die "refusing to replace non-symlink: $current"
fi

mkdir -p "$releases_dir" "$bin_dir"

if [ ! -d "$release_dir" ]; then
  file="code-agent-harness-$version.tar.gz"
  tmp="$(mktemp -d)"
  stage="$(mktemp -d "$install_root/.stage.XXXXXX")"
  cleanup() { rm -rf "$tmp" "$stage"; }
  trap cleanup EXIT

  printf 'Downloading %s from %s\n' "$file" "$base_url/$version"
  curl -fsSL --retry 2 "$base_url/$version/$file" -o "$tmp/$file"
  curl -fsSL --retry 2 "$base_url/$version/$file.sha256" -o "$tmp/$file.sha256"

  expected="$(tr -d '[:space:]' < "$tmp/$file.sha256")"
  printf '%s\n' "$expected" | grep -Eq '^[a-fA-F0-9]{64}$' ||
    die "invalid checksum format"
  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "$tmp/$file" | awk '{print $1}')"
  else
    actual="$(shasum -a 256 "$tmp/$file" | awk '{print $1}')"
  fi
  [ "$actual" = "$expected" ] || die "SHA-256 mismatch: archive rejected"

  # Only extract files beneath the expected top-level directory.
  if ! tar -tzf "$tmp/$file" | awk -v prefix="code-agent-harness-$version/" '
    index($0, prefix) != 1 || $0 ~ /(^|\/)\.\.(\/|$)/ { bad = 1 }
    END { if (NR == 0 || bad) exit 1 }
  '; then
    die "archive layout rejected"
  fi
  tar -xzf "$tmp/$file" -C "$stage" --strip-components=1
  [ -f "$stage/scripts/install.sh" ] || die "archive is missing installer"
  [ -f "$stage/scripts/cah.sh" ] || die "archive is missing CLI"
  [ -f "$stage/scripts/bootstrap.sh" ] || die "archive is missing bootstrap"
  mv "$stage" "$release_dir"
  trap - EXIT
  rm -rf "$tmp"
else
  [ -f "$release_dir/scripts/install.sh" ] || die "existing release directory is incomplete: $release_dir"
fi

previous_target=""
[ ! -L "$current" ] || previous_target="$(readlink "$current")"
next="$install_root/.current-next-$$"
ln -s "$release_dir" "$next"
[ ! -L "$current" ] || unlink "$current"
mv "$next" "$current"

if ! "$current/scripts/install.sh" "${harness_args[@]}"; then
  unlink "$current"
  if [ -n "$previous_target" ]; then
    ln -s "$previous_target" "$current"
  fi
  die "configuration failed; previous release pointer restored"
fi

[ -L "$cli_link" ] || ln -s "$cli_source" "$cli_link"
printf '\nInstalled Code Agent Harness %s\n' "$version"
printf 'CLI: %s\n' "$cli_link"
printf 'Run: %s verify --harness NAME\n' "$cli_link"
# PATH setup is separate from installation and never required for success.
# Literal shell expressions are written to the user's profile, not expanded now.
# shellcheck disable=SC2016
configure_path() {
  local profile="" answer="" path_line='case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac # Code Agent Harness'
  if [ "$path_choice" != --add-to-path ]; then
    case ":$PATH:" in *":$bin_dir:"*) return 0 ;; esac
  fi
  if [ -z "$path_choice" ] && [ -t 0 ] && [ -t 1 ]; then
    printf 'Add %s to PATH for future terminals? [y/N] ' "$bin_dir"
    if IFS= read -r answer; then
      case "$answer" in y|Y|yes|YES) path_choice=--add-to-path ;; esac
    fi
  fi
  if [ "$path_choice" = --add-to-path ] && [ "$bin_dir" = "$HOME/.local/bin" ]; then
    case "$(basename "${SHELL:-unknown}")" in
      zsh)
        if [ -z "${ZDOTDIR:-}" ] || [ "$ZDOTDIR" = "$HOME" ]; then profile="$HOME/.zshrc"; fi ;;
      bash)
        if [ "$(uname -s)" = Darwin ]; then
          if [ -e "$HOME/.bash_profile" ]; then profile="$HOME/.bash_profile"
          elif [ -e "$HOME/.bash_login" ]; then profile="$HOME/.bash_login"
          elif [ -e "$HOME/.profile" ]; then profile="$HOME/.profile"
          else profile="$HOME/.bash_profile"; fi
        else profile="$HOME/.bashrc"; fi ;;
    esac
    if [ -n "$profile" ] && [ ! -L "$profile" ] && { [ ! -e "$profile" ] || [ -f "$profile" ]; }; then
      if [ -f "$profile" ] && grep -Fxq "$path_line" "$profile"; then
        printf 'PATH already configured in %s\n' "$profile"
        printf 'Open a new terminal, or run: export PATH="$HOME/.local/bin:$PATH"\n'
        return 0
      fi
      if printf '\n%s\n' "$path_line" >> "$profile"; then
        printf 'PATH added to %s. Open a new terminal, or run: export PATH="$HOME/.local/bin:$PATH"\n' "$profile"
        return 0
      fi
    fi
    printf 'Note: could not safely configure this shell profile automatically.\n' >&2
  fi
  case ":$PATH:" in
    *":$bin_dir:"*) ;;
    *) printf 'Note: add %s to PATH to use the cah command directly.\n' "$bin_dir" ;;
  esac
}
configure_path
