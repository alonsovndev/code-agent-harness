#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/cah-skills-test.XXXXXX")"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin" "$work/home" "$work/project" "$work/install"
cat > "$work/bin/skills" <<'FAKE'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CAH_SKILLS_TEST_LOG"
exit "${CAH_SKILLS_TEST_EXIT:-0}"
FAKE
chmod +x "$work/bin/skills"

export HOME="$work/home"
export PATH="$work/bin:$PATH"
export CAH_SKILLS_TEST_LOG="$work/skills.log"
export CAH_INSTALL_ROOT="$work/install"
# A release-style current link is enough to exercise 'cah skills' dispatch.
ln -s "$repo_root" "$CAH_INSTALL_ROOT/current"
cd "$work/project"

assert() {
  local description="$1"; shift
  if "$@"; then
    printf 'PASS  %s\n' "$description"
  else
    printf 'FAIL  %s\n' "$description" >&2
    exit 1
  fi
}

run() { bash "$repo_root/scripts/community-skills.sh" "$@" > "$work/output" 2>&1; }
fails() { ! run "$@"; }
log_has() { grep -Fxq "$1" "$CAH_SKILLS_TEST_LOG"; }
log_lines() { [ "$(wc -l < "$CAH_SKILLS_TEST_LOG" | tr -d ' ')" = "$1" ]; }

# Read-only catalogs are independent of the upstream executable.
assert 'catalog lists Impeccable' run catalog
assert 'catalog contains upstream URL' grep -Fq 'https://skills.sh/pbakaus/impeccable/impeccable' "$work/output"
assert 'technology profile names are listed' run profiles
assert 'frontend profile listed' grep -Fq 'frontend' "$work/output"
assert 'frontend profile details load' run profile frontend
assert 'frontend profile contains SEO' grep -Fq 'seo (project)' "$work/output"
assert 'frontend plan is read-only' run plan frontend --agent claude --agent codex
assert 'frontend plan reuses global Impeccable' grep -Fq 'cah skills add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex' "$work/output"
assert 'frontend plan scopes SEO to project' grep -Fq 'cah skills add addyosmani/web-quality-skills --skill seo --project --agent claude --agent codex' "$work/output"
assert 'explicit scope overrides recommendations' run plan frontend --agent claude --scope project
assert 'scope override reaches Impeccable' grep -Fq 'cah skills add pbakaus/impeccable --skill impeccable --project --agent claude' "$work/output"
assert 'CLI dispatcher exposes profile plan' "$repo_root/scripts/cah.sh" skills plan backend --agent codex
assert 'unknown profile is rejected' fails profile nonexistent
assert 'invalid plan agent is rejected' fails plan frontend --agent unknown
assert 'implicit plan agents are rejected' fails plan frontend
assert 'catalog rejects unexpected arguments' fails catalog --global
assert 'read-only operations never invoke upstream executable' test ! -f "$CAH_SKILLS_TEST_LOG"

assert 'global listing uses upstream global scope' run list --global
assert 'global listing maps Claude agent' run list --global --agent claude
assert 'list project does not accidentally become global' run list --project
assert 'check delegates read-only update status' run check
assert 'audited global Impeccable install uses explicit provider flags' run add pbakaus/impeccable --skill impeccable --global --agent claude --agent codex
assert 'upstream arguments preserve scope and audit' log_has 'add pbakaus/impeccable --skill impeccable -g -a claude-code -a codex --audit'
assert 'project installation uses project scope' run add owner/repo --skill seo --project --agent opencode
assert 'project installation is explicit' log_has 'add owner/repo --skill seo -p -a opencode --audit'
assert 'single named global update' run update impeccable --global
assert 'global update is scoped' log_has 'update impeccable -g'
assert 'single named project update' run update seo --project
assert 'project update is scoped' log_has 'update seo -p'
assert 'native cah skills dispatch invokes bridge' "$repo_root/scripts/cah.sh" skills list --global
assert 'CLI list maps alias' log_has 'list -g'
assert 'CLI alias resolves Copilot' run list --global --agent copilot
assert 'Copilot maps to upstream agent name' log_has 'list -g -a github-copilot'
assert 'Antigravity maps to upstream agent name' run list --global --agent antigravity
assert 'Antigravity passes through' log_has 'list -g -a antigravity'

before="$(wc -l < "$CAH_SKILLS_TEST_LOG" | tr -d ' ')"
assert 'dry-run previews without running skills.sh' run add pbakaus/impeccable --skill impeccable --global --agent claude --dry-run
assert 'dry-run preview includes audit' grep -Fq -- '--audit' "$work/output"
assert 'dry-run left upstream CLI untouched' log_lines "$before"
assert 'refuses first-party shared skill name' fails add owner/repo --skill workflow-contracts --global --agent codex
assert 'refuses first-party Codex command skill name' fails add owner/repo --skill create-pr --global --agent codex
assert 'refuses updates to first-party shared skills' fails update workflow-contracts --global
assert 'refuses wildcard skill selection' fails add owner/repo --skill '*' --project --agent claude
assert 'refuses implicit scope on install' fails add owner/repo --skill impeccable --agent claude
assert 'refuses implicit agents on install' fails add owner/repo --skill impeccable --global
assert 'refuses implicit updates of all skills' fails update --global
assert 'refuses contradictory scopes' fails add owner/repo --skill impeccable --global --project --agent claude
assert 'refuses unsupported provider' fails add owner/repo --skill impeccable --global --agent unknown
assert 'refuses options that bypass audit' fails add owner/repo --skill impeccable --global --agent claude --bypass-audit
assert 'rejects positional arguments in listing' fails list --global extra
assert 'rejects arbitrary commands' fails remove impeccable
assert 'rejections never reached the external CLI' log_lines "$before"

export CAH_SKILLS_TEST_EXIT=13
exit_status=0
run check || exit_status=$?
assert 'upstream exit code propagates to caller' test "$exit_status" -eq 13
unset CAH_SKILLS_TEST_EXIT
mv "$work/bin/skills" "$work/bin/skills-disabled"
assert 'missing external CLI produces actionable error' fails list --global
assert 'missing external CLI mentions installation' grep -Fq 'npm install -g skills' "$work/output"
assert 'catalog works without external skills CLI' run catalog
assert 'offline plan works without external skills CLI' run plan frontend --agent claude

printf '\nCommunity skills bridge self-test passed.\n'
