#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -eq 0 ]]; then
    echo "Usage: bash run-with-virtualjoy.sh <game command> [args...]" >&2
    exit 2
fi

# Start the game first, then launch VirtualJoy as its helper process. Both
# inherit the same Steam/Gamescope environment and therefore share XWayland.
"$@" &
GAME_PID=$!

"$SCRIPT_DIR/VirtualJoy" &
OVERLAY_PID=$!

cleanup() {
    kill "$OVERLAY_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

wait "$GAME_PID"
GAME_STATUS=$?
exit "$GAME_STATUS"
