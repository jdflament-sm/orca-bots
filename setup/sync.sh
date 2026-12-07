#!/usr/bin/env bash
# Guarded sync of canonical SOUL.md files and OWNER.md into Orca bot folders,
# plus a skills/<name> symlink per skill the bot uses (Orca lists a bot's skills from <bot home>/skills).
# Never overwrites a file that changed locally since the last recorded apply.
#   check  report only
#   apply  copy files that are missing or still match the last applied version
#   adopt  start tracking files with no manifest row; an edited file stays a conflict on the next apply
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROLES=(coordinator reviewer)
# Optional: map a role to a differently named bot folder, one `role=folder` per line.
FOLDERS="${ORCA_BOTS_FOLDERS:-$HOME/.config/orca-bots/folders}"
DST="${ORCA_BOTS_DIR:-$HOME/.orca/bots}"
STATE="${ORCA_BOTS_STATE:-$HOME/.local/state/orca-bots}"
DB="$STATE/manifest.tsv"
MODE="${1:-check}"
OWNER_SRC="${ORCA_BOTS_OWNER:-$HOME/.config/orca-bots/OWNER.md}"

role_skills() {
  case "$1" in
    coordinator) echo "learn onboard setup-bots voice" ;;
    reviewer) echo "code-quality learn onboard review ui-check voice" ;;
  esac
}

is_our_link() {
  local clone
  [[ -L "$1" ]] || return 1
  [[ -e "$1" ]] || return 0
  clone="$(dirname "$(dirname "$(readlink "$1")")")"
  [[ -f "$clone/setup/sync.sh" && -d "$clone/roles" ]]
}

sync_skills() {
  local role="$1" dir="$2/skills" n link
  for n in $(role_skills "$role"); do
    link="$dir/$n"
    if [[ -L "$link" && "$(readlink "$link")" == "$ROOT/skills/$n" ]]; then
      echo "ok       $role skill $n"
    elif is_our_link "$link"; then
      if [[ "$MODE" == apply ]]; then ln -sfn "$ROOT/skills/$n" "$link"; echo "relinked $role skill $n"; else echo "moved    $role skill $n"; fail=1; fi
    elif [[ -e "$link" || -L "$link" ]]; then
      echo "CONFLICT $role skill $n ($link exists and is not our link)" >&2
      fail=1
    elif [[ "$MODE" == apply ]]; then
      mkdir -p "$dir"
      ln -s "$ROOT/skills/$n" "$link"
      echo "linked   $role skill $n"
    elif [[ "$MODE" == check ]]; then
      echo "missing  $role skill $n"
      fail=1
    fi
  done
  [[ -d "$dir" ]] || return 0
  for link in "$dir"/*; do
    [[ -L "$link" ]] || continue
    n="$(basename "$link")"
    is_our_link "$link" || continue
    [[ -f "$link/SKILL.md" && " $(role_skills "$role") " == *" $n "* ]] && continue
    if [[ "$MODE" == apply ]]; then
      rm "$link"
      echo "removed  $role skill $n (no longer used)"
    elif [[ "$MODE" == check ]]; then
      echo "stale    $role skill $n"
      fail=1
    fi
  done
}

case "$MODE" in
  check|apply|adopt) ;;
  *) echo "usage: sync.sh check|apply|adopt" >&2; exit 2 ;;
esac

mkdir -p "$STATE"
[[ -f "$DB" ]] || : > "$DB"

hash() { shasum -a 256 "$1" | awk '{print $1}'; }
state() { awk -F'\t' -v p="$1" '$1==p {print $2 "\t" $3; exit}' "$DB"; }
record() {
  local path="$1" src="$2" applied="$3" tmp
  tmp="$(mktemp)"
  awk -F'\t' -v p="$path" '$1 != p' "$DB" > "$tmp"
  printf '%s\t%s\t%s\n' "$path" "$src" "$applied" >> "$tmp"
  mv "$tmp" "$DB"
}

fail=0

sync_file() {
  local src="$1" target="$2" label="$3" sh th prev_src="" prev_applied=""
  sh="$(hash "$src")"

  if [[ ! -e "$target" ]]; then
    if [[ "$MODE" == apply ]]; then
      cp "$src" "$target"
      record "$target" "$sh" "$sh"
      echo "created  $label"
    elif [[ "$MODE" == check ]]; then
      echo "missing  $label"
      fail=1
    fi
    return
  fi

  th="$(hash "$target")"
  IFS=$'\t' read -r prev_src prev_applied < <(state "$target") || true

  if [[ "$MODE" == adopt ]]; then
    if [[ -z "$prev_src" ]]; then
      record "$target" "$sh" "$sh"
      echo "adopted  $label"
    else
      echo "tracked  $label"
    fi
    return
  fi

  if [[ -z "$prev_src" ]]; then
    echo "unmanaged  $label (run: sync.sh adopt)"
    fail=1
  elif cmp -s "$src" "$target"; then
    record "$target" "$sh" "$th"
    echo "ok       $label"
  elif [[ "$prev_applied" == "$th" ]]; then
    if [[ "$MODE" == apply ]]; then
      cp "$src" "$target"
      record "$target" "$sh" "$sh"
      echo "updated  $label"
    else
      echo "update available  $label"
      fail=1
    fi
  else
    echo "CONFLICT $label (local edit kept, not overwritten)" >&2
    if [[ "$MODE" == apply ]]; then
      cp "$src" "$target.orca-bots.conflict"
    fi
    fail=1
  fi
}

for role in "${ROLES[@]}"; do
  folder="$role"
  if [[ -f "$FOLDERS" ]]; then m="$(awk -F= -v r="$role" '$1==r {print $2; exit}' "$FOLDERS")"; [[ -n "$m" ]] && folder="$m"; fi
  if [[ ! -d "$DST/$folder" ]]; then
    echo "skip     $role (no bot folder $folder: create the bot first)"
    continue
  fi
  sync_file "$ROOT/roles/$role/SOUL.md" "$DST/$folder/SOUL.md" "$role SOUL.md"
  if [[ -f "$OWNER_SRC" ]]; then sync_file "$OWNER_SRC" "$DST/$folder/OWNER.md" "$role OWNER.md"; fi
  sync_skills "$role" "$DST/$folder"
done

exit "$fail"
