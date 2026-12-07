#!/usr/bin/env bash
# Each line: expected exit code, then the command the hook sees.
cd "$(dirname "$0")"
fail=0
check() {
  local want="$1" cmd="$2" got
  python3 guard-bash.py <<< "$(python3 -c 'import json,sys; print(json.dumps({"tool_input": {"command": sys.argv[1]}}))' "$cmd")" 2>/dev/null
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
check 0 'git commit -S -m "Add the guard"'
check 0 'git push -u origin jdflament/agent-best-practices'
check 0 'gh pr create --title t --body "Summary"'
check 0 'git checkout -b jdflament/work'
echo '{}' | python3 guard-bash.py || fail=1
[[ "$fail" == 0 ]] && echo "hooks ok"
exit "$fail"
