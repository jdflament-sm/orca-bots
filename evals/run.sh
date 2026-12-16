#!/usr/bin/env bash
# Runs every evals/cases/*.yaml headless and grades the reply with grep.
# Local script: uses your own Claude Code login; run it before merging a skill change.
cd "$(dirname "$0")/.."

field() { sed -n "s/^$2: *//p" "$1" | head -1; }
fail=0
quality="${CLAUDE_PLUGIN_ROOT:-$HOME/.claude/plugins/marketplaces/jd-sm-skills}/skills/quality/code-quality"
[ -f "$quality/SKILL.md" ] || { echo "jd-sm-skills code-quality not found at $quality (run setup/install.sh or set CLAUDE_PLUGIN_ROOT)" >&2; exit 1; }

for case in evals/cases/*.yaml; do
  name=$(basename "$case" .yaml)
  prompt_files=""
  for skill in $(field "$case" skills); do
    if [ -f "roles/$skill/SOUL.md" ]; then prompt_files+=" roles/$skill/SOUL.md"; else prompt_files+=" skills/$skill/SKILL.md"; fi
  done
  prompt_files+=" $quality/SKILL.md"
  for ref in $(field "$case" references); do prompt_files+=" $quality/references/$ref.md"; done
  system=$(cat $prompt_files)
  reply=$(claude -p --safe-mode --tools "" --no-session-persistence --system-prompt "$system" \
    "Review this pull request. $(cat "evals/$(field "$case" fixture)")") || { echo "FAIL $name: claude exited non-zero"; fail=1; continue; }

  problems=""
  verdict=$(field "$case" verdict)
  last=$(printf '%s\n' "$reply" | grep -i 'verdict:' | tail -1)
  printf '%s' "$last" | grep -qiE "verdict:[*[:space:]]*${verdict}([^a-z]|$)" || problems+=" verdict(want '$verdict', got '$last')"
  IFS=',' read -ra words <<< "$(field "$case" must_mention)"
  for word in "${words[@]}"; do
    word=$(echo "$word" | xargs)
    [ -z "$word" ] || printf '%s' "$reply" | grep -qiwE -- "($word)" || problems+=" missing('$word')"
  done

  if [ -z "$problems" ]; then echo "PASS $name"; else echo "FAIL $name:$problems"; fail=1; fi
done
exit $fail
