#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -eq 0 ]]; then
    echo "Usage: bash run-with-virtualjoy.sh <game command> [args...]" >&2
    exit 2
fi

# In embedded Steam Game Mode, Gamescope always exports its client socket as
# GAMESCOPE_WAYLAND_DISPLAY. It may not export WAYLAND_DISPLAY unless native
# Wayland exposure is enabled, so explicitly select the Gamescope socket.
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

"$SCRIPT_DIR/VirtualJoy" >>"$LOG_FILE" 2>&1 &
OVERLAY_PID=$!

cleanup() {
    kill "$OVERLAY_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

wait "$GAME_PID"
GAME_STATUS=$?
exit "$GAME_STATUS"
