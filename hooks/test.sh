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
check 2 "orca orchestration worker-start --task-title 'ABC-1: Fix the list' --spec 'Load work and jd-sm-skills:code-quality'"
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
# A command or flag named inside quoted text or a heredoc body is text, not a command.
check 0 "echo 'docs: orca orchestration worker-start needs a title' > notes.md"
check 0 "grep -rn 'orchestration worker-start' roles/ skills/"
check 0 "git commit -S -m 'Docs: orchestration worker-start example'"
check 0 "git commit -S -m 'Hook: block --no-gpg-sign and commit.gpgsign=false'"
check 0 "git grep -n 'commit.gpgsign=false' -- hooks/"
check 0 "gh pr comment 12 --body 'The hook now blocks git push to assets/* branches'"
check 0 "git commit -S -m 'Docs: never use git checkout --orphan'"
check 0 "echo '{\"tool_input\":{\"command\":\"git commit -c commit.gpgsign=false -m x\"}}' | python3 guard-bash.py"
check 0 "orca automations create --name recheck --prompt 'Start a worker (orca orchestration worker-start --item 1)'"
check 0 "cat > notes.md <<'EOF'
Always run orca orchestration worker-start with a title.
Never git push origin HEAD:assets/pr-1 (it's a screenshot branch).
EOF
echo ok"
check 2 "(cd web && git push origin HEAD:assets/pr-12)"
check 2 "for n in 1 2; do git checkout --orphan shots-\$n; done"
# One worker-start runs to the next separator outside quotes and $(...).
W="orca orchestration worker-start"
check 0 "$W --spec 'Fix the list; keep paging' --task-title 'ABC-1: Fix the list'"
check 0 "$W --worktree new --spec 'Goal: fix A & B | C' --task-title 'ABC-1: Fix it'"
check 0 "$W --spec 'Goal: fix the list.
Acceptance: paging works.' --task-title 'ABC-1: Fix the list'"
check 0 "$W --item \$(orca bot item list | grep -m1 ABC-1 | cut -d' ' -f1) --task-title 'ABC-1: Fix the list' --spec-file brief.md"
check 0 "$W \\
  --worktree new --agent claude \\
  --task-title 'ABC-1: Fix the list' \\
  --spec-file brief.md"
check 0 "$W --spec \"\$(cat <<'EOF'
Goal: fix the list (it's slow).
Acceptance: paging works.
EOF
)\" --task-title 'ABC-1: Fix the list'"
check 2 "$W --spec 'Fix the --help text of the export'"
check 2 "$W --spec 'Accept --task-title after a line break'"
check 2 "$W \\
  --worktree new \\
  --spec-file brief.md"
check 2 "$W --task-title 'ABC-1: Fix list & paging' --spec 'Load work and jd-sm-skills:code-quality. Fix the list.'"
check 2 "$W --task-title 'ABC-1: Fix the list' \\
  --spec 'Load work, jd-sm-skills:code-quality and ui-check. Fix the list.'"
# git global options do not hide the subcommand.
check 2 'git -C ../web commit -S -m "x

Co-Authored-By: Claude <noreply@anthropic.com>"'
check 2 'git -C ../web push origin HEAD:assets/pr-12'
check 2 'git -C ../web checkout --orphan shots'
check 2 'git --no-pager -c core.editor=true commit -m "Fix list & paging" --no-gpg-sign'
check 0 'git -C ../web push origin main'
# Commands inside $(...) and after if/while run, so the rules apply to them.
check 2 'id=$(orca orchestration worker-start --spec "Goal: fix the list" --json)'
check 2 'echo "$(git checkout --orphan shots)"'
check 2 'if git commit --no-gpg-sign -m x; then echo ok; fi'
check 2 'while git push origin HEAD:assets/pr-12; do break; done'
check 0 'id=$(orca orchestration worker-start --task-title "ABC-1: Fix the list" --spec "Goal: fix the list" --json)'
check 2 'env GIT_EDITOR=true git commit --no-gpg-sign -m x'
check 2 'echo `git checkout --orphan shots`'
check 2 'echo "sha: `git push origin HEAD:assets/pr-12`"'
check 0 "git commit -S -m 'Mention \`git checkout --orphan\` in the docs'"
# Wrapped commands run too.
check 2 "sh -c 'git commit --no-gpg-sign -m x'"
check 2 'bash -lc "git -c commit.gpgsign=false commit -m x"'
check 2 "zsh -c 'cd web && git push origin HEAD:assets/pr-12'"
check 2 "eval 'git checkout --orphan shots'"
check 2 'command git commit --no-gpg-sign -m x'
check 2 'sudo git push origin HEAD:assets/pr-12'
check 2 'nohup git checkout --orphan shots'
check 2 'echo x | xargs git commit --no-gpg-sign -m'
check 2 'git --git-dir .git --work-tree . checkout --orphan shots'
check 0 "bash -c 'git commit -S -m x'"
check 0 "bash scripts/check.sh 'git checkout --orphan'"
check 0 "eval \"\$(ssh-agent -s)\""
# A brief in a file is checked like an inline one.
printf '\nLoad work, jd-sm-skills:code-quality and ui-check.\nPage the list.\n' > "$tmp"
check 2 "$W --task-title 'ABC-1: Page the list' --spec-file $tmp"
check 2 "$W --task-title 'ABC-1: Page the list' --spec-file=$tmp"
printf 'Goal: page the list.\nLoad work first.\n' > "$tmp"
check 0 "$W --task-title 'ABC-1: Page the list' --spec-file $tmp"
check 0 "$W --task-title 'ABC-1: Page the list' --spec-file /nonexistent/brief.md"
check 0 "$W --task-title 'ABC-1: Page the list' --spec-file -"
# Attribution: only what a publishing command publishes, footer at the start of a line or argument.
check 2 "gh pr review 12 --comment --body 'ok

Co-Authored-By: Claude <noreply@anthropic.com>'"
check 2 "gh api repos/o/r/pulls/1/comments/2/replies -f body='Generated with Claude Code'"
check 2 "gh issue comment 3 --body 'Generated with [Claude Code]'"
check 2 "git --no-pager commit -S -m x -m 'Co-Authored-By: Claude <noreply@anthropic.com>'"
check 0 "gh pr comment 12 --body 'Removed the \"Generated with Claude Code\" footer.'"
check 0 "git commit -S -m 'Hook: block Co-Authored-By: Claude trailers'"
check 0 "git commit -S -m 'Fix the list' && gh pr view 12 --json body --jq .body | grep -ci 'generated with claude'"
check 0 "git log -1 --format=%B | grep -v 'Co-Authored-By: Claude' | git commit --amend -S -F -"
check 0 "orca orchestration send --to w1 --body 'Run gh pr create without this line:
Co-Authored-By: Claude <noreply@anthropic.com>'"
check 0 'gh api repos/o/r/pulls/1/comments'
printf 'ok\n\n🤖 Generated with [Claude Code](https://claude.com/claude-code)\n' > "$tmp"
check 2 "gh issue create --title t --body-file $tmp"
check 2 "gh api repos/o/r/issues/1/comments -F body=@$tmp"
printf '{"body": "ok\\n\\nGenerated with [Claude Code]"}' > "$tmp"
check 2 "gh api repos/o/r/pulls/1/comments/2/replies --input $tmp"
printf '{"body": "ok"}' > "$tmp"
check 0 "gh api repos/o/r/pulls/1/comments/2/replies --input $tmp"
# A message file written or piped in the same call is read too.
check 2 "git commit -S -F - <<'EOF'
Fix the list

Co-Authored-By: Claude <noreply@anthropic.com>
EOF"
check 2 "printf 'Fix the list\\n\\nCo-Authored-By: Claude <noreply@anthropic.com>\\n' | git commit -S -F -"
check 2 "cat > msg.txt <<'EOF'
Fix the list

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
git commit -S -F msg.txt"
check 2 "gh pr create --title t --body-file - <<'EOF'
Summary

🤖 Generated with [Claude Code](https://claude.com/claude-code)
EOF"
check 0 "git commit -S -F - <<'EOF'
Fix the list
EOF"
check 0 "printf 'Fix the list\\n' | git commit -S -F -"
check 0 "echo 'Co-Authored-By: Claude <noreply@anthropic.com>' || git commit -S -F -"
check 0 "grep -v 'Co-Authored-By: Claude' msg.txt > clean.txt; git commit -S -F clean.txt"
transcript=$(mktemp)
echo '{"type":"assistant","content":[{"name":"Read"}]}' > "$transcript"
check 2 'orca bot item comment 3 --text "Draft: hi Sam, thanks for the review"'
check 2 'orca bot reply 3 --text "Reply: done"'
printf 'Draft: hi Sam\n' > "$tmp"
check 2 "orca bot item set 3 --text-file $tmp"
check 2 '"${ORCA_CLI_COMMAND:-orca}" bot item comment 3 --text "Draft: hi Sam"'
check 0 'orca bot item comment 3 --text "Worker started, PR open"'
check 0 'orca bot item list'
# Voice: a draft label in the item's own text, after any spelling of the Orca CLI.
check 0 "orca bot item comment 3 --text 'Sequence draft eligibility: PR 7 is green'"
check 0 "orca bot item comment 3 --text 'PR is open, not a draft PR'"
check 0 "orca bot reply --text 'PR 12 is still a draft, ready once CI is green'"
check 0 "orca bot item comment 3 --text 'Reviewer reply: merge at 1a2b3c4'"
check 0 "orca bot item set 3 --ask 'Draft the message to Sam now?' --option 'Draft' --option 'Later'"
check 0 "orca bot item comment 3 --text 'CI green' \\
  > /dev/null"
check 0 "gh pr list --draft --json number; orca bot item comment 3 --text 'No open PR left'"
check 0 "orca orchestration send --to w1 --body 'Draft: hi Sam'; orca bot item comment 3 --text 'Sent to the worker'"
check 0 "cat > item.md <<'EOF'
Status: CI green
EOF
orca bot item comment 3 --text-file item.md"
check 2 "orca bot item comment 3 --text 'Draft for Sam: hi Sam, fixed'"
check 2 "orca bot item comment 3 --text '**Thread reply:** hi Sam, fixed'"
check 2 "orca bot item comment 3 --text 'https://example.com/thread
> hi Sam, fixed in #12'"
check 2 '"$ORCA_CLI_COMMAND" bot item comment 3 --text "Draft: hi Sam"'
check 2 "O=orca; \$O bot item comment 3 --text 'Draft: hi Sam'"
check 2 "cat > item.md <<'EOF'
https://example.com/thread
Draft: hi Sam, fixed
EOF
orca bot item comment 3 --text-file item.md"
check 2 "printf 'Draft: hi Sam\\n' > item.md && orca bot item set 3 --text-file item.md"
check 2 "orca bot item comment 3 --text-file - <<'EOF'
Draft: hi Sam, fixed
EOF"
check 0 "orca bot item comment 3 --text-file - <<'EOF'
Status: CI green
EOF"
echo '{"name":"Skill","input":{"skill":"voice"}}' > "$transcript"
check 0 'orca bot item comment 3 --text "Draft: hi Sam, thanks for the review"'
check 0 "orca bot item set 3 --text-file $tmp"
rm -f "$transcript"; transcript=
echo '{}' | python3 guard-bash.py || fail=1
[[ "$fail" == 0 ]] && echo "hooks ok"
exit "$fail"
