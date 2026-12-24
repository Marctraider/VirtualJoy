# CachyOS Handheld / Gamescope implementation notes

## Intended architecture
1. Render VirtualJoy in an X11 client created on Gamescope's own Xwayland display.
2. Register that X window with Gamescope using the `GAMESCOPE_EXTERNAL_OVERLAY` X property.
3. Keep the Qt touch UI receiving touch events on that window.
4. Send button and axis events to a Linux virtual gamepad via `/dev/uinput`. This is independent of the window compositor and should reach Steam Input/the game through the kernel input stack.

Do not forward overlay pointer events to the game window: the virtual gamepad is the proper boundary.

## Session requirement
In Game Mode, an app launched from the host desktop may connect to a different display/server from the game's Xwayland. Launch the app inside the Gamescope session environment (including that session's `DISPLAY` and runtime environment) to register an overlay.

Upstream Gamescope documents the external application overlay flow in [ValveSoftware/gamescope issue #288](https://github.com/ValveSoftware/gamescope/issues/288): open an X window and set the `GAMESCOPE_EXTERNAL_OVERLAY` property. It is not equivalent to `_NET_WM_STATE_ABOVE` or Qt's `WindowStaysOnTopHint`.

## Permissions
For development, check `/dev/uinput` and grant the regular user access through a udev rule or ACL. Avoid running the full Qt UI as root.

## Hardware tests still required
- Launch from the actual CachyOS Handheld Game Mode session; confirm `DISPLAY` targets Gamescope Xwayland.
- Set `GAMESCOPE_EXTERNAL_OVERLAY` on the Qt top-level X11 window and verify it appears above a running game.
- Check whether mangoapp has claimed the external-overlay slot.
- Confirm touch events reach Qt while the game remains visible.
- Inspect `/proc/bus/input/devices` and test the virtual pad in Steam Input and the game.
- Test simultaneous touches, axis recentering, and focus/visibility changes.
