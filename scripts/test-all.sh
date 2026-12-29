#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for self_test in test-install.sh test-bootstrap.sh test-verify.sh test-run-agent.sh; do
  echo "==> $self_test"
  "$repo_root/scripts/$self_test"
done

echo "==> test-community-skills.sh"
bash "$repo_root/scripts/test-community-skills.sh"

echo "==> test-community-catalog.py"
python3 "$repo_root/scripts/test-community-catalog.py"

echo "==> test-specialist-agents.py"
python3 "$repo_root/scripts/test-specialist-agents.py" "$repo_root"

echo "==> test-domain-agents.py"
python3 "$repo_root/scripts/test-domain-agents.py" "$repo_root"

echo "==> test-workflow-contracts.py"
python3 "$repo_root/scripts/test-workflow-contracts.py" "$repo_root"

echo "==> test-daily-workflows.py"
python3 "$repo_root/scripts/test-daily-workflows.py" "$repo_root"

echo "==> test-web-workflows.py"
python3 "$repo_root/scripts/test-web-workflows.py" "$repo_root"

echo "==> test-backend-workflows.py"
python3 "$repo_root/scripts/test-backend-workflows.py" "$repo_root"

echo "==> test-mobile-workflows.py"
python3 "$repo_root/scripts/test-mobile-workflows.py" "$repo_root"

echo "==> test-planning-workflows.py"
python3 "$repo_root/scripts/test-planning-workflows.py" "$repo_root"

echo "==> test-public-docs.py"
python3 "$repo_root/scripts/test-public-docs.py" "$repo_root"

echo "==> test-brew-distribution.sh"
bash "$repo_root/scripts/test-brew-distribution.sh"

echo "==> test-homebrew-formula.py"
python3 "$repo_root/scripts/test-homebrew-formula.py" "$repo_root"

echo "==> test-release-readiness.py"
python3 "$repo_root/scripts/test-release-readiness.py" "$repo_root"

echo "==> lint-content.py"
python3 "$repo_root/scripts/lint-content.py" "$repo_root"

echo "==> check-first-party.py"
python3 "$repo_root/scripts/check-first-party.py" "$repo_root"

echo "==> test-first-party.py"
python3 "$repo_root/scripts/test-first-party.py"

if command -v shellcheck >/dev/null 2>&1; then
  echo "==> shellcheck"
  shellcheck "$repo_root"/scripts/*.sh "$repo_root"/scripts/lib/*.sh
else
  echo "==> shellcheck skipped (not installed)"
fi
