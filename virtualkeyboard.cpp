#include "virtualkeyboard.h"

#include <linux/input.h>
#include <linux/uinput.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <cstring>
#include <QDebug>

QHash<QString, int> VirtualKeyboard::keyCodes()
{
    static const QHash<QString, int> codes = [] {
        QHash<QString, int> map;
        const int letterCodes[] = {
            KEY_A, KEY_B, KEY_C, KEY_D, KEY_E, KEY_F, KEY_G,
            KEY_H, KEY_I, KEY_J, KEY_K, KEY_L, KEY_M, KEY_N,
            KEY_O, KEY_P, KEY_Q, KEY_R, KEY_S, KEY_T, KEY_U,
            KEY_V, KEY_W, KEY_X, KEY_Y, KEY_Z
        };
        for (int i = 0; i < 26; ++i)
            map.insert(QString(QChar(static_cast<ushort>('A' + i))), letterCodes[i]);
        for (int i = 1; i <= 9; ++i)
            map.insert(QString::number(i), KEY_1 + i - 1);
        map.insert(QStringLiteral("0"), KEY_0);

        for (int i = 1; i <= 10; ++i)
            map.insert(QStringLiteral("F%1").arg(i), KEY_F1 + i - 1);
        for (int i = 13; i <= 24; ++i)
            map.insert(QStringLiteral("F%1").arg(i), KEY_F13 + i - 13);

        map.insert(QStringLiteral("Space"), KEY_SPACE);
        map.insert(QStringLiteral("Enter"), KEY_ENTER);
        map.insert(QStringLiteral("Escape"), KEY_ESC);
        map.insert(QStringLiteral("Tab"), KEY_TAB);
        map.insert(QStringLiteral("Backspace"), KEY_BACKSPACE);
        map.insert(QStringLiteral("Delete"), KEY_DELETE);
        map.insert(QStringLiteral("Insert"), KEY_INSERT);
        map.insert(QStringLiteral("Home"), KEY_HOME);
        map.insert(QStringLiteral("End"), KEY_END);
        map.insert(QStringLiteral("PageUp"), KEY_PAGEUP);
        map.insert(QStringLiteral("PageDown"), KEY_PAGEDOWN);
        map.insert(QStringLiteral("Up"), KEY_UP);
        map.insert(QStringLiteral("Down"), KEY_DOWN);
        map.insert(QStringLiteral("Left"), KEY_LEFT);
        map.insert(QStringLiteral("Right"), KEY_RIGHT);
        map.insert(QStringLiteral("CapsLock"), KEY_CAPSLOCK);
        map.insert(QStringLiteral("NumLock"), KEY_NUMLOCK);
        map.insert(QStringLiteral("ScrollLock"), KEY_SCROLLLOCK);
        map.insert(QStringLiteral("PrintScreen"), KEY_SYSRQ);
        map.insert(QStringLiteral("Pause"), KEY_PAUSE);
        map.insert(QStringLiteral("Menu"), KEY_MENU);

        map.insert(QStringLiteral("Minus"), KEY_MINUS);
        map.insert(QStringLiteral("Equal"), KEY_EQUAL);
        map.insert(QStringLiteral("LeftBracket"), KEY_LEFTBRACE);
        map.insert(QStringLiteral("RightBracket"), KEY_RIGHTBRACE);
        map.insert(QStringLiteral("Backslash"), KEY_BACKSLASH);
        map.insert(QStringLiteral("Semicolon"), KEY_SEMICOLON);
        map.insert(QStringLiteral("Apostrophe"), KEY_APOSTROPHE);
        map.insert(QStringLiteral("Comma"), KEY_COMMA);
        map.insert(QStringLiteral("Period"), KEY_DOT);
        map.insert(QStringLiteral("Slash"), KEY_SLASH);

        map.insert(QStringLiteral("Numpad0"), KEY_KP0);
        map.insert(QStringLiteral("Numpad1"), KEY_KP1);
        map.insert(QStringLiteral("Numpad2"), KEY_KP2);
        map.insert(QStringLiteral("Numpad3"), KEY_KP3);
        map.insert(QStringLiteral("Numpad4"), KEY_KP4);
        map.insert(QStringLiteral("Numpad5"), KEY_KP5);
        map.insert(QStringLiteral("Numpad6"), KEY_KP6);
        map.insert(QStringLiteral("Numpad7"), KEY_KP7);
        map.insert(QStringLiteral("Numpad8"), KEY_KP8);
        map.insert(QStringLiteral("Numpad9"), KEY_KP9);
        map.insert(QStringLiteral("NumpadAdd"), KEY_KPPLUS);
        map.insert(QStringLiteral("NumpadSubtract"), KEY_KPMINUS);
        map.insert(QStringLiteral("NumpadMultiply"), KEY_KPASTERISK);
        map.insert(QStringLiteral("NumpadDivide"), KEY_KPSLASH);
        map.insert(QStringLiteral("NumpadEnter"), KEY_KPENTER);
        map.insert(QStringLiteral("NumpadDecimal"), KEY_KPDOT);

        map.insert(QStringLiteral("LCtrl"), KEY_LEFTCTRL);
        map.insert(QStringLiteral("RCtrl"), KEY_RIGHTCTRL);
        map.insert(QStringLiteral("LShift"), KEY_LEFTSHIFT);
        map.insert(QStringLiteral("RShift"), KEY_RIGHTSHIFT);
        map.insert(QStringLiteral("LAlt"), KEY_LEFTALT);
        map.insert(QStringLiteral("RAlt"), KEY_RIGHTALT);
        map.insert(QStringLiteral("LSuper"), KEY_LEFTMETA);
        map.insert(QStringLiteral("RSuper"), KEY_RIGHTMETA);
        return map;
    }();
    return codes;
}

VirtualKeyboard::VirtualKeyboard(QObject *parent)
    : QObject(parent)
{
    m_fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (m_fd < 0) {
        qWarning() << "VirtualJoy: could not open /dev/uinput for keyboard input";
        return;
    }

    if (ioctl(m_fd, UI_SET_EVBIT, EV_KEY) < 0) {
        qWarning() << "VirtualJoy: could not enable keyboard events";
        close(m_fd);
        m_fd = -1;
        return;
    }

    const auto codes = keyCodes();
    for (auto it = codes.cbegin(); it != codes.cend(); ++it) {
        if (ioctl(m_fd, UI_SET_KEYBIT, it.value()) < 0) {
            qWarning() << "VirtualJoy: could not enable key code" << it.value();
            close(m_fd);
            m_fd = -1;
            return;
        }
    }

    struct uinput_user_dev device;
    memset(&device, 0, sizeof(device));
    snprintf(device.name, UINPUT_MAX_NAME_SIZE, "Virtual Keyboard");
    device.id.bustype = BUS_USB;
    device.id.vendor = 0x1234;
    device.id.product = 0x5679;
    device.id.version = 1;

    if (write(m_fd, &device, sizeof(device)) != sizeof(device)
            || ioctl(m_fd, UI_DEV_CREATE) < 0) {
        qWarning() << "VirtualJoy: could not create virtual keyboard device";
        close(m_fd);
        m_fd = -1;
        return;
    }
}

VirtualKeyboard::~VirtualKeyboard()
{
    if (m_fd < 0)
        return;

    const auto heldCodes = m_holdCounts.keys();
    for (int code : heldCodes)
        emitKey(code, 0);

    ioctl(m_fd, UI_DEV_DESTROY);
    close(m_fd);
}

void VirtualKeyboard::emitKey(int code, int value)
{
    if (m_fd < 0)
        return;

    struct input_event event{};
    event.type = EV_KEY;
    event.code = static_cast<__u16>(code);
    event.value = value;
    if (write(m_fd, &event, sizeof(event)) != sizeof(event)) {
        qWarning() << "VirtualJoy: failed to write keyboard event";
        return;
    }

    struct input_event sync{};
    sync.type = EV_SYN;
    sync.code = SYN_REPORT;
    if (write(m_fd, &sync, sizeof(sync)) != sizeof(sync))
        qWarning() << "VirtualJoy: failed to sync keyboard event";
}

void VirtualKeyboard::holdKey(int code)
{
    if (code <= 0 || m_fd < 0)
        return;
    int &count = m_holdCounts[code];
    if (count++ == 0)
        emitKey(code, 1);
}

void VirtualKeyboard::releaseKey(int code)
{
    if (code <= 0 || m_fd < 0)
        return;
    auto it = m_holdCounts.find(code);
    if (it == m_holdCounts.end())
        return;
    if (--it.value() <= 0) {
        m_holdCounts.erase(it);
        emitKey(code, 0);
    }
}

void VirtualKeyboard::sendKey(const QString &key, const QStringList &modifiers, bool pressed)
{
    if (m_fd < 0)
        return;

    const auto codes = keyCodes();
    const int keyCode = codes.value(key, 0);
    if (keyCode == 0) {
        qWarning() << "VirtualJoy: unsupported keyboard key" << key;
        return;
    }

    QList<int> modifierCodes;
    for (const QString &modifier : modifiers) {
        const int code = codes.value(modifier, 0);
        if (code > 0 && !modifierCodes.contains(code))
            modifierCodes.append(code);
    }

    if (pressed) {
        for (int code : modifierCodes)
            holdKey(code);
        holdKey(keyCode);
    } else {
        releaseKey(keyCode);
        for (int i = modifierCodes.size() - 1; i >= 0; --i)
            releaseKey(modifierCodes.at(i));
    }
}
