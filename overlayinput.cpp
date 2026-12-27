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
        if (shape.value(QStringLiteral("shape")).toString() == QStringLiteral("ellipse"))
            inputRegion += QRegion(bounds, QRegion::Ellipse);
        else
            inputRegion += QRegion(bounds, QRegion::Rectangle);
    }

    if (m_window->mask() != inputRegion)
        m_window->setMask(inputRegion);
}
