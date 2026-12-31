#ifndef OVERLAYINPUT_H
#define OVERLAYINPUT_H

#include <QObject>
#include <QPointer>
#include <QRegion>
#include <QVariantList>

class QQuickWindow;

class OverlayInput : public QObject
{
    Q_OBJECT
public:
    explicit OverlayInput(QObject *parent = nullptr);
    ~OverlayInput() override = default;

    Q_INVOKABLE void attach(QQuickWindow *window);
    Q_INVOKABLE void setInteractiveRects(const QVariantList &rectangles);

private:
    void applyInputRegion();

    QPointer<QQuickWindow> m_window;
    QRegion m_inputRegion;
};

#endif // OVERLAYINPUT_H
