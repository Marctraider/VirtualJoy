# VirtualJoy
On-screen virtual gamepad for touch devices on Linux.

## Desktop use
Launch your game in windowed/borderless mode, then launch VirtualJoy.

## Gamescope / Steam Game Mode (experimental)
Gamescope runs games in an isolated Xwayland display. A normal desktop Wayland window cannot be relied on to appear over a game running inside that nested display. The Gamescope external-overlay path requires an X11 window on Gamescope's own Xwayland display and the `GAMESCOPE_EXTERNAL_OVERLAY` X atom. See [ValveSoftware/gamescope#288](https://github.com/ValveSoftware/gamescope/issues/288).

An experimental X11 helper is provided in `scripts/gamescope-overlay-attach.py`. Launch VirtualJoy inside the target Gamescope session with `QT_QPA_PLATFORM=xcb`, then run the helper in the same environment. It tags the window with `GAMESCOPE_EXTERNAL_OVERLAY`; it is not yet a production Qt integration.

### Input
VirtualJoy emits Linux gamepad events via `/dev/uinput`. Gamescope does not need to receive the touchscreen events: the game should see the virtual gamepad through Linux evdev / Steam Input. The backend now uses modern uinput setup ioctls and reports when device creation fails. Ensure the `uinput` kernel module is loaded and the launching user has write access to `/dev/uinput`.

Test in Desktop Mode first:
```sh
sudo modprobe uinput
ls -l /dev/uinput
```
For a temporary permission test (not a recommended permanent security policy):
```sh
sudo setfacl -m u:$USER:rw /dev/uinput
```
Run VirtualJoy, then check whether the device appears:
```sh
grep -A8 -B2 -i VirtualJoy /proc/bus/input/devices
```
Verify it in Steam Input and the target game's controller settings.

### Current limitations
- An experimental X11 helper is provided in `scripts/gamescope-overlay-attach.py`; it still requires manual launch inside the actual Gamescope session and has not been hardware-tested.
- The Qt/QML UI uses a transparent top-level window and still needs testing on the target Gamescope/Xwayland build.
- Touch/focus behavior needs testing while preserving the game's own controls.
- Mangoapp/MangoHud may contend for the external overlay plane; availability depends on the Gamescope build and current session.
