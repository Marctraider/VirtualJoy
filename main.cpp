#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QFile>
#include <QDir>
#include <QDebug>

#include <LayerShellQt/Window>

#include "overlayinput.h"
#include "virtualjoystick.h"
#include "controlconfig.h"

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
    // Gamescope exposes a native Wayland socket as well as XWayland. Prefer
    // Wayland so the window is a real layer-shell surface, not an X11 overlay.
    if (!qEnvironmentVariableIsEmpty("WAYLAND_DISPLAY")) {
        const QByteArray platform = qgetenv("QT_QPA_PLATFORM");
        if (platform.isEmpty() || platform == "xcb")
            qputenv("QT_QPA_PLATFORM", "wayland");
        qputenv("QT_WAYLAND_SHELL_INTEGRATION", "layer-shell");
    } else if (qEnvironmentVariableIsEmpty("QT_QPA_PLATFORM")
               && !qEnvironmentVariableIsEmpty("DISPLAY")) {
        qputenv("QT_QPA_PLATFORM", "xcb");
    }

    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName("VirtualJoy");
    QCoreApplication::setApplicationName("VirtualJoy");
    ensureConfigFileExists();

    if (QGuiApplication::platformName() != QStringLiteral("wayland")) {
        qCritical() << "VirtualJoy: native Gamescope overlay unavailable; launch it with Gamescope's WAYLAND_DISPLAY.";
        return -1;
    }

    QQmlApplicationEngine engine;
    VirtualJoystick vjoy;
    OverlayInput overlayInput;
    ControlConfig controlConfig;
    engine.rootContext()->setContextProperty("joystick", &vjoy);
    engine.rootContext()->setContextProperty("overlayInput", &overlayInput);
    engine.rootContext()->setContextProperty("controlConfig", &controlConfig);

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
    if (!window)
        return -1;

    window->setColor(Qt::transparent);

    auto *layerWindow = LayerShellQt::Window::get(window);
    if (!layerWindow) {
        qCritical() << "VirtualJoy: LayerShellQt integration is unavailable. Install the Qt 6 layer-shell-qt runtime and plugin.";
        return -1;
    }

    // Seed QFlags explicitly: combining enum values first produces an int.
    const LayerShellQt::Window::Anchors anchors =
        LayerShellQt::Window::Anchors(LayerShellQt::Window::AnchorTop)
        | LayerShellQt::Window::AnchorBottom
        | LayerShellQt::Window::AnchorLeft
        | LayerShellQt::Window::AnchorRight;
    layerWindow->setAnchors(anchors);
    layerWindow->setLayer(LayerShellQt::Window::LayerOverlay);
    layerWindow->setExclusiveZone(-1);
    layerWindow->setKeyboardInteractivity(LayerShellQt::Window::KeyboardInteractivityNone);
    layerWindow->setActivateOnShow(false);

    // Create the native layer-shell surface before applying its input region.
    window->create();
    overlayInput.attach(window);
    // Start fully click-through. QML publishes the precise control hit regions
    // after geometry validation; until then the full-screen layer must not
    // intercept clicks intended for the desktop or game.
    overlayInput.setInteractiveRects({});
    QMetaObject::invokeMethod(window, "updateInputRegion", Qt::DirectConnection);
    window->show();

    return app.exec();
}
