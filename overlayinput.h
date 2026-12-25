#ifndef OVERLAYINPUT_H
#define OVERLAYINPUT_H

#include <QObject>
#include <QVariantList>

class QQuickWindow;
struct _XDisplay;
using Display = _XDisplay;

class OverlayInput : public QObject
{
    Q_OBJECT
public:
    explicit OverlayInput(QObject *parent = nullptr);
    ~OverlayInput() override;

    Q_INVOKABLE void attach(QQuickWindow *window);
    Q_INVOKABLE void setInteractiveRects(const QVariantList &rectangles);

private:
    Display *m_display = nullptr;
    unsigned long m_window = 0;
    qreal m_devicePixelRatio = 1.0;
    bool m_shapeAvailable = false;
};

#endif // OVERLAYINPUT_H
