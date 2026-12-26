#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QVariantMap>
#include <QVector>
#include <QWindow>

#include <X11/Xlib.h>
#include <X11/extensions/shape.h>

#include <algorithm>

OverlayInput::OverlayInput(QObject *parent)
    : QObject(parent)
{
}

OverlayInput::~OverlayInput()
{
    if (m_display)
        XCloseDisplay(m_display);
}

void OverlayInput::attach(QQuickWindow *window)
{
    if (!window) {
        qWarning() << "VirtualJoy: cannot attach input region without a window.";
        return;
    }

    if (QGuiApplication::platformName() != QStringLiteral("xcb")) {
        qInfo() << "VirtualJoy: selective click-through is currently supported on X11/XWayland (xcb);"
                   " leaving the window input region unchanged on"
                << QGuiApplication::platformName();
        return;
    }

    m_display = XOpenDisplay(nullptr);
    if (!m_display) {
        qWarning() << "VirtualJoy: could not open the X display for input-region setup.";
        return;
    }

    int eventBase = 0;
    int errorBase = 0;
    int major = 0;
    int minor = 0;
    if (!XShapeQueryExtension(m_display, &eventBase, &errorBase)
        || !XShapeQueryVersion(m_display, &major, &minor)
        || major < 1 || (major == 1 && minor < 1)) {
        qWarning() << "VirtualJoy: X Shape input-region support is unavailable.";
        XCloseDisplay(m_display);
        m_display = nullptr;
        return;
    }

    m_window = static_cast<unsigned long>(window->winId());
    m_devicePixelRatio = window->devicePixelRatio();
    m_shapeAvailable = true;
    qInfo() << "VirtualJoy: selective X11 input region enabled for window"
            << Qt::hex << m_window << "device pixel ratio" << m_devicePixelRatio;
}

void OverlayInput::setInteractiveRects(const QVariantList &rectangles)
{
    if (!m_display || !m_shapeAvailable || !m_window)
        return;

    QVector<XRectangle> nativeRects;
    nativeRects.reserve(rectangles.size());

    for (const QVariant &entry : rectangles) {
        const QVariantMap rect = entry.toMap();
        const int x = qRound(rect.value(QStringLiteral("x")).toDouble() * m_devicePixelRatio);
        const int y = qRound(rect.value(QStringLiteral("y")).toDouble() * m_devicePixelRatio);
        const int width = qRound(rect.value(QStringLiteral("width")).toDouble() * m_devicePixelRatio);
        const int height = qRound(rect.value(QStringLiteral("height")).toDouble() * m_devicePixelRatio);
        if (width <= 0 || height <= 0)
            continue;

        XRectangle native{};
        native.x = static_cast<short>(std::clamp(x, -32768, 32767));
        native.y = static_cast<short>(std::clamp(y, -32768, 32767));
        native.width = static_cast<unsigned short>(std::clamp(width, 1, 65535));
        native.height = static_cast<unsigned short>(std::clamp(height, 1, 65535));
        nativeRects.append(native);
    }

    // Xlib's API takes a mutable pointer even though it does not modify the rectangles.
    XShapeCombineRectangles(m_display, static_cast<Window>(m_window), ShapeInput,
                            0, 0, nativeRects.data(), nativeRects.size(),
                            ShapeSet, Unsorted);
    XFlush(m_display);
}
