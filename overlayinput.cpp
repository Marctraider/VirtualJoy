#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QRect>
#include <QRegion>
#include <QTimer>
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

    // A mask installed before the first Wayland configure/commit can be
    // cached by QWindow before the layer surface has a usable input region.
    // Re-apply it when the surface becomes visible and, importantly, when
    // the compositor reports that the surface is exposed after configure.
    connect(window, &QWindow::visibilityChanged, this,
            [this](QWindow::Visibility visibility) {
        if (visibility == QWindow::Hidden)
            return;

        // QWindow has no exposureChanged signal in the Qt 6 version used
        // by CachyOS Handheld. Reapply after the compositor has had time
        // to configure and commit the layer surface.
        applyInputRegion();
        QTimer::singleShot(0, this, [this]() { applyInputRegion(); });
        QTimer::singleShot(100, this, [this]() { applyInputRegion(); });
        QTimer::singleShot(300, this, [this]() { applyInputRegion(); });
        QTimer::singleShot(700, this, [this]() { applyInputRegion(); });
    });
}

void OverlayInput::applyInputRegion()
{
    if (!m_window)
        return;

    // Always send the current region again here. QWindow::mask() reflects
    // Qt's cached value and does not prove that the compositor received the
    // corresponding region for the currently configured Wayland surface.
    m_window->setMask(m_inputRegion);

    // Qt Wayland stages wl_surface.set_input_region() as pending surface
    // state. QWindow::setMask() does not itself guarantee a surface commit.
    // Force a Qt Quick frame so the pending input region is committed before
    // the user has to interact with the overlay.
    m_window->update();

    qInfo().noquote() << "VirtualJoy input region applied:"
                      << "bounds=" << m_inputRegion.boundingRect()
                      << "window=" << m_window->size()
                      << "exposed=" << m_window->isExposed()
                      << "platform=" << QGuiApplication::platformName();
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

    // An empty QWindow mask means unrestricted input, not zero input.
    // Keep a single off-corner pixel active when no controls are present.
    if (inputRegion.isEmpty())
        inputRegion = QRegion(QRect(0, 0, 1, 1));

    if (m_inputRegion == inputRegion)
        return;

    m_inputRegion = inputRegion;
    applyInputRegion();
}
