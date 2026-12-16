#!/usr/bin/env bash
# Internal backup ledger shared by install.sh and uninstall.sh.
# shellcheck disable=SC2154 # dry_run is initialized by harness-selection.sh
# A record stores the displaced path and its backup so uninstall can restore it.
cah_state_root="${CAH_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/code-agent-harness}"

cah_record_path() {
  local target="$1" crc size
  # cksum is available on both the macOS and Linux platforms we support.
  read -r crc size _ <<< "$(printf '%s' "$target" | cksum)"
  printf '%s/targets/%s-%s' "$cah_state_root" "$crc" "$size"
}

cah_get_backup() {
  # Call only if the corresponding record exists. Sets cah_saved_backup.
  local target="$1" record saved_target
  record="$(cah_record_path "$target")"
  [ -f "$record" ] || return 1
  IFS= read -r saved_target < "$record" || return 1
  cah_saved_backup="$(sed -n '2p' "$record")"
  if [ "$saved_target" != "$target" ] || [ -z "$cah_saved_backup" ]; then
    printf 'error: invalid or conflicting backup record: %s\n' "$record" >&2
    return 2
  fi
  return 0
}

cah_backup_target() {
  local target="$1" record backup_path record_tmp
  record="$(cah_record_path "$target")"
  if [ -f "$record" ]; then
    cah_get_backup "$target" || return 1
    printf 'error: refusing to displace %s: an earlier backup already exists (%s)\n' \
      "$target" "$cah_saved_backup" >&2
    return 1
  fi

  backup_path="${target}.backup-$(date +%Y%m%d%H%M%S)-$$"
  if [ -e "$backup_path" ] || [ -L "$backup_path" ]; then
    printf 'error: backup destination already exists: %s\n' "$backup_path" >&2
    return 1
  fi
  if [ "$dry_run" -eq 1 ]; then
    printf 'would back up: %s -> %s\n' "$target" "$backup_path"
    return 0
  fi

  mkdir -p "$(dirname "$record")"
  record_tmp="$record.pending.$$"
  printf '%s\n%s\n' "$target" "$backup_path" > "$record_tmp"
  if ! mv "$target" "$backup_path"; then
    rm -f "$record_tmp"
    return 1
  fi
  if ! mv "$record_tmp" "$record"; then
    mv "$backup_path" "$target" || true
    rm -f "$record_tmp"
    return 1
  fi
  printf 'backed up: %s -> %s\n' "$target" "$backup_path"
}

cah_restore_target() {
  local target="$1" record
  record="$(cah_record_path "$target")"
  [ -f "$record" ] || return 0
  cah_get_backup "$target" || return 1

  if [ -e "$target" ] || [ -L "$target" ]; then
    printf 'warn: cannot restore backup while target is occupied: %s\n' "$target" >&2
    return 0
  fi
  if [ ! -e "$cah_saved_backup" ] && [ ! -L "$cah_saved_backup" ]; then
    printf 'warn: missing saved backup: %s\n' "$cah_saved_backup" >&2
    return 0
  fi

  if [ "$dry_run" -eq 1 ]; then
    printf 'would restore: %s -> %s\n' "$cah_saved_backup" "$target"
    return 0
  fi
  mv "$cah_saved_backup" "$target"
  rm -f "$record"
  printf 'restored: %s\n' "$target"
}
