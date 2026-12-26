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

VirtualJoy marks its XWayland window with `GAMESCOPE_EXTERNAL_OVERLAY` so Gamescope
composites it above the game. It also sets `STEAM_OVERLAY` and
`STEAM_INPUT_FOCUS` to request interactive input focus.

**Important input limitation:** Gamescope's external-overlay visibility and its
interactive input-focus path are separate mechanisms. The focus properties can
take input away from the game while the overlay is interactive. The X Shape
input region is restricted to VirtualJoy controls, but per-control touch
passthrough to the game has not yet been verified on Gamescope. Do not assume
that touches outside controls reach the game until tested on the target device.
The known third-party Gamescope workaround demonstrates whole-window
click-through versus interactive modes, not independent touch routing for
multiple regions.

## KDE Desktop Mode

KDE Desktop Mode remains useful for building and preliminary visual checks.
Gamescope-specific window properties are ignored by KWin, so foreground
behavior in KDE is not a test of the Steam Game Mode overlay.

## Current limitations

- Simultaneous VirtualJoy control input and game input through unused touch
  regions remains unverified and is the next architectural test.
- Virtual gamepad output through `/dev/uinput` is a separate stage and is not
  proven by visual touch feedback.
