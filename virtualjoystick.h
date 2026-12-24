#ifndef VIRTUALJOYSTICK_H
#define VIRTUALJOYSTICK_H
#include <QObject>
#include <linux/uinput.h>

class VirtualJoystick : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool available READ available CONSTANT)
public:
    explicit VirtualJoystick(QObject *parent = nullptr);
    ~VirtualJoystick() override;
    bool available() const;
    Q_INVOKABLE void moveAxisXY(int x, int y);
    Q_INVOKABLE void moveAxisRXY(int x, int y);
    Q_INVOKABLE void button(int code, int value);
private:
    int uinput_fd;
    bool deviceCreated = false;
    bool emitEvent(quint16 type, quint16 code, qint32 value);
    void synchronize();
};
#endif
