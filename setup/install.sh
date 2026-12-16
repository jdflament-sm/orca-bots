#!/usr/bin/env bash
# One-shot, idempotent install. Safe to re-run after `git pull`.
#   1. installs the jd-sm-skills plugin (code-quality, tenant-scope, ...) for Claude Code
#   2. installs the skills for any agent that reads ~/.agents/skills (and Claude Code via symlink)
#   3. creates your owner profile from the template (if missing)
#   4. installs each bot's SOUL.md + OWNER.md into the bots that exist
#   5. copies automations/ (prompt files and prechecks) to $CONF/automations
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="${ORCA_BOTS_CONFIG:-$HOME/.config/orca-bots}"
AGENTS_SKILLS="$HOME/.agents/skills"
CLAUDE_SKILLS="$HOME/.claude/skills"
MARK=".orca-bots"

echo "== plugin"
claude plugin marketplace add jdflament-sm/skills || true
claude plugin install jd-sm-skills@jd-sm-skills
claude plugin update jd-sm-skills@jd-sm-skills || true

echo "== skills"
mkdir -p "$AGENTS_SKILLS" "$CLAUDE_SKILLS"
for s in "$ROOT"/skills/*/; do
  n="$(basename "$s")"
  dst="$AGENTS_SKILLS/$n"
  if [[ -e "$dst" && ! -f "$dst/$MARK" ]]; then
    echo "  SKIPPED $n: $dst exists and was not installed by orca-bots (rename it or remove it, then re-run)" >&2
    continue
  fi
  rsync -a --delete "$s" "$dst/"
  touch "$dst/$MARK"
  if [[ ! -e "$CLAUDE_SKILLS/$n" && ! -L "$CLAUDE_SKILLS/$n" ]]; then
    ln -s "$dst" "$CLAUDE_SKILLS/$n"
  elif [[ "$(readlink "$CLAUDE_SKILLS/$n" 2>/dev/null)" != "$dst" ]]; then
    echo "  SKIPPED $n for Claude Code: $CLAUDE_SKILLS/$n exists and is not our symlink (rename it or remove it, then re-run)" >&2
  fi
  echo "  $n"
done

for d in "$AGENTS_SKILLS"/*/; do
  n="$(basename "$d")"
  [[ -f "$d$MARK" && ! -d "$ROOT/skills/$n" ]] || continue
  rm -rf "$d"
  [[ "$(readlink "$CLAUDE_SKILLS/$n" 2>/dev/null)" == "${d%/}" ]] && rm "$CLAUDE_SKILLS/$n"
  echo "  removed $n (no longer in the repo)"
done

for n in coordinator; do
  for link in "$CLAUDE_SKILLS/$n" "$AGENTS_SKILLS/$n"; do
    [[ -L "$link" && "$(readlink "$link")" == *orca-coordinator* ]] && rm "$link" && echo "  removed retired $link"
  done
done

echo "== hook"
mkdir -p "$CONF"
cp "$ROOT/hooks/guard-bash.py" "$CONF/guard-bash.py"
python3 - "$CONF/guard-bash.py" <<'PY'
import json, pathlib, sys
cmd = f"python3 {sys.argv[1]}"
path = pathlib.Path.home() / ".claude" / "settings.json"
settings = json.loads(path.read_text()) if path.exists() else {}
pre = settings.setdefault("hooks", {}).setdefault("PreToolUse", [])
if not any(h.get("command") == cmd for e in pre for h in e.get("hooks", [])):
    pre.append({"matcher": "Bash", "hooks": [{"type": "command", "command": cmd}]})
    path.parent.mkdir(exist_ok=True)
    path.write_text(json.dumps(settings, indent=2, ensure_ascii=False) + "\n")
print("  guard-bash.py")
PY

echo "== automations"
rsync -a --delete "$ROOT/automations/" "$CONF/automations/"
echo "  $CONF/automations"

echo "== owner profile"
mkdir -p "$CONF"
if [[ -f "$CONF/OWNER.md" ]]; then
  echo "  kept $CONF/OWNER.md"
  grep -q "^## Reviewers" "$CONF/OWNER.md" || echo "  note: OWNER.md has no '## Reviewers' section; copy it from templates/OWNER.md and fill it in"
else
  cp "$ROOT/templates/OWNER.md" "$CONF/OWNER.md"
  echo "  created $CONF/OWNER.md (the coordinator fills it with you: say 'set up my owner profile')"
fi
touch "$CONF/folders"

echo "== bots"
bash "$ROOT/setup/sync.sh" adopt >/dev/null 2>&1 || true
bash "$ROOT/setup/sync.sh" apply || true

echo
echo "Done. Reviewer bot missing? In the coordinator's chat: 'create the reviewer bot'."
