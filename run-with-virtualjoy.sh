#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -eq 0 ]]; then
    echo "Usage: bash run-with-virtualjoy.sh <game command> [args...]" >&2
    exit 2
fi

# In embedded Steam Game Mode, Gamescope always exports its client socket as
# GAMESCOPE_WAYLAND_DISPLAY. Explicitly select that socket for the overlay.
if [[ -n "${GAMESCOPE_WAYLAND_DISPLAY:-}" ]]; then
    export WAYLAND_DISPLAY="$GAMESCOPE_WAYLAND_DISPLAY"
    export QT_QPA_PLATFORM=wayland
    export QT_WAYLAND_SHELL_INTEGRATION=layer-shell
fi

"$@" &
GAME_PID=$!
GAME_FINISHED=0

# Start the overlay without Steam's injected preload libraries. Keep it in the
# background, but always reap it before this launcher exits.
"$SCRIPT_DIR/VirtualJoy" &
OVERLAY_PID=$!

cleanup() {
    if [[ "$GAME_FINISHED" -eq 0 ]] && kill -0 "$GAME_PID" 2>/dev/null; then
        kill -TERM "$GAME_PID" 2>/dev/null || true
    fi

    if kill -0 "$OVERLAY_PID" 2>/dev/null; then
        kill -TERM "$OVERLAY_PID" 2>/dev/null || true
    fi

    wait "$OVERLAY_PID" 2>/dev/null || true
    if [[ "$GAME_FINISHED" -eq 0 ]]; then
        wait "$GAME_PID" 2>/dev/null || true
    fi
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

wait "$GAME_PID"
GAME_STATUS=$?
GAME_FINISHED=1
exit "$GAME_STATUS"
