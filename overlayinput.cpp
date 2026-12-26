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
    if (platform != QStringLiteral("wayland")) {
        qWarning() << "VirtualJoy: Gamescope touch passthrough requires the native Wayland platform; current platform is"
                   << platform;
        return;
    }

    m_window = window;
    qInfo() << "VirtualJoy: native Wayland input region attached for Gamescope layer-shell routing.";
}

void OverlayInput::setInteractiveRects(const QVariantList &rectangles)
{
    if (!m_window)
        return;

    // On Wayland, QWindow::setMask updates the wl_surface input region. Gamescope
    // uses that region to hit-test each touch against layer-shell external overlays.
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
