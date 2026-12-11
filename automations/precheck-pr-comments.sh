#!/usr/bin/env bash
# Usage: precheck-pr-comments.sh <org>
# Exit 0 when at least one open PR authored by me in <org> has something waiting for me:
# an unresolved review thread whose last comment is not mine, or a conversation comment from
# someone else posted after my last conversation comment, and that set differs from the last trigger
# (pr-comments-last.txt). Any other exit skips the run.
set -uo pipefail
[ $# -eq 1 ] || { echo "usage: $0 <org>" >&2; exit 2; }
ORG="$1"
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
GH="${GH:-gh}"
command -v "$GH" > /dev/null && command -v jq > /dev/null || { echo "gh or jq not found" >&2; exit 3; }
LAST="${ORCA_BOTS_STATE:-$HOME/.local/state/orca-bots}/pr-comments-last.txt"
mkdir -p "$(dirname "$LAST")"; touch "$LAST"

me="$("$GH" api user --jq .login 2>/dev/null)" || { echo "gh api user failed" >&2; exit 4; }
prs="$("$GH" search prs --author=@me --state=open --owner "$ORG" --json number,repository --limit 50 2>/dev/null)" || { echo "gh search prs failed" >&2; exit 4; }
count=$(printf '%s' "$prs" | jq 'length')
[ "$count" -gt 0 ] || exit 1

found=0
sig=""
while read -r repo num; do
  hits=$("$GH" api graphql \
    -f query='query($owner:String!,$name:String!,$n:Int!){ repository(owner:$owner,name:$name){ pullRequest(number:$n){
      reviewThreads(first:100){ nodes{ isResolved comments(last:1){ nodes{ createdAt author{ login } } } } }
      comments(last:100){ nodes{ createdAt author{ __typename login } } } } } }' \
    -f owner="$ORG" -f name="$repo" -F n="$num" 2>/dev/null \
    | jq -r --arg me "$me" '
      .data.repository.pullRequest as $pr
      | [$pr.reviewThreads.nodes[] | select(.isResolved|not) | .comments.nodes[0] | select(.author.login != $me) | .createdAt] as $threads
      | ([$pr.comments.nodes[] | select(.author.login == $me) | .createdAt] | max // "") as $mine
      | [$pr.comments.nodes[] | select(.author.__typename != "Bot") | select(.author.login != $me) | select(.createdAt > $mine) | .createdAt] as $convo
      | ($threads + $convo) | "\(length) \(max // "")"') || { echo "gh api graphql failed for $repo#$num" >&2; exit 4; }
  if [ "${hits%% *}" -gt 0 ] 2>/dev/null; then
    sig="$sig$repo#$num $hits"$'\n'
    echo "$repo#$num items waiting: ${hits%% *}"
    found=1
  fi
done < <(printf '%s' "$prs" | jq -r '.[] | "\(.repository.name) \(.number)"')

[ "$found" -eq 1 ] || { : > "$LAST"; exit 1; }
[ "$sig" = "$(cat "$LAST")"$'\n' ] && exit 1
printf '%s' "$sig" > "$LAST"
exit 0
