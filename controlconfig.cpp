#include "controlconfig.h"

#include <QSet>
#include <QStringList>

ControlConfig::ControlConfig(QObject *parent)
    : QObject(parent)
{
    m_settings.beginGroup(QStringLiteral("uiPositions"));
    migrateLegacyControls();
}

QVariantMap ControlConfig::typeDefinition(const QString &typeId) const
{
    static const QVariantMap definitions[] = {
        {{QStringLiteral("id"), QStringLiteral("leftStick")}, {QStringLiteral("label"), QStringLiteral("Left joystick")}, {QStringLiteral("kind"), QStringLiteral("joystick")}, {QStringLiteral("action"), QStringLiteral("leftStick")}},
        {{QStringLiteral("id"), QStringLiteral("rightStick")}, {QStringLiteral("label"), QStringLiteral("Right joystick")}, {QStringLiteral("kind"), QStringLiteral("joystick")}, {QStringLiteral("action"), QStringLiteral("rightStick")}},
        {{QStringLiteral("id"), QStringLiteral("btnA")}, {QStringLiteral("label"), QStringLiteral("A button")}, {QStringLiteral("kind"), QStringLiteral("round")}, {QStringLiteral("action"), QStringLiteral("A")}},
        {{QStringLiteral("id"), QStringLiteral("btnB")}, {QStringLiteral("label"), QStringLiteral("B button")}, {QStringLiteral("kind"), QStringLiteral("round")}, {QStringLiteral("action"), QStringLiteral("B")}},
        {{QStringLiteral("id"), QStringLiteral("btnX")}, {QStringLiteral("label"), QStringLiteral("X button")}, {QStringLiteral("kind"), QStringLiteral("round")}, {QStringLiteral("action"), QStringLiteral("X")}},
        {{QStringLiteral("id"), QStringLiteral("btnY")}, {QStringLiteral("label"), QStringLiteral("Y button")}, {QStringLiteral("kind"), QStringLiteral("round")}, {QStringLiteral("action"), QStringLiteral("Y")}},
        {{QStringLiteral("id"), QStringLiteral("dpad")}, {QStringLiteral("label"), QStringLiteral("D-pad")}, {QStringLiteral("kind"), QStringLiteral("dpad")}, {QStringLiteral("action"), QStringLiteral("dpad")}},
        {{QStringLiteral("id"), QStringLiteral("btnDpadUp")}, {QStringLiteral("label"), QStringLiteral("D-pad up")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("DPAD_UP")}},
        {{QStringLiteral("id"), QStringLiteral("btnDpadDown")}, {QStringLiteral("label"), QStringLiteral("D-pad down")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("DPAD_DOWN")}},
        {{QStringLiteral("id"), QStringLiteral("btnDpadLeft")}, {QStringLiteral("label"), QStringLiteral("D-pad left")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("DPAD_LEFT")}},
        {{QStringLiteral("id"), QStringLiteral("btnDpadRight")}, {QStringLiteral("label"), QStringLiteral("D-pad right")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("DPAD_RIGHT")}},
        {{QStringLiteral("id"), QStringLiteral("btnStart")}, {QStringLiteral("label"), QStringLiteral("Start")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("START")}},
        {{QStringLiteral("id"), QStringLiteral("btnSelect")}, {QStringLiteral("label"), QStringLiteral("Select")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("SELECT")}},
        {{QStringLiteral("id"), QStringLiteral("btnTL")}, {QStringLiteral("label"), QStringLiteral("TL")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("TL")}},
        {{QStringLiteral("id"), QStringLiteral("btnTR")}, {QStringLiteral("label"), QStringLiteral("TR")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("TR")}},
        {{QStringLiteral("id"), QStringLiteral("btnTL2")}, {QStringLiteral("label"), QStringLiteral("TL2")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("TL2")}},
        {{QStringLiteral("id"), QStringLiteral("btnTR2")}, {QStringLiteral("label"), QStringLiteral("TR2")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("TR2")}},
        {{QStringLiteral("id"), QStringLiteral("btnExit")}, {QStringLiteral("label"), QStringLiteral("Exit")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("quit")}},
        {{QStringLiteral("id"), QStringLiteral("keyboardKey")}, {QStringLiteral("label"), QStringLiteral("Keyboard key")}, {QStringLiteral("kind"), QStringLiteral("keyboard")}, {QStringLiteral("action"), QStringLiteral("keyboard")}},
        {{QStringLiteral("id"), QStringLiteral("mouseLeft")}, {QStringLiteral("label"), QStringLiteral("Left click")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("MOUSE_LEFT")}},
        {{QStringLiteral("id"), QStringLiteral("mouseRight")}, {QStringLiteral("label"), QStringLiteral("Right click")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("MOUSE_RIGHT")}},
        {{QStringLiteral("id"), QStringLiteral("touchpad")}, {QStringLiteral("label"), QStringLiteral("Touchpad")}, {QStringLiteral("kind"), QStringLiteral("touchpad")}, {QStringLiteral("action"), QStringLiteral("mouseMove")}},
        {{QStringLiteral("id"), QStringLiteral("systemGuide")}, {QStringLiteral("label"), QStringLiteral("Steam Menu\\n(Guide)")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("SYSTEM_GUIDE")}},
        {{QStringLiteral("id"), QStringLiteral("systemQam")}, {QStringLiteral("label"), QStringLiteral("Quick Access\\n(Guide + A)")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("SYSTEM_QAM")}},
        {{QStringLiteral("id"), QStringLiteral("systemKeyboard")}, {QStringLiteral("label"), QStringLiteral("Steam Keyboard\\n(Guide + X)")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("SYSTEM_KEYBOARD")}},
        {{QStringLiteral("id"), QStringLiteral("systemOverlay")}, {QStringLiteral("label"), QStringLiteral("Steam Overlay\\n(Shift + Tab)")}, {QStringLiteral("kind"), QStringLiteral("rect")}, {QStringLiteral("action"), QStringLiteral("SYSTEM_OVERLAY")}}
    };
    for (const auto &definition : definitions) {
        if (definition.value(QStringLiteral("id")).toString() == typeId)
            return definition;
    }
    return {};
}

QVariantList ControlConfig::availableSystemTypes() const
{
    const QStringList ids = { QStringLiteral("systemGuide"), QStringLiteral("systemQam"), QStringLiteral("systemKeyboard"), QStringLiteral("systemOverlay") };
    QVariantList result;
    for (const QString &id : ids) result.append(typeDefinition(id));
    return result;
}
QVariantList ControlConfig::availableMouseTypes() const
{
    const QStringList ids = { QStringLiteral("mouseLeft"), QStringLiteral("mouseRight"), QStringLiteral("touchpad") };
    QVariantList result;
    for (const QString &id : ids)
        result.append(typeDefinition(id));
    return result;
}

QVariantList ControlConfig::availableTypes() const
{
    const QStringList ids = {
        QStringLiteral("leftStick"), QStringLiteral("rightStick"),
        QStringLiteral("btnA"), QStringLiteral("btnB"), QStringLiteral("btnX"), QStringLiteral("btnY"),
        QStringLiteral("dpad"),
        QStringLiteral("btnStart"), QStringLiteral("btnSelect"),
        QStringLiteral("btnTL"), QStringLiteral("btnTR"), QStringLiteral("btnTL2"), QStringLiteral("btnTR2"),
        QStringLiteral("btnExit")
    };
    QVariantList result;
    for (const QString &id : ids)
        result.append(typeDefinition(id));
    return result;
}

void ControlConfig::migrateLegacyControls()
{
    if (m_settings.value(QStringLiteral("controlSchemaVersion"), 0).toInt() >= 1)
        return;

    const QStringList ids = {
        QStringLiteral("leftStick"), QStringLiteral("rightStick"),
        QStringLiteral("btnA"), QStringLiteral("btnB"), QStringLiteral("btnX"), QStringLiteral("btnY"),
        QStringLiteral("btnDpadUp"), QStringLiteral("btnDpadDown"), QStringLiteral("btnDpadLeft"), QStringLiteral("btnDpadRight"),
        QStringLiteral("btnStart"), QStringLiteral("btnSelect"),
        QStringLiteral("btnTL"), QStringLiteral("btnTR"), QStringLiteral("btnTL2"), QStringLiteral("btnTR2"),
        QStringLiteral("btnExit")
    };
    for (const QString &id : ids) {
        const QString typeKey = id + QStringLiteral("_Type");
        if (m_settings.contains(typeKey) || !m_settings.contains(id + QStringLiteral("_X"))
                || !m_settings.contains(id + QStringLiteral("_Y"))
                || !m_settings.contains(id + QStringLiteral("_W")))
            continue;
        if (id != QStringLiteral("leftStick") && id != QStringLiteral("rightStick")
                && !m_settings.contains(id + QStringLiteral("_H")))
            continue;
        m_settings.setValue(typeKey, id);
    }
    m_settings.setValue(QStringLiteral("controlSchemaVersion"), 1);
    m_settings.sync();
}

QVariantMap ControlConfig::control(const QString &id) const
{
    const QString typeId = m_settings.value(id + QStringLiteral("_Type")).toString();
    QVariantMap result = typeDefinition(typeId);
    if (result.isEmpty())
        return {};
    result.insert(QStringLiteral("id"), id);
    const int x = m_settings.value(id + QStringLiteral("_X"), -1).toInt();
    const int y = m_settings.value(id + QStringLiteral("_Y"), -1).toInt();
    const int width = m_settings.value(id + QStringLiteral("_W"), 0).toInt();
    const int height = typeId == QStringLiteral("leftStick") || typeId == QStringLiteral("rightStick")
            ? width : m_settings.value(id + QStringLiteral("_H"), 0).toInt();
    result.insert(QStringLiteral("type"), typeId);
    if (typeId == QStringLiteral("keyboardKey")) {
        const QString key = m_settings.value(id + QStringLiteral("_Key"), QStringLiteral("?")).toString();
        result.insert(QStringLiteral("key"), key);
        result.insert(QStringLiteral("label"), key);
        result.insert(QStringLiteral("modifiers"), m_settings.value(id + QStringLiteral("_Modifiers"), QStringList()).toStringList());
    }
    const QString defaultShape = typeId == QStringLiteral("leftStick") || typeId == QStringLiteral("rightStick")
            || typeId == QStringLiteral("btnA") || typeId == QStringLiteral("btnB")
            || typeId == QStringLiteral("btnX") || typeId == QStringLiteral("btnY")
            ? QStringLiteral("circle") : QStringLiteral("rect");
    result.insert(QStringLiteral("shape"), m_settings.value(id + QStringLiteral("_Shape"), defaultShape).toString());
    result.insert(QStringLiteral("x"), x);
    result.insert(QStringLiteral("y"), y);
    result.insert(QStringLiteral("width"), width);
    result.insert(QStringLiteral("height"), height);
    return result;
}

QVariantList ControlConfig::controls() const
{
    QVariantList result;
    QStringList keys = m_settings.allKeys();
    keys.sort();
    for (const QString &key : keys) {
        if (!key.endsWith(QStringLiteral("_Type")))
            continue;
        const QString id = key.left(key.size() - 5);
        const QVariantMap item = control(id);
        if (!item.isEmpty())
            result.append(item);
    }
    return result;
}

QString ControlConfig::addControl(const QString &typeId)
{
    const QVariantMap definition = typeDefinition(typeId);
    if (definition.isEmpty())
        return {};
    QString id = typeId;
    int suffix = 2;
    while (m_settings.contains(id + QStringLiteral("_Type")))
        id = typeId + QLatin1Char('_') + QString::number(suffix++);
    m_settings.setValue(id + QStringLiteral("_Type"), typeId);
    m_settings.setValue(id + QStringLiteral("_X"), -1);
    m_settings.setValue(id + QStringLiteral("_Y"), -1);
    m_settings.setValue(id + QStringLiteral("_W"), 0);
    m_settings.setValue(id + QStringLiteral("_H"), 0);
    m_settings.sync();
    return id;
}

QString ControlConfig::addKeyboardControl(const QString &key)
{
    if (key.trimmed().isEmpty())
        return {};
    const QString baseId = QStringLiteral("key_") + key;
    QString id = baseId;
    int suffix = 2;
    while (m_settings.contains(id + QStringLiteral("_Type")))
        id = baseId + QLatin1Char('_') + QString::number(suffix++);
    m_settings.setValue(id + QStringLiteral("_Type"), QStringLiteral("keyboardKey"));
    m_settings.setValue(id + QStringLiteral("_Key"), key);
    m_settings.setValue(id + QStringLiteral("_Modifiers"), QStringList());
    m_settings.setValue(id + QStringLiteral("_X"), -1);
    m_settings.setValue(id + QStringLiteral("_Y"), -1);
    m_settings.setValue(id + QStringLiteral("_W"), 0);
    m_settings.setValue(id + QStringLiteral("_H"), 0);
    m_settings.sync();
    return id;
}

void ControlConfig::removeControl(const QString &id)
{
    const QStringList keys = m_settings.allKeys();
    const QString prefix = id + QLatin1Char('_');
    for (const QString &key : keys) {
        if (key.startsWith(prefix)) {
            const QString remainder = key.mid(prefix.size());
            if (!remainder.isEmpty() && remainder.at(0).isDigit())
                continue;
            m_settings.remove(key);
        }
    }
    m_settings.sync();
}

QVariant ControlConfig::value(const QString &key, const QVariant &fallback) const
{
    return m_settings.value(key, fallback);
}

void ControlConfig::setValue(const QString &key, const QVariant &value)
{
    m_settings.setValue(key, value);
    m_settings.sync();
}

void ControlConfig::saveGeometry(const QString &id, int x, int y, int width, int height)
{
    m_settings.setValue(id + QStringLiteral("_X"), x);
    m_settings.setValue(id + QStringLiteral("_Y"), y);
    m_settings.setValue(id + QStringLiteral("_W"), width);
    m_settings.setValue(id + QStringLiteral("_H"), height);
    m_settings.sync();
}
