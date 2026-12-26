# VirtualJoy

On-screen virtual gamepad for touch devices on Linux, targeting Steam Game Mode / Gamescope.

## Gamescope / Steam Game Mode

Build VirtualJoy, then use the included launch wrapper for each game that should
have touch controls. In that game's Steam Launch Options, set:

```bash
bash "$HOME/VirtualJoy/run-with-virtualjoy.sh" %command%
```

The wrapper starts the game and VirtualJoy as sibling processes, so both inherit
the same Steam/Gamescope XWayland display. It closes VirtualJoy when the game exits.

VirtualJoy uses Gamescope's XWayland overlay integration. It marks its window with
`STEAM_OVERLAY` and `STEAM_INPUT_FOCUS` before the window is mapped. Gamescope
then keeps the window in its interactive overlay plane and directs touch input to it.

The window's native input shape is restricted to the visible gamepad controls.
Touches on controls go to VirtualJoy; touches outside those regions should continue
to the game underneath. The input shape is refreshed while controls are moved or
resized.

When `DISPLAY` is available and `QT_QPA_PLATFORM` has not been explicitly set,
VirtualJoy selects Qt's `xcb` platform plugin automatically. This is intentional:
Gamescope's supported third-party overlay mechanism is an XWayland window, not a
Wayland layer-shell surface. An explicit `QT_QPA_PLATFORM` setting is respected.

## KDE Desktop Mode

KDE Desktop Mode remains useful for building and preliminary visual checks.
On KDE Wayland, the app can run through XWayland. Gamescope-specific window
properties are ignored by KWin, so foreground behavior in KDE is not a test of
the Steam Game Mode overlay.

## Current limitations

- Actual Gamescope touch routing and click-through still require verification
  in Steam Game Mode on the target handheld.
- Virtual gamepad output through `/dev/uinput` is a separate stage and is not
  proven by visual touch feedback.
