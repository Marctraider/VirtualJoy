#ifndef CONTROLCONFIG_H
#define CONTROLCONFIG_H

#include <QObject>
#include <QSettings>
#include <QVariantList>
#include <QVariantMap>

class ControlConfig : public QObject
{
    Q_OBJECT
public:
    explicit ControlConfig(QObject *parent = nullptr);

    Q_INVOKABLE QVariantList availableTypes() const;
    Q_INVOKABLE QVariantList availableMouseTypes() const;
    Q_INVOKABLE QVariantList availableSystemTypes() const;
    Q_INVOKABLE QVariantList controls() const;
    Q_INVOKABLE QVariantMap control(const QString &id) const;
    Q_INVOKABLE QString addControl(const QString &typeId);
    Q_INVOKABLE QString addKeyboardControl(const QString &key);
    Q_INVOKABLE void removeControl(const QString &id);
    Q_INVOKABLE QVariant value(const QString &key, const QVariant &fallback = QVariant()) const;
    Q_INVOKABLE void setValue(const QString &key, const QVariant &value);
    Q_INVOKABLE void saveGeometry(const QString &id, int x, int y, int width, int height);

private:
    QSettings m_settings;
    void migrateLegacyControls();
    QVariantMap typeDefinition(const QString &typeId) const;
};

#endif
