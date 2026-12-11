# Automations

Optional. Each runs on a schedule in a new chat of its bot. An automation on the reviewer sends the coordinator a question when the owner must decide; otherwise its result stays in its own chat.

`setup/install.sh` copies this folder to `~/.config/orca-bots/automations/`. The automation's prompt points at a prompt file there, plus its local values. Prechecks need `gh` and `jq`; their state goes in `~/.local/state/orca-bots/`. Values specific to you (org, team, channel, page) live in `OWNER.md` or in the precheck arguments, never in these files.

```bash
ORCA="${ORCA_CLI_COMMAND:-orca}"
A='$HOME/.config/orca-bots/automations'
```

## Cleanup (coordinator, daily)

Closes idle terminals and removes worktrees whose work has shipped.

```bash
$ORCA automations create --name "Cleanup" --bot "<coordinator name>" \
  --trigger "0 18 * * *" --timezone <tz> --runs-in new --results-to chat \
  --prompt "Read ~/.config/orca-bots/automations/cleanup.md and do it." \
  --disabled --json
```

## PR comments (reviewer, weekday hours)

Triages review comments on your open PRs and asks for a go. The org comes from `OWNER.md` (Projects).

```bash
$ORCA automations create --name "PR comments" --bot "<reviewer name>" \
  --trigger "0 9-19 * * 1-5" --timezone <tz> --runs-in new --results-to chat \
  --precheck "$A/precheck-pr-comments.sh <org>" --precheck-timeout 60 \
  --prompt "Read ~/.config/orca-bots/automations/pr-comments.md and do it. Coordinator: bot:<coordinator name>." \
  --disabled --json
```

## PR review (reviewer, four times a weekday)

Reviews teammates' PRs that request you or your team. Review style and the review-request channel come from `OWNER.md` (Voice, Who can ask).

```bash
P="$A/precheck-pr-reviews.sh <org> --team <org/team> --skip-repo <repo>"
$ORCA automations create --name "PR review" --bot "<reviewer name>" \
  --trigger "15 9,12,15,18 * * 1-5" --timezone <tz> --runs-in new --results-to chat \
  --precheck "$P" --precheck-timeout 60 \
  --prompt "Read ~/.config/orca-bots/automations/pr-review.md and do it. Precheck: $P. Coordinator: bot:<coordinator name>." \
  --disabled --json
```

## Contributions page (coordinator, weekly check)

Refreshes your contributions page. Fill the `OWNER.md` section "Contributions page" first. The last argument is the minimum days between runs: 6 for weekly, 13 for every two weeks.

```bash
$ORCA automations create --name "Contributions page" --bot "<coordinator name>" \
  --trigger "0 10 * * 1" --timezone <tz> --runs-in new --results-to chat \
  --precheck "$A/precheck-interval.sh contributions 13" --precheck-timeout 60 \
  --prompt "Read ~/.config/orca-bots/automations/contributions.md and do it." \
  --disabled --json
```

## Watch a PR (the coordinator runs this itself)

One wait on CI, conflicts, reviews, comments, merge and close for that PR, deadline 2 hours. Needs the GitHub connector (`orca bot connectors --offer github`).

```bash
$ORCA automations watch-pr owner/repo#123 --bot "<coordinator name>" \
  --prompt "Send each failure or review comment to the PR's worker; say when it is ready to merge" --json
```

## Manage

```bash
$ORCA automations list --json
$ORCA automations run <id> --json      # manual test, bypasses precheck
$ORCA automations edit <id> --enabled --json
$ORCA automations runs --id <id> --json
$ORCA automations remove <id> --json
```

Never enable before a manual `run` you approve. `run` skips the precheck, so run the precheck by hand and read its exit code (0 runs, 1 skips, 2 or more is broken). A schedule gets a precheck when a cheap command can tell there is nothing to do. With the GitHub connector, an `--on` event can replace a schedule (`orca automations trigger-options`).
