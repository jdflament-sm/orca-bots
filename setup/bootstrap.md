# Bootstrap checklist

The coordinator does all of this through the `setup-bots` skill; this list is for checking or doing it by hand.

1. **Coordinator**: create it in Orca's Bots sidebar.
2. **Install**: `bash setup/install.sh` (also removes the retired orca-coordinator `coordinator` skill links; skills, `~/.config/orca-bots/OWNER.md`, SOULs, the automation files in `~/.config/orca-bots/automations/`; every skill is copied into each bot's `skills/` folder, refreshed on each sync; that is what Orca's Skills section lists). Re-run after every `git pull`.
3. **Owner profile**: fill `~/.config/orca-bots/OWNER.md`; renamed bot folders go in `~/.config/orca-bots/folders` as `role=folder`.
4. **Reviewer**: `bash setup/create-bots.sh` prints the offer; run it, press **Create bot**, then `bash setup/install.sh` again.
5. **Agent**: Claude by default; `node setup/set-agent.mjs <agent>` switches both bots.
6. **Permissions**: allow routine commands; keep push, merge, posts and prod on ask.
7. **Connectors**: code host on the coordinator and the reviewer; tracker and chat where the coordinator needs them. Without a connector no GitHub, Linear or Slack event can wake a bot, and every automation falls back to a schedule (`orca bot connectors --offer github`).
8. **Automations**: create only what you need from `automations/README.md`, test with `run`, then enable.
