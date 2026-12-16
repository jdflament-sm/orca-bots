---
name: learn
description: >-
  Turn an owner correction or a repeated review finding into a one-line rule
  in the right layer, proposed to the owner before it is applied.
---

# Learn

The owner corrects something once; every agent follows it. Rules live where agents read them, not in bot memory.

## Steps

1. Name the kind of mistake, not the case (e.g. called it done without using the changed screen as a user; skipped a step of my own process). Write the rule for that kind as one line: imperative, checkable, no story. Fix the step that let it through. Run this on your own misses without being told.
2. Pick the layer, narrowest that covers it:
   - `OWNER.md`: how this owner wants things (voice, sensitive actions, who can ask).
   - Global `CLAUDE.md` / `AGENTS.md`: the owner's rules for every repo.
   - Repo `AGENTS.md`: rules for one repo.
   - A `jd-sm-skills:code-quality` reference (in the jd-sm-skills repo, not here): a language or framework rule, with a source link.
3. Check the rule is not already there or contradicted. Update in place instead of adding a twin.
4. Write an eval case that reproduces the mistake: a small synthetic diff in `evals/fixtures/` and a `evals/cases/<name>.yaml` (format in `evals/cases/`). It fails without the rule and passes with it. No company code, names or ticket ids; the repo is public.
5. Propose it to the owner: the line, the file, the eval case, the reason. Apply only on their go.
6. Make it live; a merged PR changes nothing on the machine. Rule in this repo: once the PR is merged, in the clone (`orca repo list` gives its path; `~/orca-bots` by default) run `git switch main && git pull --ff-only && bash setup/install.sh`. `OWNER.md`: edit the source, `~/.config/orca-bots/OWNER.md`, never a bot's copy, then `bash setup/sync.sh apply` in the clone. A failed command, or a `SKIPPED` or `CONFLICT` line, means the rule is not live: tell the owner and keep the item open.

## Triggers

- The owner corrects you or a worker.
- The reviewer flags the same problem on two PRs.

## Never

- Put a rule in a bot's `MEMORY.md`. Memory holds facts, not rules.
- Apply a rule before the owner agrees.
- Invent a source for a `jd-sm-skills:code-quality` rule; link a page you opened.
- Edit an installed copy (`~/.agents/skills`, a bot's `skills/`, `SOUL.md` or `OWNER.md`): the next install overwrites it or stops on a `CONFLICT`. Change the source, then install.
