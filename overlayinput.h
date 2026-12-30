#ifndef OVERLAYINPUT_H
#define OVERLAYINPUT_H

#include <QObject>
#include <QPointer>
#include <QVariantList>

class QQuickWindow;

class OverlayInput : public QObject
{
    Q_OBJECT
public:
    explicit OverlayInput(QObject *parent = nullptr);
    ~OverlayInput() override = default;

    Q_INVOKABLE void attach(QQuickWindow *window);
    Q_INVOKABLE qreal devicePixelRatio() const;
    Q_INVOKABLE void setInteractiveRects(const QVariantList &rectangles);

private:
    QPointer<QQuickWindow> m_window;
};

#endif // OVERLAYINPUT_H
