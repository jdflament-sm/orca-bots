---
name: setup-bots
description: >-
  Install or update the orca-bots fleet (the coordinator and the reviewer) from the coordinator's chat: clone
  or pull the repo, run setup/install.sh, fill the owner profile by interview,
  create the reviewer, sync. Load when the owner says "install orca-bots", "set up the
  bots", "update the bots", or names this repo.
---

# Set up the fleet

Goal: the owner answers a few questions and presses **Create bot** once.

1. **Get the repo.** Clone it to `~/orca-bots` (or the folder the owner names); if it exists, `git pull`. Never commit to it unless asked.
2. **Install.** `bash setup/install.sh` installs the skills, creates `~/.config/orca-bots/OWNER.md` from the template if missing, copies the automation files to `~/.config/orca-bots/automations/`, and syncs SOULs into existing bots.
3. **Owner profile.** If `OWNER.md` is still the blank template, fill what you can read (git config, `gh api user`, `orca bot connectors`, the owner's global rules file, `orca repo list`). Then ask only what is missing, in one message, one line per question with a default: voice, who can ask the reviewer for reviews, reviewers per org (teams, logins, @copilot) and repos to skip, sensitive actions, solo or team mode. Write the file; show a 5-line summary.
4. **Create the reviewer.** Ask what to call the bots (any name; names stay inside Orca and never appear in produced work; default "Coordinator" and "Reviewer"). Run `bash setup/create-bots.sh <name>`, and tell the owner to press **Create bot** on the card.
5. **Sync.** Once the reviewer exists: `bash setup/install.sh` again. Renamed bot folders go in `~/.config/orca-bots/folders` as `role=folder`.
6. **Names and avatars.** Tell the owner they can rename the bots and set avatars in Orca's bot settings (local only), after creating or syncing them.
7. **Permissions.** Offer once to allow routine commands globally (read, build, git read and rebase, `gh pr view`) while keeping push, merge, posts and prod on ask.

Update later ("update the bots", or a PR merged in this repo): in the clone, `git switch main && git pull --ff-only`, then `bash setup/install.sh`. Never install from another branch or a worktree.
