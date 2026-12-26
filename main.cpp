#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QFile>
#include <QDir>
#include <QDebug>

#include "overlayinput.h"
#include "virtualjoystick.h"
#include <LayerShellQt/Window>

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
        auto *layerWindow = LayerShellQt::Window::get(window);
        if (layerWindow) {
            layerWindow->setAnchors(LayerShellQt::Window::AnchorTop
                                    | LayerShellQt::Window::AnchorBottom
                                    | LayerShellQt::Window::AnchorLeft
                                    | LayerShellQt::Window::AnchorRight);
            layerWindow->setLayer(LayerShellQt::Window::LayerOverlay);
            layerWindow->setExclusiveZone(-1);
            layerWindow->setKeyboardInteractivity(
                LayerShellQt::Window::KeyboardInteractivityNone);
            layerWindow->setActivateOnShow(false);
        } else {
            qWarning() << "VirtualJoy: could not initialize KDE layer-shell window.";
        }

        overlayInput.attach(window);
        window->show();
        QMetaObject::invokeMethod(window, "updateInputRegion", Qt::DirectConnection);
    }

    return app.exec();
}
