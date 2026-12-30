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

# Keep launcher diagnostics accessible after returning from Game Mode.
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/virtualjoy"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/launcher.log"
{
    echo
    echo "===== VirtualJoy launch $(date -Is) ====="
    echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-<unset>}"
    echo "GAMESCOPE_WAYLAND_DISPLAY=${GAMESCOPE_WAYLAND_DISPLAY:-<unset>}"
    echo "QT_QPA_PLATFORM=${QT_QPA_PLATFORM:-<unset>}"
} >>"$LOG_FILE"

"$@" &
GAME_PID=$!
GAME_FINISHED=0

# Start the overlay without Steam's injected preload libraries. Keep it in the
# background, but always reap it before this launcher exits.
env -u LD_PRELOAD "$SCRIPT_DIR/VirtualJoy" >>"$LOG_FILE" 2>&1 &
OVERLAY_PID=$!

cleanup() {
    local i
    if [[ "$GAME_FINISHED" -eq 0 ]] && kill -0 "$GAME_PID" 2>/dev/null; then
        kill -TERM "$GAME_PID" 2>/dev/null || true
    fi

    if kill -0 "$OVERLAY_PID" 2>/dev/null; then
        kill -TERM "$OVERLAY_PID" 2>/dev/null || true
        # Give Qt/LayerShell a short opportunity to tear down its Wayland
        # surface cleanly before using SIGKILL as a last resort.
        for ((i = 0; i < 20; ++i)); do
            kill -0 "$OVERLAY_PID" 2>/dev/null || break
            sleep 0.1
        done
        if kill -0 "$OVERLAY_PID" 2>/dev/null; then
            echo "VirtualJoy did not stop after SIGTERM; sending SIGKILL" >>"$LOG_FILE"
            kill -KILL "$OVERLAY_PID" 2>/dev/null || true
        fi
    fi

    wait "$OVERLAY_PID" 2>/dev/null
    local overlay_status=$?
    echo "VirtualJoy exit status=$overlay_status" >>"$LOG_FILE"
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
echo "Game exit status=$GAME_STATUS" >>"$LOG_FILE"
exit "$GAME_STATUS"
