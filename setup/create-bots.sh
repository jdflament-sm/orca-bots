#!/usr/bin/env bash
# Print the offer for the reviewer bot. Run from the coordinator's chat after it exists.
# The display name is yours: pass it as the first argument (default "Reviewer").
# Nothing is created until the owner presses "Create bot" on the card.
# If the bot folder is not named after its role, map it in ~/.config/orca-bots/folders as `reviewer=<folder>`.
# Then: `bash setup/sync.sh adopt && bash setup/sync.sh apply` installs the SOULs from roles/.
set -euo pipefail
ORCA="${ORCA_CLI_COMMAND:-/Applications/Orca.app/Contents/Resources/bin/orca}"
NAME="${1:-Reviewer}"

printf '%s bot create --offer --name %q --purpose %q --json\n' "$ORCA" "$NAME" \
  "Independent code reviewer for your PRs and your teammates' PRs. Fresh context, never writes code."
