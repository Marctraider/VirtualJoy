#!/usr/bin/env python3
"""Tag the VirtualJoy X11 window for Gamescope and toggle interactive focus.

Run inside the game's Gamescope session, with the same DISPLAY as the game.
The overlay UI should use an XCB Qt platform plugin. While the X input shape
is a tiny click-through region, the game keeps input focus; when it expands
(e.g. while controls are touched), Gamescope is asked to route input to VirtualJoy.
"""
import os
import sys
import time

from Xlib import X, Xatom, display
from Xlib.error import BadWindow
from Xlib.ext import shape

TITLE = os.environ.get("VIRTUALJOY_WINDOW_TITLE", "VirtualJoy")
POLL = 0.04

def find_window(root, name_atom):
    for win in root.query_tree().children:
        try:
            prop = win.get_full_property(name_atom, X.AnyPropertyType)
            if prop and prop.value and prop.value.decode("utf-8", "replace") == TITLE:
                return win
            child = find_window(win, name_atom)
            if child:
                return child
        except (BadWindow, AttributeError):
            continue
    return None

def main():
    dpy = display.Display(os.environ.get("DISPLAY"))
    if not dpy.has_extension("SHAPE"):
        raise SystemExit("Gamescope Xwayland does not expose the X Shape extension")
    root = dpy.screen().root
    name_atom = dpy.intern_atom("_NET_WM_NAME")
    ext_overlay = dpy.intern_atom("GAMESCOPE_EXTERNAL_OVERLAY")
    steam_overlay = dpy.intern_atom("STEAM_OVERLAY")
    input_focus = dpy.intern_atom("STEAM_INPUT_FOCUS")
    cardinal = dpy.intern_atom("CARDINAL")

    win = None
    interactive = None
    print(f"Waiting for '{TITLE}' on {dpy.get_display_name()}", flush=True)
    while True:
        try:
            if win is None:
                win = find_window(root, name_atom)
                if win is None:
                    time.sleep(0.5)
                    continue
                win.change_property(ext_overlay, cardinal, 32, [1], X.PropModeReplace)
                interactive = None

            rects = win.shape_get_rectangles(shape.SK.Input).rectangles
            # Qt/XCB normally gives a full-window input region. Only enable
            # Gamescope keyboard focus in explicit touch/edit UI interaction,
            # opt-in via VIRTUALJOY_INTERACTIVE=1, to avoid stealing the game.
            now = os.environ.get("VIRTUALJOY_INTERACTIVE", "0") == "1"
            if now != interactive:
                interactive = now
                if now:
                    win.change_property(steam_overlay, cardinal, 32, [1], X.PropModeReplace)
                    win.change_property(input_focus, cardinal, 32, [1], X.PropModeReplace)
                else:
                    win.delete_property(input_focus)
                    win.delete_property(steam_overlay)
                dpy.flush()
            dpy.sync()
        except BadWindow:
            win = None
        time.sleep(POLL)

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"VirtualJoy Gamescope helper failed: {exc}", file=sys.stderr)
        raise
