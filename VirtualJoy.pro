QT += quick gui
CONFIG += c++17
TARGET = VirtualJoy
TEMPLATE = app

SOURCES += \
    main.cpp \
    virtualjoystick.cpp \
    overlayinput.cpp \
    controlconfig.cpp

HEADERS += \
    virtualjoystick.h \
    overlayinput.h \
    controlconfig.h

RESOURCES += \
    qml.qrc

LIBS += -lLayerShellQtInterface
