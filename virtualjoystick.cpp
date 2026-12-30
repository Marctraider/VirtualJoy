// virtualjoystick.cpp
#include "virtualjoystick.h"
#include <fcntl.h>
#include <unistd.h>
#include <cstring>
#include <iostream>
#include <QDebug>
#include <algorithm>
#include <QTimer>
#include <QHash>
#include <linux/input-event-codes.h>


VirtualJoystick::VirtualJoystick(QObject *parent) : QObject(parent), absolute_mouse_fd(-1), relative_mouse_fd(-1), keyboard_fd(-1) {
   uinput_fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if(uinput_fd < 0) {
        perror("open");
    }

    ioctl(uinput_fd, UI_SET_EVBIT, EV_ABS);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_X);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_Y);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_RX);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_RY);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_Z);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_RZ);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT0X);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT0Y);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT1X);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT1Y);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT2X);
    ioctl(uinput_fd, UI_SET_ABSBIT, ABS_HAT2Y);
    ioctl(uinput_fd, UI_SET_EVBIT, EV_KEY);
    ioctl(uinput_fd, UI_SET_EVBIT, EV_SYN);

    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_A);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_B);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_X);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_Y);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_START);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_SELECT);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_MODE);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_BASE); // Steam Deck Quick Access button
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_THUMB);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_THUMB2);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_THUMBL);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_THUMBR);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TRIGGER_HAPPY1);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TRIGGER_HAPPY2);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TRIGGER_HAPPY3);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TRIGGER_HAPPY4);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_DPAD_UP);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_DPAD_DOWN);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_DPAD_LEFT);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_DPAD_RIGHT);

    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TL);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TR);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TL2);
    ioctl(uinput_fd, UI_SET_KEYBIT, BTN_TR2);

    struct uinput_user_dev uidev;
    memset(&uidev, 0, sizeof(uidev));
    snprintf(uidev.name, UINPUT_MAX_NAME_SIZE, "Valve Software Steam Deck Controller");
    // Match the Steam Deck built-in controller identity. Steam/SDL then
    // recognize BTN_MODE as the Steam button and BTN_BASE as Quick Access.
    // The previous generic IDs were treated as an ordinary gamepad, so
    // Steam's handheld system-button actions were never associated with it.
    uidev.id.bustype = BUS_USB;
    uidev.id.vendor  = 0x28de;
    uidev.id.product = 0x1205;
    uidev.id.version = 0x0111;

    // Define axis range
    uidev.absmin[ABS_X] = -32767;
    uidev.absmax[ABS_X] = 32767;
    uidev.absflat[ABS_X] = 15;
    uidev.absmin[ABS_Y] = -32767;
    uidev.absmax[ABS_Y] = 32767;
    uidev.absflat[ABS_X] = 15;

    uidev.absmin[ABS_RX] = -32767;
    uidev.absmax[ABS_RX] = 32767;
    uidev.absflat[ABS_RX] = 15;
    uidev.absmin[ABS_RY] = -32767;
    uidev.absmax[ABS_RY] = 32767;
    uidev.absflat[ABS_RY] = 15;
    uidev.absmin[ABS_Z] = 0; uidev.absmax[ABS_Z] = 255;
    uidev.absmin[ABS_RZ] = 0; uidev.absmax[ABS_RZ] = 255;
    const int hatAxes[] = {ABS_HAT0X, ABS_HAT1X, ABS_HAT2X, ABS_HAT0Y, ABS_HAT1Y, ABS_HAT2Y};
    for (int axis : hatAxes) {
        uidev.absmin[axis] = -1;
        uidev.absmax[axis] = 1;
    }

    write(uinput_fd, &uidev, sizeof(uidev));
    ioctl(uinput_fd, UI_DEV_CREATE);

    // Keep mouse events on their own uinput device. Mixing EV_REL/BTN_LEFT
    // into the gamepad makes Gamescope classify the gamepad as a mouse and
    // can expose a desktop cursor instead of clean gamepad input.
    relative_mouse_fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (relative_mouse_fd >= 0) {
        ioctl(relative_mouse_fd, UI_SET_EVBIT, EV_REL);
        ioctl(relative_mouse_fd, UI_SET_RELBIT, REL_X);
        ioctl(relative_mouse_fd, UI_SET_RELBIT, REL_Y);
        ioctl(relative_mouse_fd, UI_SET_EVBIT, EV_KEY);
        ioctl(relative_mouse_fd, UI_SET_KEYBIT, BTN_LEFT);
        ioctl(relative_mouse_fd, UI_SET_KEYBIT, BTN_RIGHT);
        ioctl(relative_mouse_fd, UI_SET_EVBIT, EV_SYN);
        ioctl(relative_mouse_fd, UI_SET_PROPBIT, INPUT_PROP_POINTER);
        struct uinput_user_dev mousedev{};
        snprintf(mousedev.name, UINPUT_MAX_NAME_SIZE, "VirtualJoy Relative Mouse");
        mousedev.id.bustype = BUS_USB;
        mousedev.id.vendor = 0x1234;
        mousedev.id.product = 0x5681;
        mousedev.id.version = 1;
        if (write(relative_mouse_fd, &mousedev, sizeof(mousedev)) == sizeof(mousedev))
            ioctl(relative_mouse_fd, UI_DEV_CREATE);
        else {
            close(relative_mouse_fd);
            relative_mouse_fd = -1;
        }
    }

    // A separate direct-input device provides absolute touch coordinates.
    absolute_mouse_fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (absolute_mouse_fd >= 0) {
        ioctl(absolute_mouse_fd, UI_SET_EVBIT, EV_ABS);
        ioctl(absolute_mouse_fd, UI_SET_ABSBIT, ABS_X);
        ioctl(absolute_mouse_fd, UI_SET_ABSBIT, ABS_Y);
        ioctl(absolute_mouse_fd, UI_SET_EVBIT, EV_KEY);
        ioctl(absolute_mouse_fd, UI_SET_KEYBIT, BTN_TOUCH);
        ioctl(absolute_mouse_fd, UI_SET_KEYBIT, BTN_TOOL_FINGER);
        ioctl(absolute_mouse_fd, UI_SET_EVBIT, EV_SYN);
        ioctl(absolute_mouse_fd, UI_SET_PROPBIT, INPUT_PROP_DIRECT);
        struct uinput_user_dev touchdev{};
        snprintf(touchdev.name, UINPUT_MAX_NAME_SIZE, "VirtualJoy Absolute Touchpad");
        touchdev.id.bustype = BUS_USB;
        touchdev.id.vendor = 0x1234;
        touchdev.id.product = 0x5679;
        touchdev.id.version = 1;
        touchdev.absmin[ABS_X] = 0;
        touchdev.absmax[ABS_X] = 1919;
        touchdev.absmin[ABS_Y] = 0;
        touchdev.absmax[ABS_Y] = 1199;
        if (write(absolute_mouse_fd, &touchdev, sizeof(touchdev)) == sizeof(touchdev))
            ioctl(absolute_mouse_fd, UI_DEV_CREATE);
        else {
            close(absolute_mouse_fd);
            absolute_mouse_fd = -1;
        }
    }
    // A keyboard uinput device supplies SteamOS shortcuts (Shift+Tab, Steam+X).
    keyboard_fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (keyboard_fd >= 0) {
        ioctl(keyboard_fd, UI_SET_EVBIT, EV_KEY);
        ioctl(keyboard_fd, UI_SET_EVBIT, EV_SYN);
        for (int code = 1; code <= KEY_MAX; ++code)
            ioctl(keyboard_fd, UI_SET_KEYBIT, code);
        struct uinput_user_dev keyboard{};
        snprintf(keyboard.name, UINPUT_MAX_NAME_SIZE, "VirtualJoy System Keyboard");
        keyboard.id.bustype = BUS_USB;
        keyboard.id.vendor = 0x1234;
        keyboard.id.product = 0x5680;
        keyboard.id.version = 1;
        if (write(keyboard_fd, &keyboard, sizeof(keyboard)) == sizeof(keyboard))
            ioctl(keyboard_fd, UI_DEV_CREATE);
        else {
            close(keyboard_fd);
            keyboard_fd = -1;
        }
    }
    sleep(1);
}


VirtualJoystick::~VirtualJoystick() {
    if (relative_mouse_fd >= 0) {
        ioctl(relative_mouse_fd, UI_DEV_DESTROY);
        close(relative_mouse_fd);
    }
    if (keyboard_fd >= 0) {
        ioctl(keyboard_fd, UI_DEV_DESTROY);
        close(keyboard_fd);
    }
    if (absolute_mouse_fd >= 0) {
        ioctl(absolute_mouse_fd, UI_DEV_DESTROY);
        close(absolute_mouse_fd);
    }
    if (uinput_fd >= 0) {
        ioctl(uinput_fd, UI_DEV_DESTROY);
        close(uinput_fd);
    }
}

void VirtualJoystick::emit_event(uint16_t type, uint16_t code, int32_t value) {
    struct input_event ev{};
    ev.type = type;
    ev.code = code;
    ev.value = value;
    ev.time.tv_sec = 0;
    ev.time.tv_usec = 0;
    write(uinput_fd, &ev, sizeof(ev));
}

void VirtualJoystick::moveAxisXY(int x, int y) {
    emit_event(EV_ABS, ABS_X, x);
    emit_event(EV_SYN, SYN_REPORT, 0);
    emit_event(EV_ABS, ABS_Y, y);
    emit_event(EV_SYN, SYN_REPORT, 0);

}

void VirtualJoystick::moveAxisRXY(int x, int y) {
    emit_event(EV_ABS, ABS_RX, x);
    emit_event(EV_SYN, SYN_REPORT, 0);
    emit_event(EV_ABS, ABS_RY, y);
    emit_event(EV_SYN, SYN_REPORT, 0);

}

void VirtualJoystick::moveMouse(int dx, int dy) {
    if (relative_mouse_fd < 0 || (dx == 0 && dy == 0)) return;
    struct input_event ev{};
    if (dx != 0) { ev.type = EV_REL; ev.code = REL_X; ev.value = dx; write(relative_mouse_fd, &ev, sizeof(ev)); }
    if (dy != 0) { ev.type = EV_REL; ev.code = REL_Y; ev.value = dy; write(relative_mouse_fd, &ev, sizeof(ev)); }
    ev.type = EV_SYN; ev.code = SYN_REPORT; ev.value = 0; write(relative_mouse_fd, &ev, sizeof(ev));
}

void VirtualJoystick::keyboardChordTap(int firstCode, int secondCode) {
    if (keyboard_fd < 0) return;
    keyboardKey(firstCode, true);
    keyboardKey(secondCode, true);
    QTimer::singleShot(150, this, [this, firstCode, secondCode]() {
        keyboardKey(secondCode, false);
        keyboardKey(firstCode, false);
    });
}

void VirtualJoystick::keyboardChordTap3(int firstCode, int secondCode, int thirdCode) {
    if (keyboard_fd < 0) return;
    keyboardKey(firstCode, true);
    keyboardKey(secondCode, true);
    keyboardKey(thirdCode, true);
    QTimer::singleShot(180, this, [this, firstCode, secondCode, thirdCode]() {
        keyboardKey(thirdCode, false);
        keyboardKey(secondCode, false);
        keyboardKey(firstCode, false);
    });
}

void VirtualJoystick::keyboardKey(int code, bool pressed) {
    if (keyboard_fd < 0) return;
    struct input_event ev{};
    ev.type = EV_KEY;
    ev.code = static_cast<uint16_t>(code);
    ev.value = pressed ? 1 : 0;
    write(keyboard_fd, &ev, sizeof(ev));
    ev.type = EV_SYN;
    ev.code = SYN_REPORT;
    ev.value = 0;
    write(keyboard_fd, &ev, sizeof(ev));
}


void VirtualJoystick::steamChord(int buttonCode) {
    if (uinput_fd < 0 || (buttonCode != BTN_A && buttonCode != BTN_X))
        return;

    // Serialize Guide chords so rapid taps cannot interleave their button
    // edges or leave the Guide button logically held.
    pendingSteamChords.enqueue(buttonCode);
    if (!steamChordActive)
        startNextSteamChord();
}

void VirtualJoystick::startNextSteamChord() {
    if (pendingSteamChords.isEmpty()) {
        steamChordActive = false;
        return;
    }

    steamChordActive = true;
    const int buttonCode = pendingSteamChords.dequeue();
    button(BTN_MODE, 1);
    QTimer::singleShot(120, this, [this, buttonCode]() {
        button(buttonCode, 1);
        QTimer::singleShot(450, this, [this, buttonCode]() {
            button(buttonCode, 0);
            QTimer::singleShot(80, this, [this]() {
                button(BTN_MODE, 0);
                startNextSteamChord();
            });
        });
    });
}


void VirtualJoystick::keyboardKeyByName(const QString &key, bool pressed) {
    static const QHash<QString, int> codes = [] {
        QHash<QString, int> m;
        const int letters[] = { KEY_A, KEY_B, KEY_C, KEY_D, KEY_E, KEY_F, KEY_G, KEY_H, KEY_I, KEY_J, KEY_K, KEY_L, KEY_M,
                                KEY_N, KEY_O, KEY_P, KEY_Q, KEY_R, KEY_S, KEY_T, KEY_U, KEY_V, KEY_W, KEY_X, KEY_Y, KEY_Z };
        const QString alphabet = QStringLiteral("ABCDEFGHIJKLMNOPQRSTUVWXYZ");
        for (int i = 0; i < alphabet.size(); ++i) m.insert(QString(alphabet.at(i)), letters[i]);
        const int digits[] = { KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9 };
        for (int i = 0; i < 10; ++i) m.insert(QString::number(i), digits[i]);
        for (int i = 1; i <= 12; ++i) m.insert(QStringLiteral("F%1").arg(i), KEY_F1 + i - 1);
        for (int i = 13; i <= 24; ++i) m.insert(QStringLiteral("F%1").arg(i), KEY_F13 + i - 13);
        m.insert(QStringLiteral("Space"), KEY_SPACE); m.insert(QStringLiteral("Enter"), KEY_ENTER); m.insert(QStringLiteral("Escape"), KEY_ESC);
        m.insert(QStringLiteral("Tab"), KEY_TAB); m.insert(QStringLiteral("Backspace"), KEY_BACKSPACE); m.insert(QStringLiteral("Delete"), KEY_DELETE);
        m.insert(QStringLiteral("Insert"), KEY_INSERT); m.insert(QStringLiteral("Home"), KEY_HOME); m.insert(QStringLiteral("End"), KEY_END);
        m.insert(QStringLiteral("PageUp"), KEY_PAGEUP); m.insert(QStringLiteral("PageDown"), KEY_PAGEDOWN); m.insert(QStringLiteral("Up"), KEY_UP);
        m.insert(QStringLiteral("Down"), KEY_DOWN); m.insert(QStringLiteral("Left"), KEY_LEFT); m.insert(QStringLiteral("Right"), KEY_RIGHT);
        m.insert(QStringLiteral("CapsLock"), KEY_CAPSLOCK); m.insert(QStringLiteral("NumLock"), KEY_NUMLOCK); m.insert(QStringLiteral("ScrollLock"), KEY_SCROLLLOCK);
        m.insert(QStringLiteral("PrintScreen"), KEY_SYSRQ); m.insert(QStringLiteral("Pause"), KEY_PAUSE); m.insert(QStringLiteral("Menu"), KEY_MENU);
        m.insert(QStringLiteral("Minus"), KEY_MINUS); m.insert(QStringLiteral("Equal"), KEY_EQUAL); m.insert(QStringLiteral("LeftBracket"), KEY_LEFTBRACE);
        m.insert(QStringLiteral("RightBracket"), KEY_RIGHTBRACE); m.insert(QStringLiteral("Backslash"), KEY_BACKSLASH); m.insert(QStringLiteral("Semicolon"), KEY_SEMICOLON);
        m.insert(QStringLiteral("Apostrophe"), KEY_APOSTROPHE); m.insert(QStringLiteral("Comma"), KEY_COMMA); m.insert(QStringLiteral("Period"), KEY_DOT); m.insert(QStringLiteral("Slash"), KEY_SLASH);
        for (int i = 0; i < 10; ++i) m.insert(QStringLiteral("Numpad%1").arg(i), KEY_KP0 + i);
        m.insert(QStringLiteral("NumpadAdd"), KEY_KPPLUS); m.insert(QStringLiteral("NumpadSubtract"), KEY_KPMINUS);
        m.insert(QStringLiteral("NumpadMultiply"), KEY_KPASTERISK); m.insert(QStringLiteral("NumpadDivide"), KEY_KPSLASH);
        m.insert(QStringLiteral("NumpadEnter"), KEY_KPENTER); m.insert(QStringLiteral("NumpadDecimal"), KEY_KPDOT);
        m.insert(QStringLiteral("LCtrl"), KEY_LEFTCTRL); m.insert(QStringLiteral("RCtrl"), KEY_RIGHTCTRL);
        m.insert(QStringLiteral("LShift"), KEY_LEFTSHIFT); m.insert(QStringLiteral("RShift"), KEY_RIGHTSHIFT);
        m.insert(QStringLiteral("LAlt"), KEY_LEFTALT); m.insert(QStringLiteral("RAlt"), KEY_RIGHTALT);
        m.insert(QStringLiteral("LSuper"), KEY_LEFTMETA); m.insert(QStringLiteral("RSuper"), KEY_RIGHTMETA);
        return m;
    }();
    const auto it = codes.constFind(key);
    if (it != codes.constEnd()) keyboardKey(it.value(), pressed);
}

void VirtualJoystick::moveAbsoluteMouse(int x, int y, bool pressed) {
    if (absolute_mouse_fd < 0) return;
    struct input_event ev{};
    ev.type = EV_ABS; ev.code = ABS_X; ev.value = std::max(0, std::min(1919, x));
    write(absolute_mouse_fd, &ev, sizeof(ev));
    ev.type = EV_ABS; ev.code = ABS_Y; ev.value = std::max(0, std::min(1199, y));
    write(absolute_mouse_fd, &ev, sizeof(ev));
    ev.type = EV_KEY; ev.code = BTN_TOOL_FINGER; ev.value = pressed ? 1 : 0;
    write(absolute_mouse_fd, &ev, sizeof(ev));
    ev.type = EV_KEY; ev.code = BTN_TOUCH; ev.value = pressed ? 1 : 0;
    write(absolute_mouse_fd, &ev, sizeof(ev));
    ev.type = EV_SYN; ev.code = SYN_REPORT; ev.value = 0;
    write(absolute_mouse_fd, &ev, sizeof(ev));
}

void VirtualJoystick::mouseButton(int code, int value) {
    if (relative_mouse_fd < 0) return;
    if (code != BTN_LEFT && code != BTN_RIGHT) return;
    struct input_event ev{};
    ev.type = EV_KEY; ev.code = static_cast<uint16_t>(code); ev.value = value;
    write(relative_mouse_fd, &ev, sizeof(ev));
    ev.type = EV_SYN; ev.code = SYN_REPORT; ev.value = 0;
    write(relative_mouse_fd, &ev, sizeof(ev));
}

void VirtualJoystick::button(int code, int value) {
    emit_event(EV_KEY, code, value);
    emit_event(EV_SYN, SYN_REPORT, 0);
}
