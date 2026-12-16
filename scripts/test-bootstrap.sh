#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/cah-bootstrap-test.XXXXXX")"
work="$(cd "$work" && pwd)" # macOS TMPDIR sometimes ends in a slash
trap 'rm -rf "$work"' EXIT

home="$work/home"
fake_bin="$work/bin"
install_root="$work/data/code-agent-harness"
downloads="$work/downloads"
log="$work/test.log"
mkdir -p "$home/.codex" "$home/.agents" "$fake_bin" "$downloads"
printf 'previous Codex user config\n' > "$home/.codex/AGENTS.md"
mkdir -p "$home/.agents/skills/impeccable"
printf 'external user skill\n' > "$home/.agents/skills/impeccable/SKILL.md"

# No provider is contacted. The verifier only checks whether it exists.
printf '#!/usr/bin/env bash\nexit 0\n' > "$fake_bin/codex"
printf '#!/usr/bin/env bash\nexit 0\n' > "$fake_bin/claude"
chmod +x "$fake_bin/codex" "$fake_bin/claude"

make_archive() {
  local version="$1"
  local folder="$work/code-agent-harness-$version"
  local target="$downloads/$version"
  mkdir -p "$folder" "$target"
  tar -C "$repo_root" --exclude .git -cf - . | tar -C "$folder" -xf -
  local file="code-agent-harness-$version.tar.gz"
  tar -C "$work" -czf "$target/$file" "code-agent-harness-$version"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target/$file" | awk '{print $1}' > "$target/$file.sha256"
  else
    shasum -a 256 "$target/$file" | awk '{print $1}' > "$target/$file.sha256"
  fi
}

run_fixture() {
  env HOME="$home" PATH="$fake_bin:$PATH" SHELL=/bin/zsh ZDOTDIR="$home" \
    CAH_INSTALL_ROOT="$install_root" \
    CAH_BIN_DIR="$home/.local/bin" \
    CAH_RELEASE_BASE_URL="file://$downloads" \
    GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 \
    "$@" > "$log" 2>&1
}

assert() {
  local label="$1"
  shift
  if "$@"; then
    printf 'PASS %s\n' "$label"
  else
    printf 'FAIL %s\n' "$label" >&2
    cat "$log" >&2
    exit 1
  fi
}

assert_failure() {
  local label="$1"
  shift
  if "$@" > "$log" 2>&1; then
    printf 'FAIL %s: unexpectedly succeeded\n' "$label" >&2
    exit 1
  fi
  printf 'PASS %s\n' "$label"
}

make_archive v0.1.0
make_archive v0.1.1
python3 "$repo_root/scripts/test-bootstrap-checklist.py" "$repo_root" "$work" "$downloads"
printf '%s\n' v0.1.0 > "$downloads/latest.txt"

assert_failure 'noninteractive bootstrap requires explicit tool choice' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --no-path
assert_failure 'conflicting PATH choices are rejected' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --harness codex --no-path --add-to-path
assert 'rejections do not create the release root' test ! -e "$install_root"

assert 'install from local release without cloning' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --harness codex --no-path
assert 'latest stable release is resolved without a version' grep -Fq 'Latest stable release: v0.1.0' "$log"
assert 'explicit opt-out leaves shell profile untouched' test ! -e "$home/.zshrc"
assert 'command is installed' test -L "$home/.local/bin/cah"
assert 'managed path points at chosen release' test "$(readlink "$install_root/current")" = "$install_root/releases/v0.1.0"
assert 'installed provider paths use a stable current alias' \
  test "$(readlink "$home/.codex/AGENTS.md")" = "$install_root/current/instructions/AGENTS.md"
assert 'version reports the installed tag' \
  test "$(run_fixture "$home/.local/bin/cah" version; cat "$log")" = "v0.1.0"
assert 'verification runs against installed content' \
  run_fixture "$home/.local/bin/cah" verify --harness codex
assert 'release-installed CLI shows read-only community catalog' \
  run_fixture "$home/.local/bin/cah" skills catalog
assert 'catalog metadata is included in release archives' \
  grep -Fq 'pbakaus/impeccable' "$log"

assert 'reinstall preserves the selected managed link' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --version v0.1.0 --harness codex
printf '# existing shell configuration\n' > "$home/.zshrc"
assert 'explicit PATH consent configures zsh' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --version v0.1.0 --harness codex --add-to-path
assert 'PATH setup preserves existing profile' grep -Fxq '# existing shell configuration' "$home/.zshrc"
# shellcheck disable=SC2016
assert 'PATH setup adds the expected export' grep -Fxq 'case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac # Code Agent Harness' "$home/.zshrc"
assert 'repeated PATH setup succeeds' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --version v0.1.0 --harness codex --add-to-path
assert 'PATH setup is idempotent' test "$(grep -Fc '# Code Agent Harness' "$home/.zshrc")" = 1
assert 'add Claude without replacing Codex' \
  run_fixture "$home/.local/bin/cah" install --harness claude
assert 'Codex and Claude verify together' \
  run_fixture "$home/.local/bin/cah" verify --harness codex --harness claude

printf '%s\n' v0.1.1 > "$downloads/latest.txt"
assert 'status identifies exactly the managed tools' \
  run_fixture "$home/.local/bin/cah" status
assert 'status lists Claude and Codex' grep -Fxq 'Managed tools: claude codex' "$log"
assert 'verify defaults to managed tools' run_fixture "$home/.local/bin/cah" verify
# A vendor executable must never be launched by doctor.
# shellcheck disable=SC2016
printf '#!/usr/bin/env bash\nprintf "unexpected call\\n" > "$HOME/doctor-provider-called"\nexit 9\n' > "$fake_bin/codex"
assert 'doctor succeeds for healthy managed tools' run_fixture "$home/.local/bin/cah" doctor
assert 'doctor did not execute provider' test ! -e "$home/doctor-provider-called"
assert 'doctor reports Claude configuration' grep -Fxq 'PASS claude configuration' "$log"
assert 'doctor reports Codex configuration' grep -Fxq 'PASS codex configuration' "$log"
assert 'doctor reports unmanaged providers separately' grep -Fq 'INFO opencode: not managed' "$log"
assert 'doctor does not treat optional warnings as failure' grep -Fq 'Doctor: no blocking issues' "$log"
assert_failure 'doctor rejects unknown options' run_fixture "$home/.local/bin/cah" doctor --fix
assert_failure 'doctor rejects invalid provider' run_fixture "$home/.local/bin/cah" doctor --harness bogus
assert 'doctor supports explicit provider selection' run_fixture "$home/.local/bin/cah" doctor --harness codex --verbose
assert 'verbose doctor includes underlying verification' grep -Fq 'Verification passed' "$log"
codex_agent_link="$(readlink "$home/.codex/agents")"
unlink "$home/.codex/agents"
assert_failure 'doctor detects missing managed link' run_fixture "$home/.local/bin/cah" doctor
assert 'doctor identifies failed provider' grep -Fxq 'FAIL codex configuration' "$log"
assert 'doctor continues with other providers' grep -Fxq 'PASS claude configuration' "$log"
assert 'doctor leaves missing link untouched' test ! -e "$home/.codex/agents"
ln -s "$codex_agent_link" "$home/.codex/agents"
assert 'doctor succeeds after link is restored' run_fixture "$home/.local/bin/cah" doctor
assert 'doctor has not called the provider' test ! -e "$home/doctor-provider-called"
assert 'upgrade to latest version without specifying tag or tools' \
  run_fixture "$home/.local/bin/cah" update
assert 'version reflects upgrade' \
  test "$(run_fixture "$home/.local/bin/cah" version; cat "$log")" = "v0.1.1"
assert 'existing provider symlinks remain valid on upgrade' \
  run_fixture "$home/.local/bin/cah" verify
assert 'update does not add OpenCode' test ! -e "$home/.config/opencode/AGENTS.md"
assert 'update does not add Copilot' test ! -e "$home/.copilot/agents"
assert 'update does not add Antigravity' test ! -e "$home/.gemini/config/AGENTS.md"
assert 'selective dry-run uninstall succeeds' \
  run_fixture "$home/.local/bin/cah" uninstall --harness claude --dry-run
assert 'dry-run leaves managed tools unchanged' run_fixture "$home/.local/bin/cah" status
assert 'both providers remain after dry-run' grep -Fxq 'Managed tools: claude codex' "$log"
assert 'selective uninstall succeeds' run_fixture "$home/.local/bin/cah" uninstall --harness claude
assert 'status after selective uninstall succeeds' run_fixture "$home/.local/bin/cah" status
assert 'only Codex remains' grep -Fxq 'Managed tools: codex' "$log"
assert 'subsequent default verify checks remaining tool' run_fixture "$home/.local/bin/cah" verify

printf '%s\n' v0.2.0-beta.1 > "$downloads/latest.txt"
assert_failure 'latest resolver rejects a prerelease or malformed tag' \
  run_fixture "$home/.local/bin/cah" update --harness codex --no-path
assert 'invalid latest leaves previous release active' \
  test "$(readlink "$install_root/current")" = "$install_root/releases/v0.1.1"
printf '%s\n' v0.1.1 > "$downloads/latest.txt"

mkdir -p "$downloads/v0.1.2"
cp "$downloads/v0.1.1/code-agent-harness-v0.1.1.tar.gz" \
  "$downloads/v0.1.2/code-agent-harness-v0.1.2.tar.gz"
printf '%064d\n' 0 > "$downloads/v0.1.2/code-agent-harness-v0.1.2.tar.gz.sha256"
assert_failure 'tampered archive is rejected' \
  run_fixture "$home/.local/bin/cah" update --version v0.1.2 --harness codex
assert 'failed checksum leaves previous release active' \
  test "$(readlink "$install_root/current")" = "$install_root/releases/v0.1.1"

assert_failure 'malformed release version is rejected' \
  run_fixture bash "$repo_root/scripts/bootstrap.sh" --version '../bad' --harness codex
assert 'uninstall removes selected harness configuration' \
  run_fixture "$home/.local/bin/cah" uninstall --all
assert 'shared third-party skill survives uninstall' \
  grep -Fxq 'external user skill' "$home/.agents/skills/impeccable/SKILL.md"
assert 'previous Codex user file is restored' \
  grep -Fxq 'previous Codex user config' "$home/.codex/AGENTS.md"
assert 'CLI remains to support reinstalling or checking status' \
  run_fixture "$home/.local/bin/cah" status
assert 'status reports no managed tools after uninstall' grep -Fxq 'Managed tools: none' "$log"
assert_failure 'default update refuses to install unselected tools' run_fixture "$home/.local/bin/cah" update
assert_failure 'default verify requires a managed tool' run_fixture "$home/.local/bin/cah" verify
assert_failure 'doctor reports no configured tools' run_fixture "$home/.local/bin/cah" doctor
assert 'doctor explains empty selection' grep -Fq 'No managed tools' "$log"
printf '\nBootstrap self-test passed.\n'
