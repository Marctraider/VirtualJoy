QT += quick gui
CONFIG += c++17
TARGET = VirtualJoy
TEMPLATE = app

SOURCES += \
    main.cpp \
    virtualjoystick.cpp \
    overlayinput.cpp

HEADERS += \
    virtualjoystick.h \
    overlayinput.h

RESOURCES += \
    qml.qrc

# X Shape is used to restrict X11/XWayland input to the visible controls.
LIBS += -lX11 -lXext
