#!/usr/bin/env python3
"""Tag the VirtualJoy X11 window for Gamescope external overlay display.

Run inside the game's Gamescope session with the same DISPLAY as the game.
By default the helper only enables the display plane and leaves input focus
with the game. Set VIRTUALJOY_TAKE_FOCUS=1 to request Gamescope overlay input
focus for this window; use that only when VirtualJoy is explicitly interactive.
"""
import os
import sys
import time
from Xlib import X, display
from Xlib.error import BadWindow

TITLE = os.environ.get("VIRTUALJOY_WINDOW_TITLE", "VirtualJoy")
POLL = 0.25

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
    root = dpy.screen().root
    name_atom = dpy.intern_atom("_NET_WM_NAME")
    ext_overlay = dpy.intern_atom("GAMESCOPE_EXTERNAL_OVERLAY")
    steam_overlay = dpy.intern_atom("STEAM_OVERLAY")
    input_focus = dpy.intern_atom("STEAM_INPUT_FOCUS")
    cardinal = dpy.intern_atom("CARDINAL")
    take_focus = os.environ.get("VIRTUALJOY_TAKE_FOCUS", "0") == "1"
    win = None

    print(f"Waiting for '{TITLE}' on {dpy.get_display_name()}", flush=True)
    while True:
        try:
            if win is None:
                win = find_window(root, name_atom)
                if win is None:
                    time.sleep(0.5)
                    continue
                win.change_property(ext_overlay, cardinal, 32, [1])
                if take_focus:
                    win.change_property(steam_overlay, cardinal, 32, [1])
                    win.change_property(input_focus, cardinal, 32, [1])
                dpy.sync()
                print(f"Marked VirtualJoy X11 window 0x{win.id:x} as Gamescope overlay", flush=True)
                if not take_focus:
                    print("Input focus left with game (default). Set VIRTUALJOY_TAKE_FOCUS=1 only for deliberate overlay interaction.", flush=True)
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
