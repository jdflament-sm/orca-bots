#!/usr/bin/env bash
# Runs every evals/cases/*.yaml headless and grades the reply with grep.
# CI sets ANTHROPIC_API_KEY (runs with --bare); locally your normal login works.
cd "$(dirname "$0")/.."

field() { sed -n "s/^$2: *//p" "$1" | head -1; }
fail=0
bare=${ANTHROPIC_API_KEY:+--bare}

for case in evals/cases/*.yaml; do
  name=$(basename "$case" .yaml)
  prompt_files=""
  for skill in $(field "$case" skills); do prompt_files+=" skills/$skill/SKILL.md"; done
  for ref in $(field "$case" references); do prompt_files+=" skills/code-quality/references/$ref.md"; done
  system=$(cat $prompt_files)
  reply=$(claude -p $bare --tools "" --no-session-persistence --system-prompt "$system" \
    "Review this pull request. $(cat "evals/$(field "$case" fixture)")") || { echo "FAIL $name: claude exited non-zero"; fail=1; continue; }

  problems=""
  verdict=$(field "$case" verdict)
  last=$(printf '%s\n' "$reply" | grep -i 'verdict:' | tail -1)
  printf '%s' "$last" | grep -qi "verdict:.*$verdict" || problems+=" verdict(want '$verdict', got '$last')"
  IFS=',' read -ra words <<< "$(field "$case" must_mention)"
  for word in "${words[@]}"; do
    word=$(echo "$word" | xargs)
    [ -z "$word" ] || printf '%s' "$reply" | grep -qi -- "$word" || problems+=" missing('$word')"
  done

  if [ -z "$problems" ]; then echo "PASS $name"; else echo "FAIL $name:$problems"; fail=1; fi
done
exit $fail
