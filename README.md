# VirtualJoy

On-screen virtual gamepad for touch devices on Linux.

![VirtualJoy](screenshot.png)

## Usage

Launch VirtualJoy and place it above the game or application you want to control. Use the **Mode** button to switch between normal, move, and resize modes.

## Selective click-through (X11/XWayland)

On X11 and XWayland, VirtualJoy limits the window's native input region to the gamepad controls. Touches/clicks on the controls are handled by VirtualJoy; unused transparent areas are passed to the window underneath.

The current implementation uses the X Shape input-region extension and links against `libX11` and `libXext`. On Arch-based systems, the development headers are provided by the X11 libraries packages.

If your KDE session is Wayland, launch the application on XWayland for this feature:

```bash
QT_QPA_PLATFORM=xcb ./VirtualJoy
```

On other Qt platform plugins, the app continues to run but selective click-through is not currently enabled. The native input region is recalculated while the window is visible so moving/resizing controls in edit modes is reflected.

## Current limitations

- Selective click-through currently targets X11/XWayland; native Wayland input-region support is not implemented.
- Always-on-top behavior is a separate concern and still needs verification against normal KDE windows and Gamescope.
- Gamescope external-overlay registration and touch delivery have not yet been validated on handheld hardware.
