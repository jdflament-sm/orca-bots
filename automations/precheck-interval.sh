#!/usr/bin/env bash
# Usage: precheck-interval.sh <name> <min-days>
# Exit 0 and record now when the last recorded run of <name> is <min-days> old or more; exit 1 otherwise.
set -u
usage() { echo "usage: $0 <name> <min-days>" >&2; exit 2; }
[ $# -eq 2 ] || usage
case "$2" in '' | *[!0-9]*) usage ;; esac
dir="${ORCA_BOTS_STATE:-$HOME/.local/state/orca-bots}"
state="$dir/$1-last.txt"
now=$(date +%s)
last=0
[ -f "$state" ] && read -r last < "$state"
case "$last" in '' | *[!0-9]*) last=0 ;; esac
[ $((now - last)) -ge $(($2 * 86400)) ] || { echo "last run $(((now - last) / 86400))d ago"; exit 1; }
mkdir -p "$dir" && echo "$now" > "$state"
