#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QRect>
#include <QPoint>
#include <QRegion>
#include <QVariantMap>
#include <QWindow>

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
}

void OverlayInput::setInteractiveRects(const QVariantList &rectangles)
{
    if (!m_window)
        return;

    // QWindow::setMask updates the Wayland surface input region. Elliptical
    // regions keep the transparent corners of round controls click-through.
    QRegion inputRegion;
    for (const QVariant &entry : rectangles) {
        const QVariantMap shape = entry.toMap();
        const int x = qRound(shape.value(QStringLiteral("x")).toDouble());
        const int y = qRound(shape.value(QStringLiteral("y")).toDouble());
        const int width = qRound(shape.value(QStringLiteral("width")).toDouble());
        const int height = qRound(shape.value(QStringLiteral("height")).toDouble());
        const int inset = qMax(0, shape.value(QStringLiteral("inset")).toInt());
        const int hitWidth = width - (2 * inset);
        const int hitHeight = height - (2 * inset);
        if (hitWidth <= 0 || hitHeight <= 0)
            continue;

        const QRect bounds(x + inset, y + inset, hitWidth, hitHeight);
        const QString inputShape = shape.value(QStringLiteral("shape")).toString();
        qInfo().noquote() << "VirtualJoy input rect:"
                          << "id=" << shape.value(QStringLiteral("id")).toString()
                          << "shape=" << inputShape
                          << "rect=" << bounds;
        if (inputShape == QStringLiteral("ellipse")) {
            inputRegion += QRegion(bounds, QRegion::Ellipse);
        } else if (inputShape == QStringLiteral("dpad")) {
            const int armWidth = qMax(1, hitWidth / 3);
            const int armHeight = qMax(1, hitHeight / 3);
            inputRegion += QRegion(QRect(bounds.x() + (hitWidth - armWidth) / 2, bounds.y(), armWidth, hitHeight));
            inputRegion += QRegion(QRect(bounds.x(), bounds.y() + (hitHeight - armHeight) / 2, hitWidth, armHeight));
        } else {
            inputRegion += QRegion(bounds, QRegion::Rectangle);
        }
    }

    // QWindow::setMask treats an empty region as "no mask" (full input),
    // not as a zero-sized Wayland input region. That made the entire
    // fullscreen layer eat touches until QML published its first control
    // rectangles. Keep a single off-corner pixel active instead; the rest
    // of the surface remains click-through during startup and when no
    // controls are present.
    if (inputRegion.isEmpty())
        inputRegion = QRegion(QRect(0, 0, 1, 1));

    if (m_window->mask() != inputRegion) {
        m_window->setMask(inputRegion);
        qInfo().noquote() << "VirtualJoy input region:"
                          << "rectangles=" << rectangles.size()
                          << "bounds=" << inputRegion.boundingRect()
                          << "window=" << m_window->size()
                          << "geometry=" << m_window->geometry()
                          << "dpr=" << m_window->devicePixelRatio()
                          << "screenDpr=" << (m_window->screen() ? m_window->screen()->devicePixelRatio() : 0)
                          << "platform=" << QGuiApplication::platformName();
    }
}
