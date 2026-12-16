#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
  cat <<'USAGE'
Usage: install.sh [--harness claude|codex|opencode|copilot|antigravity]... [--all] [--dry-run]

Installs or refreshes Code Agent Harness configuration symlinks for this clone.
Existing non-managed targets are backed up and tracked for safe restoration.
With no selection, a terminal menu is shown. Noninteractive runs require --harness or --all.
Tool applications and plugins are installed separately.
USAGE
}

source "$repo_root/scripts/lib/harness-selection.sh"
source "$repo_root/scripts/lib/config-state.sh"
parse_harness_selection "$@"

link_path() {
  local source_path="$1"
  local target_path="$2"
  local parent_path
  parent_path="$(dirname "$target_path")"

  if [ "$dry_run" -eq 0 ]; then
    mkdir -p "$parent_path"
  elif [ ! -d "$parent_path" ]; then
    printf 'would create directory: %s\n' "$parent_path"
  fi

  if [ -L "$target_path" ]; then
    if [ "$(readlink "$target_path")" = "$source_path" ]; then
      printf 'already linked: %s -> %s\n' "$target_path" "$source_path"
      return 0
    fi
    # Preserve foreign (including dangling) symlinks as well as regular files.
    cah_backup_target "$target_path" || return 1
  elif [ -e "$target_path" ]; then
    cah_backup_target "$target_path" || return 1
  fi

  if [ "$dry_run" -eq 1 ]; then
    printf 'would link: %s -> %s\n' "$target_path" "$source_path"
    return 0
  fi
  ln -s "$source_path" "$target_path"
  printf 'linked: %s -> %s\n' "$target_path" "$source_path"
}

# Detect a relocated previous checkout using our former instruction symlinks.
# Only *dangling* first-party links from the same previous root may be relinked;
# foreign or still-working symlinks are never replaced.
previous_skill_roots=()
for old_marker in "$HOME/.claude/AGENTS.md" "$HOME/.codex/AGENTS.md" \
  "$HOME/.config/opencode/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"; do
  [ -L "$old_marker" ] || continue
  old_source="$(readlink "$old_marker")"
  case "$old_source" in
    */instructions/AGENTS.md)
      if [ ! -e "$old_marker" ]; then
        previous_skill_roots+=("${old_source%/instructions/AGENTS.md}/skills")
      fi
      ;;
  esac
done

is_old_first_party_link() {
  local candidate="$1" expected_suffix="$2" old_root
  [ -L "$candidate" ] && [ ! -e "$candidate" ] || return 1
  for old_root in "${previous_skill_roots[@]}"; do
    if [ "$(readlink "$candidate")" = "$old_root$expected_suffix" ]; then
      return 0
    fi
  done
  return 1
}

# First-party skills are per-skill links; provider directories are shared with
# third-party installers such as skills.sh and must never be replaced wholesale.
prepare_skill_root() {
  local target_dir="$1"
  if [ -L "$target_dir" ]; then
    if [ "$(readlink "$target_dir")" != "$repo_root/skills" ] && \
       ! is_old_first_party_link "$target_dir" ""; then
      printf 'error: refusing to replace foreign skills symlink: %s\n' "$target_dir" >&2
      return 1
    fi
    if [ "$dry_run" -eq 1 ]; then
      printf 'would migrate legacy skills link: %s\n' "$target_dir"
      return 0
    fi
    unlink "$target_dir"
    # Older installs may have backed up a user-owned skills directory.
    # Restore that original directory before adding first-party entries.
    cah_restore_target "$target_dir"
    printf 'migrated legacy skills link: %s\n' "$target_dir"
  fi
  # A restored backup may itself be a foreign symlink; never write through it.
  if [ -L "$target_dir" ]; then
    printf 'error: restored skills root is a foreign symlink: %s\n' "$target_dir" >&2
    return 1
  fi
  if [ -e "$target_dir" ] && [ ! -d "$target_dir" ]; then
    printf 'error: skills root is not a directory: %s\n' "$target_dir" >&2
    return 1
  fi
  if [ "$dry_run" -eq 0 ]; then mkdir -p "$target_dir"; fi
}

install_first_party_skills() {
  local target_dir="$1" source_dir skill_name target
  prepare_skill_root "$target_dir" || return 1
  # Validate all names before writing the first link; collisions do not leave
  # a partially installed skill collection.
  if [ ! -L "$target_dir" ]; then
    for source_dir in "$repo_root"/skills/*/; do
      [ -d "$source_dir" ] || continue
      source_dir="${source_dir%/}"
      skill_name="$(basename "$source_dir")"
      target="$target_dir/$skill_name"
      if [ -L "$target" ] && [ "$(readlink "$target")" = "$source_dir" ]; then
        continue
      fi
      if is_old_first_party_link "$target" "/$skill_name"; then
        continue
      fi
      if [ -e "$target" ] || [ -L "$target" ]; then
        printf 'error: skill name collision, refusing to overwrite: %s\n' "$target" >&2
        return 1
      fi
    done
  fi
  for source_dir in "$repo_root"/skills/*/; do
    [ -d "$source_dir" ] || continue
    source_dir="${source_dir%/}"
    skill_name="$(basename "$source_dir")"
    target="$target_dir/$skill_name"
    if [ -L "$target_dir" ] && [ "$dry_run" -eq 1 ]; then
      printf 'would link skill: %s -> %s\n' "$target" "$source_dir"
    elif [ -L "$target" ] && [ "$(readlink "$target")" = "$source_dir" ]; then
      printf 'already linked skill: %s\n' "$target"
    elif is_old_first_party_link "$target" "/$skill_name"; then
      if [ "$dry_run" -eq 1 ]; then
        printf 'would relink relocated first-party skill: %s\n' "$target"
      else
        unlink "$target"
        ln -s "$source_dir" "$target"
        printf 'relinked relocated first-party skill: %s\n' "$target"
      fi
    elif [ -e "$target" ] || [ -L "$target" ]; then
      printf 'error: skill name collision, refusing to overwrite: %s\n' "$target" >&2
      return 1
    elif [ "$dry_run" -eq 1 ]; then
      printf 'would link skill: %s -> %s\n' "$target" "$source_dir"
    else
      ln -s "$source_dir" "$target"
      printf 'linked skill: %s -> %s\n' "$target" "$source_dir"
    fi
  done
  # Clean up only obsolete links previously created by this checkout.
  if [ -d "$target_dir" ] && [ ! -L "$target_dir" ]; then
    for target in "$target_dir"/*; do
      [ -L "$target" ] || continue
      case "$(readlink "$target")" in
        "$repo_root"/skills/*)
          if [ ! -e "$target" ]; then
            if [ "$dry_run" -eq 1 ]; then
              printf 'would remove stale first-party skill: %s\n' "$target"
            else
              unlink "$target"
              printf 'removed stale first-party skill: %s\n' "$target"
            fi
          fi
          ;;
      esac
    done
  fi
}

json_escape() {
  local raw_value="$1"
  raw_value="${raw_value//\\/\\\\}"
  raw_value="${raw_value//\"/\\\"}"
  printf '%s' "$raw_value"
}

print_opencode_config() {
  local instructions_path
  local skills_path
  local global_skills_path
  instructions_path="$(json_escape "$repo_root/instructions/AGENTS.md")"
  skills_path="$(json_escape "$repo_root/skills")"
  global_skills_path="$(json_escape "$HOME/.config/opencode/skills")"

  printf '%s\n' '{'
  printf '%s\n' '  // Generated by code-agent-harness/scripts/install.sh. Do not commit this machine-local file.'
  # shellcheck disable=SC2016 # JSON key "$schema" is literal.
  printf '%s\n' '  "$schema": "https://opencode.ai/config.json",'
  printf '  "instructions": ["%s"],\n' "$instructions_path"
  printf '%s\n' '  "skills": {'
  printf '    "paths": ["%s", "%s"]\n' "$skills_path" "$global_skills_path"
  printf '%s\n' '  },'
  printf '%s\n' '  "permission": {'
  printf '%s\n' '    "edit": "ask",'
  printf '%s\n' '    "bash": {'
  printf '%s\n' '      "*": "allow",'
  printf '%s\n' '      "git reset --hard*": "deny",'
  printf '%s\n' '      "rm -rf*": "deny"'
  printf '%s\n' '    },'
  printf '%s\n' '    "webfetch": "ask"'
  printf '%s\n' '  }'
  printf '%s\n' '}'
}

write_opencode_config() {
  local target_path="$HOME/.config/opencode/opencode.jsonc"
  local parent_path
  parent_path="$(dirname "$target_path")"

  if [ "$dry_run" -eq 0 ]; then
    mkdir -p "$parent_path"
  elif [ ! -d "$parent_path" ]; then
    printf 'would create directory: %s\n' "$parent_path"
  fi

  if [ -L "$target_path" ]; then
    cah_backup_target "$target_path" || return 1
  elif [ -e "$target_path" ]; then
    if cmp -s "$target_path" <(print_opencode_config); then
      printf 'already configured: %s\n' "$target_path"
      return 0
    fi
    if [ -f "$(cah_record_path "$target_path")" ]; then
      cah_get_backup "$target_path" || return 1
      # A recorded backup belongs to the pre-install user config. Never
      # displace a second unrelated file without explicit intervention.
      if ! grep -Fq -e 'Generated by code-agent-harness/scripts/install.sh' \
        -e 'Generated by ai-agent-setup/scripts/install.sh' \
        -e 'Generated by ai-agent-setup/scripts/link.sh' "$target_path"; then
        printf 'error: refusing to overwrite changed OpenCode config: %s\n' "$target_path" >&2
        return 1
      fi
      printf 'refreshing generated config: %s (original backup retained)\n' "$target_path"
    else
      cah_backup_target "$target_path" || return 1
    fi
  fi

  if [ "$dry_run" -eq 1 ]; then
    printf 'would configure: %s\n' "$target_path"
    return 0
  fi
  print_opencode_config > "$target_path"
  printf 'configured: %s\n' "$target_path"
}

install_first_party_skills "$HOME/.agents/skills"

if harness_selected claude; then
  link_path "$repo_root/instructions/AGENTS.md" "$HOME/.claude/AGENTS.md"
  link_path "$repo_root/instructions/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
  install_first_party_skills "$HOME/.claude/skills"
  link_path "$repo_root/agents/claude" "$HOME/.claude/agents"
  link_path "$repo_root/commands/claude" "$HOME/.claude/commands"
fi

if harness_selected opencode; then
  write_opencode_config
  link_path "$repo_root/instructions/AGENTS.md" "$HOME/.config/opencode/AGENTS.md"
  link_path "$repo_root/agents/opencode" "$HOME/.config/opencode/agent"
  link_path "$repo_root/commands/opencode" "$HOME/.config/opencode/command"
fi

if harness_selected copilot; then
  install_first_party_skills "$HOME/.copilot/skills"
  link_path "$repo_root/agents/copilot" "$HOME/.copilot/agents"
  link_path "$repo_root/adapters/copilot/instructions" "$HOME/.copilot/.github/instructions"
  link_path "$repo_root/commands/copilot-prompts" "$HOME/.copilot/.github/prompts"
fi

if harness_selected antigravity; then
  link_path "$repo_root/instructions/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
  install_first_party_skills "$HOME/.gemini/config/skills"
  link_path "$repo_root/agents/antigravity" "$HOME/.gemini/config/agents"
fi

if harness_selected codex; then
  link_path "$repo_root/instructions/AGENTS.md" "$HOME/.codex/AGENTS.md"
  link_path "$repo_root/agents/codex" "$HOME/.codex/agents"

  # Per-skill links leave Codex-managed and curated skills untouched.
  for codex_skill_path in "$repo_root"/adapters/codex/skills/*/; do
    [ -d "$codex_skill_path" ] || continue
    codex_skill_path="${codex_skill_path%/}"
    link_path "$codex_skill_path" "$HOME/.codex/skills/$(basename "$codex_skill_path")"
  done

  # Drop links to workflow skills that were renamed or removed from this clone.
  for codex_skill_link in "$HOME"/.codex/skills/*; do
    [ -L "$codex_skill_link" ] && [ ! -e "$codex_skill_link" ] || continue
    case "$(readlink "$codex_skill_link")" in
      "$repo_root"/adapters/codex/skills/*)
        if [ "$dry_run" -eq 1 ]; then
          printf 'would remove stale link: %s\n' "$codex_skill_link"
        else
          rm "$codex_skill_link"
          printf 'removed stale link: %s\n' "$codex_skill_link"
        fi
        ;;
    esac
  done
fi

printf '\nAfter installation, verify from this repository:\n  ./scripts/verify.sh'
if [ "$all_harnesses" -eq 1 ]; then
  printf ' --all'
else
  for harness_name in $selected_harnesses; do
    printf ' --harness %s' "$harness_name"
  done
fi
printf '\n'

if harness_selected opencode; then
  printf '\nRestart OpenCode after installation or config changes; it does not hot-reload config.\n'
fi
