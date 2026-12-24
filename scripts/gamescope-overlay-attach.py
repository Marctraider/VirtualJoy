#!/usr/bin/env python3
"""Attach the VirtualJoy Qt top-level X11 window to Gamescope's external overlay."""
import os
import sys
import time

from Xlib import X, Xatom, display
from Xlib.error import BadWindow

WINDOW_NAME = os.environ.get("VIRTUALJOY_WINDOW_TITLE", "VirtualJoy")
POLL_SECONDS = 0.25

def find_window(dpy, root, name_atom):
    for win in root.query_tree().children:
        try:
            title = win.get_wm_name()
            if title == WINDOW_NAME:
                return win
            prop = win.get_full_property(name_atom, X.AnyPropertyType)
            if prop and prop.value and prop.value.decode(errors="replace") == WINDOW_NAME:
                return win
            child = find_window(dpy, win, name_atom)
            if child:
                return child
        except (BadWindow, AttributeError):
            continue
    return None

def main():
    try:
        dpy = display.Display(os.environ.get("DISPLAY"))
    except Exception as exc:
        print(f"VirtualJoy overlay: cannot connect to Gamescope Xwayland DISPLAY: {exc}", file=sys.stderr)
        return 2

    root = dpy.screen().root
    net_wm_name = dpy.intern_atom("_NET_WM_NAME")
    external_overlay = dpy.intern_atom("GAMESCOPE_EXTERNAL_OVERLAY")
    cardinal = dpy.intern_atom("CARDINAL")

    print(f"VirtualJoy overlay: waiting for '{WINDOW_NAME}' on {dpy.get_display_name()}", flush=True)
    while True:
        win = find_window(dpy, root, net_wm_name)
        if win:
            try:
                win.change_property(external_overlay, cardinal, 32, [1], X.PropModeReplace)
                dpy.sync()
                print(f"VirtualJoy overlay: marked X11 window 0x{win.id:x}", flush=True)
                return 0
            except BadWindow:
                pass
        time.sleep(POLL_SECONDS)

if __name__ == "__main__":
    raise SystemExit(main())
