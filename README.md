# VirtualJoy

On-screen virtual gamepad for touch devices on Linux, targeting Steam Game Mode / Gamescope.

## Gamescope / Steam Game Mode

Build VirtualJoy with Qt 6 and the Qt 6 layer-shell-qt runtime/development package installed. Launch it alongside the game using the included wrapper. In that game's Steam Launch Options, set:

```bash
bash "$HOME/VirtualJoy/run-with-virtualjoy.sh" %command%
```

VirtualJoy uses Gamescope's native Wayland layer-shell protocol, not an XWayland window. The surface is placed in the overlay layer and spans the game output. Its Wayland input region is restricted to the visible touch controls.

Gamescope's native touch-passthrough path hit-tests each touch against layer-shell overlay input regions. In Gamescope touch passthrough mode, touches inside VirtualJoy controls are delivered to VirtualJoy; touches outside those controls continue to the game. A touch remains routed to the surface where it began while it is held, so joystick drags remain attached to VirtualJoy.

**Important:** this requires Gamescope's touchscreen click mode to be `Passthrough`. Other touch modes emulate mouse/trackpad behavior and do not provide the mixed per-control routing this app needs. The actual setting name and availability depend on the SteamOS/Gamescope build.

## KDE Desktop Mode

KDE Desktop Mode remains useful for building and preliminary visual checks. LayerShellQt also works with Wayland compositors that implement `wlr-layer-shell`; ordinary X11 sessions are not supported by this overlay path.

## Current limitations

- The Gamescope source implements the required per-region touch routing, but it still needs on-device verification on the Legion Go 2.
- Virtual gamepad output through `/dev/uinput` is a separate stage and is not proven by visual touch feedback.
