#!/usr/bin/env bash
# Identify provider-specific links owned by the current release alias.
# The shared skills directory and provider executables are not ownership evidence.
cah_owned_link() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]
}

cah_managed_tools() {
  local root="$1" name target source found=""
  for name in claude codex opencode copilot antigravity; do
    case "$name" in
      claude) target="$HOME/.claude/agents"; source="$root/agents/claude" ;;
      codex) target="$HOME/.codex/agents"; source="$root/agents/codex" ;;
      opencode) target="$HOME/.config/opencode/agent"; source="$root/agents/opencode" ;;
      copilot) target="$HOME/.copilot/agents"; source="$root/agents/copilot" ;;
      antigravity) target="$HOME/.gemini/config/agents"; source="$root/agents/antigravity" ;;
    esac
    if cah_owned_link "$target" "$source"; then
      found="${found:+$found }$name"
      continue
    fi
    # If an agent link was removed, use another exact provider-owned anchor.
    case "$name" in
      claude) target="$HOME/.claude/AGENTS.md"; source="$root/instructions/AGENTS.md" ;;
      codex) target="$HOME/.codex/AGENTS.md"; source="$root/instructions/AGENTS.md" ;;
      opencode) target="$HOME/.config/opencode/AGENTS.md"; source="$root/instructions/AGENTS.md" ;;
      copilot) target="$HOME/.copilot/.github/prompts"; source="$root/commands/copilot-prompts" ;;
      antigravity) target="$HOME/.gemini/config/AGENTS.md"; source="$root/instructions/AGENTS.md" ;;
    esac
    if cah_owned_link "$target" "$source"; then found="${found:+$found }$name"; fi
  done
  printf '%s\n' "$found"
}
