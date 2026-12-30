#include "overlayinput.h"

#include <QDebug>
#include <QGuiApplication>
#include <QQuickWindow>
#include <QRect>
#include <QPoint>
#include <QRegion>
#include <QVariantMap>
#include <QTouchEvent>
#include <QMouseEvent>
#include <QQuickItem>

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
    m_window->installEventFilter(this);
}

bool OverlayInput::eventFilter(QObject *watched, QEvent *event)
{
    if (watched != m_window || !m_window)
        return QObject::eventFilter(watched, event);

    QPointF position;
    bool isPointerPress = false;
    if (event->type() == QEvent::TouchBegin) {
        const auto *touch = static_cast<QTouchEvent *>(event);
        if (!touch->points().isEmpty()) {
            position = touch->points().first().position();
            isPointerPress = true;
        }
    } else if (event->type() == QEvent::MouseButtonPress) {
        position = static_cast<QMouseEvent *>(event)->position();
        isPointerPress = true;
    }

    if (isPointerPress) {
        QQuickItem *target = m_window->contentItem()->childAt(position.x(), position.y());
        qInfo() << "VirtualJoy pointer press:" << event->type()
                << "pos=" << position
                << "topItem=" << (target ? target->objectName() : QStringLiteral("<none>"))
                << "type=" << (target ? target->metaObject()->className() : "<none>");
    }

    return QObject::eventFilter(watched, event);
}

void OverlayInput::setInteractiveRects(const QVariantList &rectangles)
{
    if (!m_window)
        return;

    // QWindow::setMask updates the Wayland surface input region. Elliptical
    // regions keep the transparent corners of round controls click-through.
    QRegion inputRegion;
    bool hasModeRect = false;
    QPoint modeCenter;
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
        if (shape.value(QStringLiteral("id")).toString() == QStringLiteral("mode")) {
            hasModeRect = true;
            modeCenter = bounds.center();
        }
        const QString inputShape = shape.value(QStringLiteral("shape")).toString();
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

    if (m_window->mask() != inputRegion) {
        qInfo() << "VirtualJoy input region update:"
                << "modeRect=" << hasModeRect
                << "modeCenter=" << modeCenter
                << "modeCenterIncluded=" << (hasModeRect && inputRegion.contains(modeCenter))
                << "regionBounds=" << inputRegion.boundingRect();
        m_window->setMask(inputRegion);
    }
}
