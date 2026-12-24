// Robust Linux uinput virtual gamepad backend.
#include "virtualjoystick.h"

#include <QDebug>
#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <linux/input-event-codes.h>
#include <sys/ioctl.h>
#include <unistd.h>

namespace {
bool setBit(int fd, unsigned long request, int bit, const char *description)
{
    if (::ioctl(fd, request, bit) == 0) return true;
    qWarning() << "VirtualJoy: unable to configure" << description << ":" << strerror(errno);
    return false;
}
bool configureAxis(int fd, int code)
{
    uinput_abs_setup axis{};
    axis.code = static_cast<quint16>(code);
    axis.absinfo.minimum = -32767;
    axis.absinfo.maximum = 32767;
    axis.absinfo.flat = 15;
    if (::ioctl(fd, UI_ABS_SETUP, &axis) == 0) return true;
    qWarning() << "VirtualJoy: unable to configure axis" << code << ":" << strerror(errno);
    return false;
}
}

VirtualJoystick::VirtualJoystick(QObject *parent)
    : QObject(parent), uinput_fd(-1), deviceCreated(false)
{
    uinput_fd = ::open("/dev/uinput", O_WRONLY | O_NONBLOCK | O_CLOEXEC);
    if (uinput_fd < 0) {
        qWarning() << "VirtualJoy: cannot open /dev/uinput:" << strerror(errno)
                   << "(load uinput and grant this user access to the device)";
        return;
    }

    bool ok = true;
    ok &= setBit(uinput_fd, UI_SET_EVBIT, EV_KEY, "EV_KEY");
    ok &= setBit(uinput_fd, UI_SET_EVBIT, EV_ABS, "EV_ABS");
    const int buttons[] = { BTN_A, BTN_B, BTN_X, BTN_Y, BTN_START, BTN_SELECT,
        BTN_DPAD_UP, BTN_DPAD_DOWN, BTN_DPAD_LEFT, BTN_DPAD_RIGHT,
        BTN_TL, BTN_TR, BTN_TL2, BTN_TR2, BTN_THUMBL, BTN_THUMBR };
    for (int code : buttons) ok &= setBit(uinput_fd, UI_SET_KEYBIT, code, "gamepad button");

    if (!ok || !configureAxis(uinput_fd, ABS_X) || !configureAxis(uinput_fd, ABS_Y)
        || !configureAxis(uinput_fd, ABS_RX) || !configureAxis(uinput_fd, ABS_RY)) {
        ::close(uinput_fd); uinput_fd = -1; return;
    }

    uinput_setup setup{};
    std::strncpy(setup.name, "VirtualJoy Virtual Gamepad", UINPUT_MAX_NAME_SIZE - 1);
    setup.id.bustype = BUS_USB;
    setup.id.vendor = 0x1209;
    setup.id.product = 0x0001;
    setup.id.version = 1;

    if (::ioctl(uinput_fd, UI_DEV_SETUP, &setup) < 0 || ::ioctl(uinput_fd, UI_DEV_CREATE) < 0) {
        qWarning() << "VirtualJoy: failed to create virtual gamepad:" << strerror(errno);
        ::close(uinput_fd); uinput_fd = -1; return;
    }
    deviceCreated = true;
    qInfo() << "VirtualJoy: virtual gamepad created.";
}

VirtualJoystick::~VirtualJoystick()
{
    if (uinput_fd >= 0) {
        if (deviceCreated) ::ioctl(uinput_fd, UI_DEV_DESTROY);
        ::close(uinput_fd);
    }
}

bool VirtualJoystick::available() const { return deviceCreated; }

bool VirtualJoystick::emitEvent(quint16 type, quint16 code, qint32 value)
{
    if (uinput_fd < 0 || !deviceCreated) return false;
    input_event ev{};
    ev.type = type; ev.code = code; ev.value = value;
    const ssize_t written = ::write(uinput_fd, &ev, sizeof(ev));
    if (written != sizeof(ev)) {
        qWarning() << "VirtualJoy: input event write failed:" << strerror(errno);
        return false;
    }
    return true;
}

void VirtualJoystick::synchronize() { emitEvent(EV_SYN, SYN_REPORT, 0); }

void VirtualJoystick::moveAxisXY(int x, int y)
{
    emitEvent(EV_ABS, ABS_X, qBound(-32767, x, 32767));
    emitEvent(EV_ABS, ABS_Y, qBound(-32767, y, 32767));
    synchronize();
}
void VirtualJoystick::moveAxisRXY(int x, int y)
{
    emitEvent(EV_ABS, ABS_RX, qBound(-32767, x, 32767));
    emitEvent(EV_ABS, ABS_RY, qBound(-32767, y, 32767));
    synchronize();
}
void VirtualJoystick::button(int code, int value)
{
    emitEvent(EV_KEY, static_cast<quint16>(code), value ? 1 : 0);
    synchronize();
}
