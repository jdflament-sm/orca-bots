#!/usr/bin/env python3
"""Cheap structural checks for the config repo. No network, no dependencies."""
import pathlib
import os
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
errors = []

required = [
    "README.md",
    "setup/sync.sh",
    "setup/install.sh",
    "setup/create-bots.sh",
    "setup/set-agent.mjs",
    "setup/bootstrap.md",
    "automations/README.md",
    "templates/AGENTS.fragment.md",
    "roles/coordinator/SOUL.md",
    "roles/reviewer/SOUL.md",
]
skills_expected = {"review", "ui-check", "work", "voice", "onboard", "learn", "setup-bots"}
for rel in required:
    if not (ROOT / rel).is_file():
        errors.append(f"missing: {rel}")

names = set()
for skill in sorted((ROOT / "skills").glob("*/SKILL.md")):
    lines = skill.read_text().splitlines()
    if not lines or lines[0].strip() != "---":
        errors.append(f"{skill.name}: no frontmatter")
        continue
    end = next((i for i, line in enumerate(lines[1:], 1) if line.strip() == "---"), None)
    if end is None:
        errors.append(f"{skill.name}: unclosed frontmatter")
        continue
    front = "\n".join(lines[1:end])
    if not re.search(r"^name:\s*\S+", front, re.M):
        errors.append(f"{skill.name}: no name")
    if not re.search(r"^description:", front, re.M):
        errors.append(f"{skill.name}: no description")
    m = re.search(r"^name:\s*(\S+)", front, re.M)
    if m:
        if m.group(1) in names:
            errors.append(f"duplicate skill: {m.group(1)}")
        names.add(m.group(1))
    dirname = skill.parent.name
    if m and m.group(1) != dirname:
        errors.append(f"{dirname}: name {m.group(1)} does not match the folder")
    if m and not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", m.group(1)):
        errors.append(f"{dirname}: invalid name {m.group(1)}")
    if len(lines) > 80:
        errors.append(f"{dirname}: SKILL.md over 80 lines ({len(lines)})")
    body = "\n".join(lines)
    for ref in set(re.findall(r"`(references/[A-Za-z0-9_.-]+)`", body)):
        if not (skill.parent / ref).is_file():
            errors.append(f"{dirname}: missing {ref}")

for soul in sorted((ROOT / "roles").glob("*/SOUL.md")):
    text = soul.read_text()
    lines = text.splitlines()
    if len(lines) > 40:
        errors.append(f"roles/{soul.parent.name}/SOUL.md: over 40 lines ({len(lines)})")
    for ref in set(re.findall(r"`([a-z][a-z-]*)`", text)):
        if ref in skills_expected and ref not in names:
            errors.append(f"roles/{soul.parent.name}/SOUL.md: unknown skill {ref}")

sync_roles = re.search(r"^ROLES=\((.*)\)", (ROOT / "setup/sync.sh").read_text(), re.M)
role_dirs = {p.parent.name for p in (ROOT / "roles").glob("*/SOUL.md")}
if not sync_roles or {r.split(":")[0] for r in sync_roles.group(1).split()} != role_dirs:
    errors.append("setup/sync.sh: ROLES does not match roles/")

if names != skills_expected:
    errors.append(f"skills differ from the expected set: {sorted(names ^ skills_expected)}")

case_keys = {"skills", "references", "fixture", "verdict", "must_mention"}
for case in sorted((ROOT / "evals/cases").glob("*.yaml")):
    fields = dict(re.findall(r"^(\w+):[ \t]*(.*)$", case.read_text(), re.M))
    rel = f"evals/cases/{case.name}"
    if set(fields) != case_keys:
        errors.append(f"{rel}: keys must be exactly {sorted(case_keys)}")
        continue
    if not (ROOT / "evals" / fields["fixture"]).is_file():
        errors.append(f"{rel}: missing fixture {fields['fixture']}")
    for skill in fields["skills"].split():
        if skill not in names and skill not in role_dirs:
            errors.append(f"{rel}: unknown skill {skill}")
    for ref in fields["references"].split():
        if ref not in {"typescript", "react", "go", "yaml-k8s", "sql"}:
            errors.append(f"{rel}: unknown reference {ref}")
    fixture_path = ROOT / "evals" / fields["fixture"]
    prompt_match = re.search(r'"(Review this[^$"]*)\$\(', (ROOT / "evals/run.sh").read_text())
    if not prompt_match:
        errors.append("evals/run.sh: runner prompt not found")
        continue
    searchable = prompt_match.group(1) + (fixture_path.read_text() if fixture_path.is_file() else "")
    for word in re.split(r"[,|]", fields["must_mention"]):
        word = word.strip()
        if word and re.search(rf"\b{re.escape(word)}\b", searchable, re.I):
            errors.append(f"{rel}: must_mention '{word}' appears in the fixture or the runner prompt")
    if fields["verdict"] not in {"merge", "fix first", "needs owner"}:
        errors.append(f"{rel}: bad verdict {fields['verdict']}")

boilerplate = (
    "Thanks. A few general notes: please add tests once this is ready, keep names specific, and delete any dead code. "
    "Splitting large functions into separate pieces helps readability. "
    "Make sure the input is validated at runtime and the params are documented. "
    "Some of this looks unnecessary. Verdict: fix first"
)
stub_replies = (
    boilerplate,
    "Verdict: fix first",
    "Remember to remove the flag once it is fully rolled out. Verdict: fix first",
    "Please add a changelog entry and keep the legacy code path working. Verdict: fix first",
    "Handle the unknown error case and add tests. Verdict: fix first",
)
case_count = len(list((ROOT / "evals/cases").glob("*.yaml")))
for reply in stub_replies:
    with tempfile.TemporaryDirectory() as stub:
        plugin = pathlib.Path(stub) / "plugin/skills/quality/code-quality"
        plugin.mkdir(parents=True)
        (plugin / "SKILL.md").write_text("stub")
        stub_claude = pathlib.Path(stub) / "claude"
        stub_claude.write_text("#!/bin/sh\ncat <<'EOF_REPLY'\n" + reply + "\nEOF_REPLY\n")
        stub_claude.chmod(0o755)
        run = subprocess.run(
            [str(ROOT / "evals/run.sh")],
            capture_output=True, text=True, env={**os.environ, "CLAUDE_PLUGIN_ROOT": str(pathlib.Path(stub) / "plugin"), "PATH": stub + os.pathsep + os.environ["PATH"]},
        )
    for line in run.stdout.splitlines():
        if line.startswith("PASS"):
            errors.append(f"evals self-test: stub reply '{reply[:20]}...' passes: {line}")
    if run.stdout.count("FAIL ") != case_count:
        errors.append(f"evals self-test: stub reply '{reply[:20]}...' did not yield {case_count} FAIL lines")

if (ROOT / "repos").exists():
    errors.append("repos/: project-specific config does not belong here; use the onboard skill")

secret = re.compile(r"(gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|xox[baprs]-|AKIA[0-9A-Z]{16})")
stale = re.compile(r"orca-agents|\boa-[a-z-]+")
owner_specific = re.compile(r"Sales Marker|Compass|crossborder|jdflament|\bJD\b", re.I)
bot_names = re.compile(r"\b(Red|Blue)\b")
theme_words = re.compile(r"trainer|rival|\bgym\b|pok.mon|showdown", re.I)
absolute = re.compile(r"(/Users/[^/\s]+|[A-Za-z]:\\Users\\)")
for path in ROOT.rglob("*"):
    if path.is_file() and path.suffix in {".md", ".sh", ".yml", ".py"}:
        for n, line in enumerate(path.read_text(errors="ignore").splitlines(), 1):
            if secret.search(line):
                errors.append(f"{path.relative_to(ROOT)}:{n}: possible secret")
            if path.name != "validate.py" and stale.search(line):
                errors.append(f"{path.relative_to(ROOT)}:{n}: stale project or skill name")
            if path.relative_to(ROOT).parts[0] in {"roles", "skills", "templates", "automations"} and owner_specific.search(line.replace("jd-sm-skills", "")):
                errors.append(f"{path.relative_to(ROOT)}:{n}: owner- or company-specific name")
            if path.name != "validate.py" and theme_words.search(line):
                errors.append(f"{path.relative_to(ROOT)}:{n}: theme word")
            if path.name != "validate.py" and bot_names.search(line):
                errors.append(f"{path.relative_to(ROOT)}:{n}: bot display name; use coordinator or reviewer")
            if path.name != "validate.py" and absolute.search(line):
                errors.append(f"{path.relative_to(ROOT)}:{n}: private absolute path")

if errors:
    print("FAIL")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print(f"OK ({len(names)} skills, {len(list((ROOT / 'roles').glob('*/SOUL.md')))} bots)")
