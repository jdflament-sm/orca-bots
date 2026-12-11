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
ITEM_COMMAND = r"\borca[\"}]*\s+bot\s+(item\s+(set|comment)|reply)\b"
ITEM_TEXT_FILE = r"(?:--text-file|--comment-file)[ =]+['\"]?([^\s'\"]+)"
DRAFT = r"\bdraft\b|\breply:|^\s*>"
VOICE_LOADED = r"\"skill\"\s*:\s*\"voice\""


def block(reason):
    print(f"Blocked: {reason}.", file=sys.stderr)
    sys.exit(2)


def read_file(path):
    try:
        return open(os.path.expanduser(path)).read()
    except OSError:
        return ""


hook_input = json.load(sys.stdin)
command = hook_input.get("tool_input", {}).get("command", "")
for pattern, reason in RULES:
    if re.search(pattern, command, re.I):
        block(reason)

if re.search(TEXT_COMMAND, command):
    text = command + "\n" + "\n".join(read_file(p) for p in re.findall(TEXT_FILE, command))
    if re.search(ATTRIBUTION, text, re.I):
        block("no AI attribution in commits or PR bodies")

if re.search(ITEM_COMMAND, command):
    text = command + "\n" + "\n".join(read_file(p) for p in re.findall(ITEM_TEXT_FILE, command))
    transcript = read_file(hook_input.get("transcript_path", ""))
    if re.search(DRAFT, text, re.I | re.M) and not re.search(VOICE_LOADED, transcript):
        block("load the voice skill before putting a draft on an item")
