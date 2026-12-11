# Orca bots

Two Orca bots and seven shared skills for any senior engineer, solo or in a team. Correct something once and every agent follows it. Everything personal lives in one local `OWNER.md`, never here. **No secrets.**

## Bots

| Role | Job |
| --- | --- |
| **Coordinator** | The owner's only contact. Splits work, dispatches workers, keeps items, verifies CI and the reviewer's verdict, reports. Never reviews code. |
| **Reviewer** | Reviews any PR it is asked to, for the owner or a teammate. Fresh context, never writes code. Solo mode gates worker PRs; team mode posts comment reviews on request. |

The names are yours: call the bots anything. They stay inside Orca and never appear in code, commits, PRs, comments or tickets. Role folders and skills use the neutral role names.

Workers are not bots: the coordinator starts one per task in its own worktree, and the worker owns its PR until checks are green.

## Skills

Open [Agent Skills](https://agentskills.io/specification) format: `SKILL.md` with `name` and `description`, details in `references/` loaded on demand. Any agent that reads skills can use them.

| Skill | Used by | What |
| --- | --- | --- |
| `work` | Workers | Scope, own worktree, signed commits, screenshots, own the PR until green |
| `code-quality` | Workers and reviewer | What good code is; `references/` for TypeScript, React, Go, YAML/Kubernetes, SQL |
| `review` | Reviewer | Review process, ranked findings, verdict |
| `ui-check` | Workers and reviewer | Browser pass, screenshots, one design pass |
| `voice` | Everyone | The owner's tone for comments, drafts, tickets |
| `onboard` | Coordinator and reviewer | New repo to project profile |
| `learn` | Coordinator and reviewer | A correction becomes a one-line rule in the right layer |
| `setup-bots` | Coordinator | Installer |

## Rule layers

A rule lives in exactly one layer. `learn` proposes it to the owner before applying.

1. `OWNER.md`: how this owner wants things (voice, sensitive actions, who can ask).
2. Global `CLAUDE.md` / `AGENTS.md`: the owner's rules for every repo.
3. Repo `AGENTS.md`: rules for one repo.
4. Skill references: language and framework rules, each with a source.

Bot `MEMORY.md` holds facts, never rules.

## Install

1. In Orca, create the coordinator bot under any name.
2. In its chat: "install orca-bots from https://github.com/jdflament-sm/orca-bots".

Manually:

```bash
git clone https://github.com/jdflament-sm/orca-bots ~/orca-bots
bash ~/orca-bots/setup/install.sh        # skills, OWNER.md, SOULs, automations
$EDITOR ~/.config/orca-bots/OWNER.md
bash ~/orca-bots/setup/create-bots.sh    # prints the reviewer offer (pass a display name): run it in the coordinator's chat
bash ~/orca-bots/setup/install.sh        # again, once the reviewer bot exists
```

Name the two bots whatever you like and set their avatars in Orca's bot settings (local only). The repo, skills and everything the bots produce say only coordinator and reviewer; a SOUL title is not a display name.

Update: tell the coordinator "update the bots". `setup/sync.sh` also copies every skill into each bot's `<bot home>/skills/` (where Orca lists them; links are not listed), refreshed on each sync. `install.sh` installs skills machine-wide; the per-bot copy is what Orca lists, and a new chat loads it. A bot's own skill folder of the same name is never overwritten (CONFLICT, skipped). It updates a bot's SOUL.md and OWNER.md only while the local copy still matches the last applied one; a locally edited file is kept and the new version is saved next to it as `*.orca-bots.conflict`. `install.sh` never overwrites a skill folder it did not install.

## Layout

| Path | Purpose |
| --- | --- |
| `roles/<role>/SOUL.md` | Canonical SOUL per role (`coordinator`, `reviewer`) |
| `skills/` | The skills above |
| `templates/` | `OWNER.md` and an optional `AGENTS.md` marker block |
| `automations/` | Optional Orca automations: prompt files and prechecks, copied by `install.sh` to `~/.config/orca-bots/automations/` |
| `hooks/` | `guard-bash.py`, a Claude Code PreToolUse hook that blocks unsigned commits, AI attribution, screenshot branches (`install.sh` registers it in `~/.claude/settings.json`; test: `bash hooks/test.sh`) |
| `setup/` | Install, sync, bot offer, validator (`python3 setup/validate.py`) |
| `evals/` | Behaviour evals for skills: run `evals/run.sh` with your own Claude Code login before merging a skill change |

## Avatars

None are shipped. Pick your own picture per bot and upload it in the bot's settings; keep personal choices out of the repo.

## License

MIT. See [LICENSE](LICENSE).
