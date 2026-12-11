#!/usr/bin/env bash
# Each line: expected exit code, then the command the hook sees.
cd "$(dirname "$0")"
fail=0
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
check() {
  local want="$1" cmd="$2" got
  python3 guard-bash.py <<< "$(python3 -c 'import json,sys; print(json.dumps({"transcript_path": sys.argv[2], "tool_input": {"command": sys.argv[1]}}))' "$cmd" "${transcript:-}")" 2>/dev/null
  got=$?
  [[ "$got" == "$want" ]] || { echo "FAIL (want $want, got $got): $cmd"; fail=1; }
}
check 2 'git -c commit.gpgsign=false commit -m x'
check 2 'git commit --no-gpg-sign -m x'
check 2 'git commit -m "x

Co-Authored-By: Claude <noreply@anthropic.com>"'
check 2 'gh pr create --title t --body "🤖 Generated with Claude Code"'
check 2 'git push origin HEAD:assets/pr-12'
check 2 'git checkout --orphan assets/pr-12'
check 2 'git switch --orphan shots'
check 2 "orca orchestration worker-start --worktree new --spec 'Fix the list'"
check 2 "orca orchestration worker-start --task-title 'ABC-1: Fix the list' --spec 'Load work and code-quality'"
check 0 "orca orchestration worker-start --task-title 'ABC-1: Fix the list' --spec 'Fix the list'"
check 0 "orca orchestration worker-start --help"
check 0 "grep -rn worker-start roles/"
check 0 "git commit -S -m 'Require a task title in worker-start'"
check 0 "orca orchestration worker-start --task-title 'ABC-1: Add load tests' --spec 'Load testing for the list'"
check 0 'git commit -S -m "Add the guard"'
check 0 'git push -u origin jdflament/agent-best-practices'
check 0 'gh pr create --title t --body "Summary"'
check 0 'git checkout -b jdflament/work'
printf 'x\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' > "$tmp"
check 2 "gh pr create --title t --body-file $tmp"
check 2 "git commit -F $tmp"
check 2 "gh pr comment 1 -F $tmp"
printf 'Summary\n' > "$tmp"
check 0 "gh pr create --title t --body-file $tmp"
check 0 'git commit -m "x

Co-authored-by: Jane Doe <jane@example.com>"'
check 0 'gh pr create --title t --body "Generated with buf"'
check 0 'git status && git commit -S -m x; git push origin assets-fix'
check 0 'git log -1; echo --no-gpg-sign'
check 0 'ls assets/ && git push origin main'
check 0 'git status; git checkout main && echo --orphan'
transcript=$(mktemp)
echo '{"type":"assistant","content":[{"name":"Read"}]}' > "$transcript"
check 2 'orca bot item comment 3 --text "Draft: hi Sam, thanks for the review"'
check 2 'orca bot reply 3 --text "Reply: done"'
printf 'Draft\n' > "$tmp"
check 2 "orca bot item set 3 --text-file $tmp"
check 2 '"${ORCA_CLI_COMMAND:-orca}" bot item comment 3 --text "Draft: hi Sam"'
check 0 'orca bot item comment 3 --text "Worker started, PR open"'
check 0 'orca bot item list'
echo '{"name":"Skill","input":{"skill":"voice"}}' > "$transcript"
check 0 'orca bot item comment 3 --text "Draft: hi Sam, thanks for the review"'
check 0 "orca bot item set 3 --text-file $tmp"
rm -f "$transcript"; transcript=
echo '{}' | python3 guard-bash.py || fail=1
[[ "$fail" == 0 ]] && echo "hooks ok"
exit "$fail"
