# CachyOS Handheld / Gamescope implementation notes

## Two independent paths
- **Rendering:** the Qt window must be an X11 client on Gamescope's own Xwayland display and carry the `GAMESCOPE_EXTERNAL_OVERLAY` property. The Qt client should be forced to the XCB platform plugin (`QT_QPA_PLATFORM=xcb`) for this path, and the window property helper must connect to the same Xwayland display.
- **Input:** VirtualJoy creates a Linux virtual gamepad through `/dev/uinput`; the game sees these as controller events through evdev / Steam Input. The touchscreen events are consumed by the UI and translated to virtual controller events, not forwarded as pointer events to the game.

## External overlay helper (experimental)
`scripts/gamescope-overlay-attach.py` marks the Qt window titled `VirtualJoy` for Gamescope. Launch VirtualJoy inside the target Gamescope session, with the session's own `DISPLAY` and runtime environment, then launch the helper in the same environment. It requires the Arch package `python-xlib` (AUR/package naming may vary).

This helper is not a robust production integration: Qt may choose Wayland unless forced to XCB, Gamescope can use per-game isolated Xwayland servers, and a background helper may see a different display. The app should eventually set the property directly on its native X11 window after creating the QQuickWindow, and only when its platform plugin is XCB.

Upstream Gamescope's external overlay support is described in [issue #288](https://github.com/ValveSoftware/gamescope/issues/288). Gamescope code reads the `GAMESCOPE_EXTERNAL_OVERLAY` X property, and current code has handling for multiple untagged overlays in some contexts, but the effective support depends on Gamescope version/session mode. Mangoapp has historically occupied this slot persistently; see [MangoHud issue #775](https://github.com/flightlessmango/MangoHud/issues/775).

## Qt/X11
To force Qt 6 onto XCB for this experimental path, run with `QT_QPA_PLATFORM=xcb`. This is not a global recommendation: it must be launched where the Gamescope Xwayland `DISPLAY` is set. Do not start it from an unrelated desktop shell and expect its window to be visible inside Gamescope.

## uinput permissions
Check `/dev/uinput`; load with `sudo modprobe uinput`. Grant the regular logged-in user access using an appropriate udev rule or ACL. Do not run the whole Qt UI as root.

## Hardware tests required
- Confirm the game and helper use the same Gamescope Xwayland display.
- Confirm the window gets an XID and the property is set (e.g. `xprop -root` is not sufficient; inspect the actual VirtualJoy window).
- Verify Gamescope composites it above the game.
- Check whether mangoapp has reserved/claimed the overlay layer on the installed build.
- Confirm multi-touch reaches VirtualJoy and button/axis events appear from the uinput device in Steam Input and the target game.
- Test touch release and focus transitions; no stuck buttons or axes.
