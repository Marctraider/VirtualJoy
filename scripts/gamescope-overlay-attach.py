#!/usr/bin/env python3
"""Tag the VirtualJoy X11 window as a Gamescope external overlay."""
import os
import sys
import time
from Xlib import X, Xatom, display
from Xlib.error import BadWindow

TITLE = os.environ.get("VIRTUALJOY_WINDOW_TITLE", "VirtualJoy")
POLL = 0.25

def find_window(root, name_atom):
    for win in root.query_tree().children:
        try:
            title = win.get_wm_name()
            if title == TITLE:
                return win
            prop = win.get_full_property(name_atom, X.AnyPropertyType)
            if prop and prop.value and prop.value.decode(errors="replace") == TITLE:
                return win
            child = find_window(win, name_atom)
            if child:
                return child
        except (BadWindow, AttributeError):
            continue
    return None

def main():
    try:
        dpy = display.Display(os.environ.get("DISPLAY"))
    except Exception as exc:
        print(f"Cannot connect to Gamescope Xwayland DISPLAY: {exc}", file=sys.stderr)
        return 2
    root = dpy.screen().root
    name_atom = dpy.intern_atom("_NET_WM_NAME")
    overlay_atom = dpy.intern_atom("GAMESCOPE_EXTERNAL_OVERLAY")
    cardinal = dpy.intern_atom("CARDINAL")
    print(f"Waiting for '{TITLE}' on {dpy.get_display_name()}", flush=True)
    while True:
        win = find_window(root, name_atom)
        if win:
            try:
                # Xlib format=32 expects protocol CARDINAL values as 32-bit longs.
                win.change_property(overlay_atom, cardinal, 32, [1], X.PropModeReplace)
                dpy.sync()
                print(f"Marked VirtualJoy X11 window 0x{win.id:x} as Gamescope overlay", flush=True)
                return 0
            except BadWindow:
                pass
        time.sleep(POLL)

if __name__ == "__main__":
    raise SystemExit(main())
