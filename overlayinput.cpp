#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QRect>
#include <QRegion>
#include <QVariantMap>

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
    qInfo() << "VirtualJoy: platform-native selective input region enabled on" << platform;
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
