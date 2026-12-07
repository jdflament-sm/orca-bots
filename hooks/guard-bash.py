#!/usr/bin/env python3
"""PreToolUse Bash hook: blocks commands that break the owner's hard rules."""
import json
import re
import sys

RULES = [
    (r"\bgit\b.*(commit\.gpgsign=false|--no-gpg-sign)", "commits must be signed"),
    (r"\bgit\s+commit\b.*(co-authored-by|generated with)|\bgh\s+pr\s+(create|edit)\b.*(co-authored-by|generated with)",
     "no AI attribution in commits or PR bodies"),
    (r"\bgit\s+push\b.*\bassets/", "never push a branch to host screenshots"),
    (r"\bgit\s+(checkout|switch)\b.*--orphan", "never create an orphan branch"),
]

command = json.load(sys.stdin).get("tool_input", {}).get("command", "")
for pattern, reason in RULES:
    if re.search(pattern, command, re.I | re.S):
        print(f"Blocked: {reason}.", file=sys.stderr)
        sys.exit(2)
