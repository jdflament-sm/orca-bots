#!/usr/bin/env bash
# Print the Blue proposal. Run from Red's chat after Red exists.
# Nothing is created until the owner presses "Create bot" on the card.
# Then: `bash setup/sync.sh adopt && bash setup/sync.sh apply` installs the SOULs from roles/.
set -euo pipefail
ORCA="${ORCA_CLI_COMMAND:-/Applications/Orca.app/Contents/Resources/bin/orca}"

offer() { printf '%s bot create --offer --name %q --purpose %q --json\n\n' "$ORCA" "$1" "$2"; }

offer Blue "Rival: reviews any PR it is asked to, for you or a teammate. Fresh context, never writes code."
