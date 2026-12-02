# Orca bots

Two Orca bots and seven shared skills for any senior engineer, solo or in a team. Correct something once and every agent follows it. Everything personal lives in one local `OWNER.md`, never here. **No secrets.**

## Bots

| Bot | Job |
| --- | --- |
| **Red** | Trainer: your only contact. Splits work, dispatches workers, keeps items, verifies CI and Blue's verdict, reports. Never reviews code. |
| **Blue** | Rival: reviews any PR it is asked to, for you or a teammate. Fresh context, never writes code. Solo mode gates worker PRs; team mode posts comment reviews on request. |

Workers are not bots: Red starts one per task in its own worktree, and the worker owns its PR until checks are green.

## Skills

Open [Agent Skills](https://agentskills.io/specification) format: `SKILL.md` with `name` and `description`, details in `references/` loaded on demand. Any agent that reads skills can use them.

| Skill | Used by | What |
| --- | --- | --- |
| `work` | Workers | Scope, own worktree, signed commits, screenshots, own the PR until green |
| `code-quality` | Workers and Blue | What good code is; `references/` for TypeScript, React, Go, YAML/Kubernetes, SQL |
| `review` | Blue | Review process, ranked findings, verdict |
| `ui-check` | Workers and Blue | Browser pass, screenshots, one design pass |
| `voice` | Everyone | The owner's tone for comments, drafts, tickets |
| `onboard` | Red | New repo to project profile |
| `learn` | Red and Blue | A correction becomes a one-line rule in the right layer |
| `ob-setup` | Red | Installer |

## Rule layers

A rule lives in exactly one layer. `learn` proposes it to the owner before applying.

1. `OWNER.md`: how this owner wants things (voice, sensitive actions, who can ask).
2. Global `CLAUDE.md` / `AGENTS.md`: the owner's rules for every repo.
3. Repo `AGENTS.md`: rules for one repo.
4. Skill references: language and framework rules, each with a source.

Bot `MEMORY.md` holds facts, never rules.

## Install

1. In Orca, create a bot named **Red**.
2. In Red's chat: "install orca-bots from https://github.com/jdflament-sm/orca-bots".

Manually:

```bash
git clone https://github.com/jdflament-sm/orca-bots ~/orca-bots
bash ~/orca-bots/setup/install.sh        # skills, OWNER.md, SOULs
$EDITOR ~/.config/orca-bots/OWNER.md
bash ~/orca-bots/setup/create-bots.sh    # prints the Blue offer: run it in Red's chat
bash ~/orca-bots/setup/install.sh        # again, once Blue exists
```

Update: tell Red "update the bots". `setup/sync.sh` updates a SOUL only while the local copy still matches the last applied one; diverged files are skipped and saved as `*.orca-bots.conflict`. `install.sh` never overwrites a skill folder it did not install.

## Layout

| Path | Purpose |
| --- | --- |
| `roles/<bot>/SOUL.md` | Canonical SOUL per bot |
| `skills/` | The skills above |
| `templates/` | `OWNER.md` and an optional `AGENTS.md` marker block |
| `automations/` | Optional Orca automations, all waking Red |
| `setup/` | Install, sync, bot offer, validator (`python3 setup/validate.py`) |

## Avatars

`assets/avatars/red.png` and `blue.png` are Pokémon Showdown trainer sprites ([red](https://play.pokemonshowdown.com/sprites/trainers/red.png), [blue](https://play.pokemonshowdown.com/sprites/trainers/blue.png)). Characters © Nintendo / Game Freak / The Pokémon Company; private use only. Upload them in each bot's settings.

## License

MIT. See [LICENSE](LICENSE).
