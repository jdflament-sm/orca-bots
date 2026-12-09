#!/usr/bin/env python3
"""PreToolUse Bash hook: blocks commands that break the owner's hard rules."""
import json
import os
import re
import sys

ONE = r"[^;&|\n]*"
RULES = [
    (rf"\bgit\b{ONE}(commit\.gpgsign=false|--no-gpg-sign)", "commits must be signed"),
    (rf"\bgit\s+push\b{ONE}\bassets/", "never push a branch to host screenshots"),
    (rf"\bgit\s+(checkout|switch)\b{ONE}--orphan", "never create an orphan branch"),
    (rf"\borchestration\s+worker-start\b(?!{ONE}--(task-title|help))", "worker-start needs --task-title '<TICKET>: <job>'"),
    (rf"\borchestration\s+worker-start\b{ONE}--spec[ =]+['\"]Load (work|code-quality|ui-check|review|voice)\b", "a worker brief starts with the goal, not a skill list"),
]
TEXT_COMMAND = r"\b(git\s+commit|gh\s+pr\s+(create|edit|comment))\b"
ATTRIBUTION = r"co-authored-by:[^\n]*(claude|anthropic)|generated with \[?claude"
TEXT_FILE = r"(?:--body-file|--file|-F)[ =]+['\"]?([^\s'\"]+)"


def block(reason):
    print(f"Blocked: {reason}.", file=sys.stderr)
    sys.exit(2)


def read_file(path):
    try:
        return open(os.path.expanduser(path)).read()
    except OSError:
        return ""


command = json.load(sys.stdin).get("tool_input", {}).get("command", "")
for pattern, reason in RULES:
    if re.search(pattern, command, re.I):
        block(reason)

if re.search(TEXT_COMMAND, command):
    text = command + "\n" + "\n".join(read_file(p) for p in re.findall(TEXT_FILE, command))
    if re.search(ATTRIBUTION, text, re.I):
        block("no AI attribution in commits or PR bodies")
