#ifndef VIRTUALKEYBOARD_H
#define VIRTUALKEYBOARD_H

#include <QObject>
#include <QHash>
#include <QStringList>

class VirtualKeyboard : public QObject
{
    Q_OBJECT
public:
    explicit VirtualKeyboard(QObject *parent = nullptr);
    ~VirtualKeyboard();

    Q_INVOKABLE void sendKey(const QString &key, const QStringList &modifiers, bool pressed);

private:
    int m_fd = -1;
    QHash<int, int> m_holdCounts;

    static QHash<QString, int> keyCodes();
    void holdKey(int code);
    void releaseKey(int code);
    void emitKey(int code, int value);
};

#endif // VIRTUALKEYBOARD_H
