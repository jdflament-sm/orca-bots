#!/usr/bin/env python3
"""PreToolUse Bash hook: blocks commands that break the owner's hard rules.

Rules read the commands that run, split the way the shell splits them: a command or flag
named inside a quoted argument or a heredoc body is text, not a command."""
import json
import os
import re
import sys

PREFIX_WORDS = {"{", "!", "env", "command", "sudo", "nohup", "xargs", "if", "elif", "while", "until", "then", "do", "else", "time"}
ORCA = r"(.*/)?orca(-\w+)?|\$.+"
SKILL_LIST = re.compile(r"Load (work|(jd-sm-skills:)?code-quality|ui-check|review|voice)\b", re.I)
ATTRIBUTION = re.compile(r"^[^\w\n]*(co-authored-by:[^\n]*(claude|anthropic)|generated with \[?claude)", re.I | re.M)
DRAFT = re.compile(r"^[\s*#>_-]*((updated|reply|thread|holding|short|new)\s+)?(draft|reply)\b[^\n]{0,90}:|^\s*>", re.I | re.M)
VOICE_LOADED = r"\"skill\"\s*:\s*\"voice\""
HEREDOC = re.compile(r"<<(-?)\s*\\?(['\"]?)([\w.-]+)\2")
REDIRECT = re.compile(r"&?[<>]+(&[0-9-]*)?\|?")


def block(reason):
    print(f"Blocked: {reason}.", file=sys.stderr)
    sys.exit(2)


def read_file(path):
    try:
        return open(os.path.expanduser(path), errors="replace").read()
    except OSError:
        return ""


def index_or_end(text, sub, start):
    found = text.find(sub, start)
    return len(text) if found < 0 else found


def split_commands(text, i=0, nested=False):
    """Commands in shell text, as dicts of words (quotes removed), redirect targets and heredoc bodies.
    ; & | ( ) and newlines split commands, except inside quotes or $(...); backslash-newline joins lines.
    "piped" marks a command that reads the output of the one before. Commands inside $(...) or backticks
    come first. Returns the commands and the index after the closing ) when nested."""
    commands = [{"words": [], "redirects": [], "heredocs": [], "piped": False}]
    substituted = []
    word, is_target, pending_heredocs = None, False, []

    def end_word():
        nonlocal word, is_target
        if word is not None:
            commands[-1]["redirects" if is_target else "words"].append(word)
            word, is_target = None, False

    while i < len(text):
        c = text[i]
        if text.startswith("\\\n", i):
            i += 2
        elif c == "\\":
            word, i = (word or "") + text[i + 1:i + 2], i + 2
        elif c == "'":
            end = index_or_end(text, "'", i + 1)
            word, i = (word or "") + text[i + 1:end], end + 1
        elif c == '"':
            part, i, inner = read_double_quoted(text, i + 1)
            word, substituted = (word or "") + part, substituted + inner
        elif text.startswith("$(", i):
            inner, end = split_commands(text, i + 2, nested=True)
            word, i, substituted = (word or "") + text[i:end], end, substituted + inner
        elif c == "`":
            end = index_or_end(text, "`", i + 1)
            inner, _ = split_commands(text[:end], i + 1)
            word, i, substituted = (word or "") + text[i:end + 1], end + 1, substituted + inner
        elif c == "#" and word is None:
            i = index_or_end(text, "\n", i)
        elif c in " \t":
            end_word()
            i += 1
        elif HEREDOC.match(text, i):
            end_word()
            m = HEREDOC.match(text, i)
            pending_heredocs.append((m.group(3), m.group(1), commands[-1]))
            i = m.end()
        elif c in "<>" or text.startswith("&>", i):
            if word and word.isdigit():
                word = None
            end_word()
            m = REDIRECT.match(text, i)
            is_target, i = not m.group(1), m.end()
        elif c == ")" and nested:
            end_word()
            return substituted + commands, i + 1
        elif c in ";&|()\n":
            end_word()
            i += 1
            if c == "\n":
                for delimiter, dash, owner in pending_heredocs:
                    body, i = read_heredoc(text, i, delimiter, dash)
                    owner["heredocs"].append(body)
                pending_heredocs = []
            commands.append({"words": [], "redirects": [], "heredocs": [], "piped": c == "|"})
        else:
            word, i = (word or "") + c, i + 1
    end_word()
    return substituted + commands, i


def read_double_quoted(text, i):
    part, substituted = "", []
    while i < len(text) and text[i] != '"':
        if text[i] == "\\" and text[i + 1:i + 2] in ('"', "\\", "$", "`", "\n"):
            part, i = part + ("" if text[i + 1] == "\n" else text[i + 1]), i + 2
        elif text.startswith("$(", i):
            inner, end = split_commands(text, i + 2, nested=True)
            part, i, substituted = part + text[i:end], end, substituted + inner
        elif text[i] == "`":
            end = index_or_end(text, "`", i + 1)
            inner, _ = split_commands(text[:end], i + 1)
            part, i, substituted = part + text[i:end + 1], end + 1, substituted + inner
        else:
            part, i = part + text[i], i + 1
    return part, i + 1, substituted


def read_heredoc(text, i, delimiter, dash):
    lines = []
    while i < len(text):
        end = index_or_end(text, "\n", i)
        line, i = text[i:end], end + 1
        if (line.lstrip("\t") if dash else line) == delimiter:
            break
        lines.append(line)
    return "\n".join(lines), i


def flag_values(args, *names):
    values = []
    for k, arg in enumerate(args):
        for name in names:
            if arg == name and k + 1 < len(args):
                values.append(args[k + 1])
            elif name.startswith("--") and arg.startswith(name + "="):
                values.append(arg[len(name) + 1:])
    return values


def git_subcommand_args(words):
    """Words after `git` and its global options, or None when this is not a git command."""
    if os.path.basename(words[0]) != "git":
        return None
    k = 1
    while k < len(words) and words[k].startswith("-"):
        k += 2 if words[k] in ("-C", "-c", "--git-dir", "--work-tree", "--namespace") else 1
    return words[k:]


def gh_api_bodies(args):
    bodies = []
    for field in flag_values(args, "-f", "-F", "--field", "--raw-field"):
        if field.startswith("body="):
            bodies.append(read_file(field[6:]) if field.startswith("body=@") else field[5:])
    for path in flag_values(args, "--input"):
        payload = read_file(path)
        try:
            payload = str(json.loads(payload).get("body", payload))
        except (ValueError, AttributeError):
            pass
        bodies.append(payload)
    return bodies


def file_texts(paths, command, earlier):
    """Text a command reads from the files it names: the file, what an earlier command in the same call
    writes to it (an echo or printf, or a heredoc) and, for - (stdin), its heredoc and the command piped into it."""
    texts = []
    for path in paths:
        if path == "-":
            texts += command["heredocs"]
            writers = earlier[-1:] if command["piped"] else []
        else:
            texts.append(read_file(path))
            writers = [c for c in earlier if path in c["redirects"]]
        for writer in writers:
            if writer["words"][:1] in (["echo"], ["printf"]):
                texts += [word.replace("\\n", "\n") for word in writer["words"][1:]]
            texts += writer["heredocs"]
    return texts


def published_texts(words, command, earlier):
    """Text a git commit or a gh command publishes under the owner's name."""
    git_args = git_subcommand_args(words)
    if git_args and git_args[0] == "commit":
        return git_args + file_texts(flag_values(git_args, "-F", "--file"), command, earlier)
    if words[0] != "gh":
        return []
    if words[1:2] == ["api"]:
        return gh_api_bodies(words[2:])
    if words[1:3] in (["pr", "create"], ["pr", "edit"], ["pr", "comment"], ["pr", "review"], ["issue", "create"], ["issue", "comment"]):
        return words[3:] + file_texts(flag_values(words[3:], "-F", "--body-file"), command, earlier)
    return []


def violation(words, command, earlier, transcript_path):
    git_args = git_subcommand_args(words)
    if git_args is not None:
        global_options = [w.lower() for w in words[1:len(words) - len(git_args)]]
        if "commit.gpgsign=false" in global_options or "--no-gpg-sign" in git_args:
            return "commits must be signed"
        if git_args[:1] == ["push"] and any(re.search(r"\bassets/", w) for w in git_args[1:]):
            return "never push a branch to host screenshots"
        if git_args[:1] in (["checkout"], ["switch"]) and "--orphan" in git_args:
            return "never create an orphan branch"
    if any(ATTRIBUTION.search(text) for text in published_texts(words, command, earlier)):
        return "no AI attribution in commits or PR bodies"
    if not re.fullmatch(ORCA, words[0]):
        return None
    if words[1:3] == ["orchestration", "worker-start"]:
        args = words[3:]
        if not any(a in ("--task-title", "--help") or a.startswith("--task-title=") for a in args):
            return "worker-start needs --task-title '<TICKET>: <job>'"
        briefs = flag_values(args, "--spec") + [read_file(p) for p in flag_values(args, "--spec-file")]
        if any(SKILL_LIST.match(brief.lstrip()) for brief in briefs):
            return "a worker brief starts with the goal, not a skill list"
    if words[1:4] in (["bot", "item", "set"], ["bot", "item", "comment"]) or words[1:3] == ["bot", "reply"]:
        args = words[3:] if words[2] == "reply" else words[4:]
        texts = args + file_texts(flag_values(args, "--text-file", "--comment-file"), command, earlier)
        if any(DRAFT.search(text) for text in texts) and not re.search(VOICE_LOADED, read_file(transcript_path)):
            return "load the voice skill before putting a draft on an item"
    return None


def wrapped_script(words):
    """The script that `sh|bash|zsh -c <script>` or `eval <script>` runs, or None."""
    if words[0] == "eval":
        return " ".join(words[1:])
    if os.path.basename(words[0]) not in ("sh", "bash", "zsh"):
        return None
    for k, word in enumerate(words[1:-1], 1):
        if not re.fullmatch(r"-\w+", word):
            return None
        if "c" in word:
            return words[k + 1]
    return None


def check_script(text, transcript_path):
    commands, _ = split_commands(text)
    for index, command in enumerate(commands):
        words = command["words"]
        while words and (words[0] in PREFIX_WORDS or re.match(r"\w+=", words[0])):
            words = words[1:]
        if not words:
            continue
        script = wrapped_script(words)
        if script is not None:
            check_script(script, transcript_path)
        reason = violation(words, command, commands[:index], transcript_path)
        if reason:
            block(reason)


hook_input = json.load(sys.stdin)
check_script(hook_input.get("tool_input", {}).get("command", ""), hook_input.get("transcript_path", ""))
