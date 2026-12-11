#!/usr/bin/env bash
# Usage: precheck-pr-reviews.sh <org> [--team <org/team>]... [--skip-repo <name>]...
# Exit 0 when an open PR in <org> requests review from me or a listed team, or is assigned to me,
# is not mine, is not a draft, is not in a skipped repo, and its head commit is not in pr-reviewed.txt.
# Any other exit skips the run.
set -uo pipefail
usage() { echo "usage: $0 <org> [--team <org/team>]... [--skip-repo <name>]..." >&2; exit 2; }
[ $# -ge 1 ] || usage
ORG="$1"; shift
TEAMS=""; SKIP_REPOS=""
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case "$1" in
    --team) TEAMS="$TEAMS $2" ;;
    --skip-repo) SKIP_REPOS="$SKIP_REPOS $2" ;;
    *) usage ;;
  esac
  shift 2
done
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
GH="${GH:-gh}"
command -v "$GH" > /dev/null && command -v jq > /dev/null || { echo "gh or jq not found" >&2; exit 3; }
STATE="${ORCA_BOTS_STATE:-$HOME/.local/state/orca-bots}/pr-reviewed.txt"
mkdir -p "$(dirname "$STATE")"; touch "$STATE"
ME="$("$GH" api user --jq .login 2>/dev/null)" || { echo "gh api user failed" >&2; exit 4; }

search() { "$GH" search prs "$@" --state=open --owner "$ORG" --json number,repository,author --limit 50 2>/dev/null || { echo "gh search prs failed" >&2; exit 4; }; }
prs="$( { search --review-requested=@me; for t in $TEAMS; do search --review-requested="$t"; done; search --assignee=@me; } \
  | jq -rs --arg me "$ME" 'add // [] | map(select(.author.login != $me)) | unique_by(.repository.name, .number) | .[] | "\(.repository.name) \(.number)"')" || exit 4
[ -n "$prs" ] || exit 1

pending=""
while read -r repo num; do
  case " $SKIP_REPOS " in *" $repo "*) continue ;; esac
  sha=$("$GH" pr view "$num" --repo "$ORG/$repo" --json headRefOid,isDraft --jq 'select(.isDraft|not) | .headRefOid' 2>/dev/null) || continue
  [ -n "$sha" ] || continue
  key="$repo#$num@$sha"
  grep -qxF "$key" "$STATE" || pending="$pending $key"
done <<< "$prs"

[ -n "$pending" ] || exit 1
echo "to review:$pending"
exit 0
