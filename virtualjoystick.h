// virtualjoystick.h
#ifndef VIRTUALJOYSTICK_H
#define VIRTUALJOYSTICK_H

#include <QObject>
#include <QString>
#include <QQueue>
#include <linux/uinput.h>

class VirtualJoystick : public QObject
{
    Q_OBJECT
public:
    explicit VirtualJoystick(QObject *parent = nullptr);
    ~VirtualJoystick();

    Q_INVOKABLE void moveAxisXY(int x, int y);
    Q_INVOKABLE void moveAxisRXY(int x, int y);
    Q_INVOKABLE void button( int code, int value);
    Q_INVOKABLE void moveMouse(int dx, int dy);
    Q_INVOKABLE void mouseButton(int code, int value);
    Q_INVOKABLE void moveAbsoluteMouse(int x, int y, bool pressed);
    Q_INVOKABLE void keyboardKey(int code, bool pressed);
    Q_INVOKABLE void keyboardChordTap(int firstCode, int secondCode);
    Q_INVOKABLE void keyboardChordTap3(int firstCode, int secondCode, int thirdCode);
    Q_INVOKABLE void keyboardKeyByName(const QString &key, bool pressed);
    Q_INVOKABLE void steamChord(int buttonCode);

private:
    int uinput_fd;
    int absolute_mouse_fd;
    int relative_mouse_fd;
    int keyboard_fd;
    void emit_event(uint16_t type, uint16_t code, int32_t value);
    void startNextSteamChord();
    QQueue<int> pendingSteamChords;
    bool steamChordActive = false;
};

#endif // VIRTUALJOYSTICK_H
