# Automations

Optional. Create disabled, inspect, run once, then enable. Every automation wakes the coordinator, so you keep one chat. The coordinator creates these per project after `onboard`, with the owner's go.

```bash
ORCA=/Applications/Orca.app/Contents/Resources/bin/orca
REPO=owner/repo   # scope with in=owner/repo
```

## PR opened (solo mode)

```bash
$ORCA automations create --name "Coordinator: PR opened" --bot "<coordinator name>" \
  --on "github.pull_request_opened in=$REPO" --runs-in chat --results-to none \
  --prompt "A PR opened. If a worker owns it, ask the reviewer to gate it. Report only if the owner must act." \
  --disabled --json
```

## Review requested

```bash
$ORCA automations create --name "Coordinator: review requested" --bot "<coordinator name>" \
  --on "github.review_requested in=$REPO" --runs-in chat --results-to chat \
  --prompt "A review was requested. Ask the reviewer to review it with a comment review only, then summarize for the owner." \
  --disabled --json
```

## Queue sweep (catches what events miss)

The precheck exits non-zero (skip, no tokens) when there is nothing to do.

```bash
$ORCA automations create --name "Coordinator: queue sweep" --bot "<coordinator name>" \
  --trigger "0 */2 * * *" --runs-in chat --results-to none \
  --precheck "test \"\$(gh pr list --repo $REPO --json number --jq length)\" -gt 0" \
  --prompt "Sweep: red CI, conflicts, stalled workers. Hand each to its worker; stay silent if nothing changed." \
  --disabled --json
```

## Watch a PR (the coordinator runs this itself)

One wait on CI, conflicts, reviews, comments, merge and close for that PR, deadline 2 hours. Needs the GitHub connector (`orca bot connectors --offer github`).

```bash
$ORCA automations watch-pr owner/repo#123 --bot "<coordinator name>" \
  --prompt "Send each failure or review comment to the PR's worker; say when it is ready to merge" --json
```

## PR review sweep (no code-host connector)

For owners whose bot has no code-host connector, so nothing else wakes it on a review.

```bash
$ORCA automations create --name "Coordinator: PR review sweep" --bot "<coordinator name>" \
  --trigger "0 9-18 * * 1-5" --runs-in chat --results-to none \
  --precheck "test \"\$(gh pr list --repo $REPO --author @me --json number --jq length)\" -gt 0" \
  --prompt "For each open bot PR, read unresolved review threads and new reviews. Send each to the PR's worker, or start one in the PR's workspace. Never merge. When every requested reviewer approved and 0 threads are open, tell the owner and stop." \
  --disabled --json
```

## Cleanup (recommended, daily)

Closes settled worker terminals and removes merged worktrees, so the coordinator never does.

```bash
$ORCA automations create --name "Coordinator: cleanup" --bot "<coordinator name>" \
  --trigger "0 18 * * *" --runs-in new --results-to none \
  --prompt "Close settled worker terminals and remove worktrees whose PR is merged or closed. Keep any with uncommitted work and list them." \
  --disabled --json
```

Check `orca automations create --help` for the event names your Orca build supports.

## Manage

```bash
$ORCA automations list --json
$ORCA automations run <id> --json      # manual test, bypasses precheck
$ORCA automations edit <id> --enabled --json
$ORCA automations runs --id <id> --json
$ORCA automations remove <id> --json
```

Never enable before a manual `run` produces a report you approve. Prefer events over schedules; every schedule gets a `--precheck`.
