#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QFile>
#include <QDir>
#include <QScreen>
#include <QDebug>

#include "overlayinput.h"
#include "virtualjoystick.h"

static void ensureConfigFileExists()
{
    const QString configFileName = "VirtualJoy.conf";
    const QString configDir = QStandardPaths::writableLocation(QStandardPaths::ConfigLocation)
                              + "/VirtualJoy";
    QDir().mkpath(configDir);
    const QString target = configDir + "/" + configFileName;
    const QString source = QCoreApplication::applicationDirPath() + "/" + configFileName;
    if (!QFile::exists(target) && QFile::exists(source) && !QFile::copy(source, target))
        qWarning() << "VirtualJoy: could not copy default configuration to" << target;
}

int main(int argc, char *argv[])
{
    // Gamescope exposes its game session to third-party apps through XWayland.
    // Prefer XCB when DISPLAY is available unless the user explicitly chose a backend.
    if (qEnvironmentVariableIsEmpty("QT_QPA_PLATFORM")
        && !qEnvironmentVariableIsEmpty("DISPLAY")) {
        qputenv("QT_QPA_PLATFORM", "xcb");
    }

    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName("VirtualJoy");
    QCoreApplication::setApplicationName("VirtualJoy");
    ensureConfigFileExists();

    QQmlApplicationEngine engine;
    VirtualJoystick vjoy;
    OverlayInput overlayInput;
    engine.rootContext()->setContextProperty("joystick", &vjoy);
    engine.rootContext()->setContextProperty("overlayInput", &overlayInput);

    const QUrl url(QStringLiteral("qrc:/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
        if (auto *window = qobject_cast<QQuickWindow *>(obj))
            window->setColor(Qt::transparent);
    }, Qt::QueuedConnection);

    engine.load(url);
    if (engine.rootObjects().isEmpty())
        return -1;

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (window) {
        // Create the XWayland window before mapping it so Gamescope sees its
        // overlay/input properties on the initial MapNotify.
        window->create();
        overlayInput.attach(window);
        QMetaObject::invokeMethod(window, "updateInputRegion", Qt::DirectConnection);
        window->show();
    }

    return app.exec();
}
