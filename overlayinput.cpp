#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QRect>
#include <QRegion>
#include <QVariantMap>
#include <X11/Xatom.h>
#include <X11/Xlib.h>

OverlayInput::OverlayInput(QObject *parent)
    : QObject(parent)
{
}

void OverlayInput::attach(QQuickWindow *window)
{
    if (!window) {
        qWarning() << "VirtualJoy: cannot attach input region without a window.";
        return;
    }

    const QString platform = QGuiApplication::platformName();
    if (platform != QStringLiteral("wayland")
        && platform != QStringLiteral("xcb")) {
        qWarning() << "VirtualJoy: native input regions are not configured for platform"
                   << platform;
        return;
    }

    m_window = window;

    if (platform == QStringLiteral("xcb")) {
        // Gamescope's interactive overlay path is XWayland-based. Tag the
        // window before it is mapped so Gamescope sees the properties on MapNotify.
        Display *display = XOpenDisplay(nullptr);
        if (!display) {
            qWarning() << "VirtualJoy: cannot connect to the X11 display.";
            return;
        }

        const ::Window xid = static_cast<::Window>(m_window->winId());
        const unsigned long enabled = 1;
        const Atom externalOverlayAtom = XInternAtom(display, "GAMESCOPE_EXTERNAL_OVERLAY", False);
        const Atom overlayAtom = XInternAtom(display, "STEAM_OVERLAY", False);
        const Atom inputFocusAtom = XInternAtom(display, "STEAM_INPUT_FOCUS", False);
        XChangeProperty(display, xid, externalOverlayAtom, XA_CARDINAL, 32, PropModeReplace,
                        reinterpret_cast<const unsigned char *>(&enabled), 1);
        XChangeProperty(display, xid, overlayAtom, XA_CARDINAL, 32, PropModeReplace,
                        reinterpret_cast<const unsigned char *>(&enabled), 1);
        XChangeProperty(display, xid, inputFocusAtom, XA_CARDINAL, 32, PropModeReplace,
                        reinterpret_cast<const unsigned char *>(&enabled), 1);
        XSync(display, False);
        XCloseDisplay(display);

        qInfo() << "VirtualJoy: registered as an interactive Gamescope XWayland overlay.";
    } else {
        qInfo() << "VirtualJoy: Wayland input region enabled; Gamescope overlay registration requires XWayland.";
    }
}

void OverlayInput::setInteractiveRects(const QVariantList &rectangles)
{
    if (!m_window)
        return;

    // QQuickItem geometry and QWindow masks both use Qt logical coordinates.
    // QWindow converts the region to native coordinates for the active platform.
    QRegion inputRegion;
    for (const QVariant &entry : rectangles) {
        const QVariantMap rect = entry.toMap();
        const int x = qRound(rect.value(QStringLiteral("x")).toDouble());
        const int y = qRound(rect.value(QStringLiteral("y")).toDouble());
        const int width = qRound(rect.value(QStringLiteral("width")).toDouble());
        const int height = qRound(rect.value(QStringLiteral("height")).toDouble());
        if (width <= 0 || height <= 0)
            continue;

        inputRegion += QRect(x, y, width, height);
    }

    if (m_window->mask() != inputRegion)
        m_window->setMask(inputRegion);
}
