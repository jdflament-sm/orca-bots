#!/usr/bin/env bash
# Each check: expected exit code, then the precheck command. No network: gh is a stub.
cd "$(dirname "$0")"
fail=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export ORCA_BOTS_STATE="$tmp/state" GH="$tmp/gh"
check() {
  local want="$1" got
  shift
  out=$(bash "$@" 2>/dev/null)
  got=$?
  [[ "$got" == "$want" ]] || { echo "FAIL (want $want, got $got): $*"; fail=1; }
}
has() { [[ "$out" == *"$1"* ]] || { echo "FAIL: output lacks '$1': $out"; fail=1; }; }
lacks() { [[ "$out" != *"$1"* ]] || { echo "FAIL: output has '$1': $out"; fail=1; }; }

check 2 precheck-interval.sh brag
check 2 precheck-interval.sh brag six
check 0 precheck-interval.sh brag 6
[[ -s "$ORCA_BOTS_STATE/brag-last.txt" ]] || { echo "FAIL: interval state not written"; fail=1; }
check 1 precheck-interval.sh brag 6
has "last run 0d ago"
echo $(($(date +%s) - 7 * 86400)) > "$ORCA_BOTS_STATE/brag-last.txt"
check 0 precheck-interval.sh brag 6
echo now > "$ORCA_BOTS_STATE/brag-last.txt"
check 0 precheck-interval.sh brag 6
: > "$ORCA_BOTS_STATE/brag-last.txt"
check 0 precheck-interval.sh brag 6

cat > "$GH" <<'EOF'
#!/usr/bin/env bash
case "$1 $2" in
  "api user") [[ -z "${LOGIN_FAILS:-}" ]] && echo me ;;
  "api graphql") [[ -z "${GRAPHQL_FAILS:-}" ]] && echo "$GRAPHQL" ;;
  "search prs")
    [[ -n "${SEARCH_FAILS:-}" ]] && exit 1
    case "$*" in
      *--author=@me*) echo '[{"number":5,"repository":{"name":"app"}}]' ;;
      *--review-requested=@me*) echo '[{"number":1,"repository":{"name":"app"},"author":{"login":"teammate"}},{"number":2,"repository":{"name":"app"},"author":{"login":"me"}}]' ;;
      *--review-requested=my-org/my-team*) echo '[{"number":3,"repository":{"name":"skip-me"},"author":{"login":"teammate"}},{"number":4,"repository":{"name":"app"},"author":{"login":"teammate"}}]' ;;
      *--assignee=@me*) echo '[{"number":1,"repository":{"name":"app"},"author":{"login":"teammate"}}]' ;;
    esac ;;
  "pr view") [[ "$3" != 4 ]] && echo "sha$3" ;;
esac
EOF
chmod +x "$GH"

reviews=(precheck-pr-reviews.sh my-org --team my-org/my-team --skip-repo skip-me)
check 2 precheck-pr-reviews.sh my-org --team
check 0 "${reviews[@]}"
has "app#1@sha1"
lacks "#2@"
lacks "skip-me"
lacks "#4@"
[[ "$out" == "to review: app#1@sha1" ]] || { echo "FAIL: duplicate or extra keys: $out"; fail=1; }
[[ -f "$ORCA_BOTS_STATE/pr-reviewed.txt" ]] || { echo "FAIL: pr-reviewed.txt not created"; fail=1; }
echo "app#1@sha1" > "$ORCA_BOTS_STATE/pr-reviewed.txt"
check 1 "${reviews[@]}"
LOGIN_FAILS=1 check 4 "${reviews[@]}"
SEARCH_FAILS=1 check 4 "${reviews[@]}"

check 2 precheck-pr-comments.sh
LOGIN_FAILS=1 check 4 precheck-pr-comments.sh my-org
GRAPHQL_FAILS=1 check 4 precheck-pr-comments.sh my-org
pr() { GRAPHQL="{\"data\":{\"repository\":{\"pullRequest\":{\"reviewThreads\":{\"nodes\":[$1]},\"comments\":{\"nodes\":[$2]}}}}}"; }
thread() { echo "{\"isResolved\":false,\"comments\":{\"nodes\":[{\"createdAt\":\"2026-01-02T00:00:00Z\",\"author\":{\"login\":\"$1\"}}]}}"; }
comment() { echo "{\"createdAt\":\"$3\",\"author\":{\"__typename\":\"$1\",\"login\":\"$2\"}}"; }
mine=$(comment User me 2026-01-02T00:00:00Z)
pr "$(thread teammate)" ""; export GRAPHQL
check 0 precheck-pr-comments.sh my-org
has "app#5 items waiting: 1"
check 1 precheck-pr-comments.sh my-org
rm "$ORCA_BOTS_STATE/pr-comments-last.txt"
pr "$(thread me)" ""
check 1 precheck-pr-comments.sh my-org
pr "" "$(comment Bot ci-bot 2026-01-03T00:00:00Z)"
check 1 precheck-pr-comments.sh my-org
pr "" "$(comment User teammate 2026-01-01T00:00:00Z),$mine"
check 1 precheck-pr-comments.sh my-org
pr "" "$mine,$(comment User teammate 2026-01-03T00:00:00Z)"
check 0 precheck-pr-comments.sh my-org
has "app#5 items waiting: 1"

[[ "$fail" == 0 ]] && echo "OK" || exit 1
