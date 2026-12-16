#!/usr/bin/env bash
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/cah-brew-test.XXXXXX")"
work="$(cd "$work" && pwd)"
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" CAH_INSTALL_ROOT="$work/data" CAH_STATE_DIR="$work/state"
export CAH_BIN_DIR="$work/local-bin" CAH_HOMEBREW_BIN="$work/bin/cah"
export CAH_HOMEBREW_ROOT="$work/opt/code-agent-harness/libexec"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME/.codex" "$work/bin" "$work/opt" "$work/Cellar/1/libexec" "$work/Cellar/2/libexec"
printf 'original user instructions\n' > "$HOME/.codex/AGENTS.md"

# Build two local package versions and reproduce Homebrew's stable opt symlink.
for n in 1 2; do
  package="$work/Cellar/$n/libexec"
  for path in scripts instructions agents skills adapters commands profiles catalog; do
    cp -R "$repo/$path" "$package/$path"
  done
  printf 'v0.0.%s\n' "$n" > "$package/.cah-package-version"
done
ln -s "$work/Cellar/1" "$work/opt/code-agent-harness"
cat > "$CAH_HOMEBREW_BIN" <<'SH'
#!/usr/bin/env bash
exec "$CAH_HOMEBREW_ROOT/scripts/cah.sh" "$@"
SH
chmod +x "$CAH_HOMEBREW_BIN"
export PATH="$work/bin:$PATH"
log="$work/log"
check() {
  local label="$1"; shift
  if "$@" > "$log" 2>&1; then printf 'PASS %s\n' "$label"; else cat "$log"; printf 'FAIL %s\n' "$label" >&2; exit 1; fi
}
reject() {
  local label="$1"; shift
  if "$@" > "$log" 2>&1; then cat "$log"; printf 'FAIL %s\n' "$label" >&2; exit 1; fi
  printf 'PASS %s\n' "$label"
}

check 'Homebrew version before setup' test "$(cah version)" = v0.0.1
check 'Homebrew status before setup' cah status
check 'version and status create no user alias' test ! -e "$CAH_INSTALL_ROOT"
reject 'managed refresh requires initial setup' cah setup --managed
reject 'noninteractive setup requires tools' cah setup </dev/null
reject 'invalid tool fails' cah setup --harness unknown
check 'invalid setup creates no alias' test ! -e "$CAH_INSTALL_ROOT"

mkdir -p "$CAH_INSTALL_ROOT"
ln -s "$work/foreign" "$CAH_INSTALL_ROOT/current"
reject 'setup refuses another installation' cah setup --harness codex
check 'foreign alias remains' test "$(readlink "$CAH_INSTALL_ROOT/current")" = "$work/foreign"
unlink "$CAH_INSTALL_ROOT/current"
mkdir -p "$CAH_BIN_DIR"
printf 'unrelated executable\n' > "$CAH_BIN_DIR/cah"
reject 'setup refuses a shadowing local launcher' cah setup --harness codex
check 'unrelated launcher preserved' grep -Fxq 'unrelated executable' "$CAH_BIN_DIR/cah"
rm "$CAH_BIN_DIR/cah"

check 'explicit setup succeeds' cah setup --harness codex
check 'stable alias targets opt libexec' test "$(readlink "$CAH_INSTALL_ROOT/current")" = "$CAH_HOMEBREW_ROOT"
check 'no second CLI created' test ! -e "$CAH_BIN_DIR/cah"
check 'configuration uses stable user alias' test "$(readlink "$HOME/.codex/AGENTS.md")" = "$CAH_INSTALL_ROOT/current/instructions/AGENTS.md"
check 'only chosen tool is configured' test ! -e "$HOME/.claude/AGENTS.md"
check 'packaged verify passes' cah verify --skip-cli-check
reject 'package refuses self-update' cah update
reject 'standalone bootstrap cannot replace package source' bash "$repo/scripts/bootstrap.sh" --version v0.1.1 --harness codex --no-path
reject 'direct standalone dispatcher refuses package alias' env -u CAH_HOMEBREW_ROOT bash "$repo/scripts/cah.sh" version

# New and removed shared skills require an explicit managed refresh.
mkdir -p "$work/Cellar/2/libexec/skills/test-brew-refresh"
printf '%s\n' '---' 'name: test-brew-refresh' 'description: test fixture' '---' > "$work/Cellar/2/libexec/skills/test-brew-refresh/SKILL.md"
rm -rf "$work/Cellar/2/libexec/skills/workspace-setup"
unlink "$work/opt/code-agent-harness"
ln -s "$work/Cellar/2" "$work/opt/code-agent-harness"
rm -rf "$work/Cellar/1"
check 'version follows upgraded package' test "$(cah version)" = v0.0.2
check 'links survive old keg removal' test -e "$HOME/.codex/AGENTS.md"
check 'refresh reconciles package skill changes' cah setup --managed
check 'new shared skill linked' test -e "$HOME/.agents/skills/test-brew-refresh/SKILL.md"
check 'removed shared skill link cleaned' test ! -L "$HOME/.agents/skills/workspace-setup"
check 'refresh keeps selection' test ! -e "$HOME/.claude/AGENTS.md"
check 'no shell profile modified' test ! -e "$HOME/.zshrc"
check 'uninstall restores user configuration' cah uninstall --all
check 'original user instructions restored' grep -Fxq 'original user instructions' "$HOME/.codex/AGENTS.md"
check 'package alias retained for recovery' test -L "$CAH_INSTALL_ROOT/current"
check 'package remains usable after configuration removal' test "$(cah version)" = v0.0.2
printf 'Homebrew distribution self-test passed.\n'
