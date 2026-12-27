QT += quick gui
CONFIG += c++17
TARGET = VirtualJoy
TEMPLATE = app

SOURCES += \
    main.cpp \
    virtualjoystick.cpp \
    overlayinput.cpp \\n    controlconfig.cpp

HEADERS += \
    virtualjoystick.h \
    overlayinput.h \\n    controlconfig.h

RESOURCES += \
    qml.qrc

LIBS += -lLayerShellQtInterface
