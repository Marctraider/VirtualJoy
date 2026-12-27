import QtQuick 6.4
import QtQuick.Controls 6.4
import QtQuick.Window 6.4
import Qt.labs.settings 1.0


Window {
    id: root
    visible: false
    width: 800
    height: 480
    title: qsTr("VirtualJoy")
    // completely transparent background
    flags: Qt.FramelessWindowHint
    color: "transparent"

    function updateInputRegion() {
        var controls = [
            leftStick, rightStick,
            btnA, btnB, btnX, btnY,
            btnDpadUp, btnDpadDown, btnDpadLeft, btnDpadRight,
            btnStart, btnSelect, btnTL, btnTR, btnTL2, btnTR2,
            btnMode, btnExit
        ];
        var rectangles = [];
        for (var i = 0; i < controls.length; ++i) {
            var control = controls[i];
            var point = control.mapToItem(root.contentItem, 0, 0);
            rectangles.push({
                x: point.x,
                y: point.y,
                width: control.width,
                height: control.height
            });
        }
        overlayInput.setInteractiveRects(rectangles);
    }

    // Controls can be moved/resized in Edit mode. Refreshing
    // the native input shape keeps click-through aligned with their geometry.
    Timer {
        interval: 100
        repeat: true
        running: root.visible
        onTriggered: root.updateInputRegion()
    }

    property int mode: 0
    property real guideX: 0
    property real guideY: 0
    property bool guidesVisible: false
    property bool geometryValidated: false
    property var registeredControls: []

    function registerControl(control) {
        if (registeredControls.indexOf(control) === -1)
            registeredControls.push(control);
    }

    function unregisterControl(control) {
        var index = registeredControls.indexOf(control);
        if (index !== -1)
            registeredControls.splice(index, 1);
    }

    function snapGrid(value) {
        return Math.round(value / 20) * 20;
    }

    function clampPosition(value, controlSize, screenSize) {
        var maximum = Math.max(0, screenSize - controlSize);
        var snapped = snapGrid(value);
        return Math.max(0, Math.min(snapped, Math.floor(maximum / 20) * 20));
    }

    function clampSize(value, minimum, available) {
        var maximum = Math.floor(Math.max(minimum, available) / 20) * 20;
        return Math.max(minimum, Math.min(snapGrid(value), maximum));
    }

    function validateControlGeometry() {
        if (geometryValidated || root.width < 20 || root.height < 20)
            return;

        var centerX = Math.max(0, Math.min(
            snapGrid((root.width - 20) / 2),
            Math.floor((root.width - 20) / 20) * 20
        ));
        var centerY = Math.max(0, Math.min(
            snapGrid((root.height - 20) / 2),
            Math.floor((root.height - 20) / 20) * 20
        ));

        // One-time clean layout: seed every currently registered control at screen centre.
        // The marker prevents this reset from running again after the user arranges controls.
        if (appSettings.initialLayoutVersion < 1) {
            if (registeredControls.length === 0) {
                geometryValidationTimer.restart();
                return;
            }

            for (var resetIndex = 0; resetIndex < registeredControls.length; ++resetIndex) {
                var resetItem = registeredControls[resetIndex];
                resetItem.x = centerX;
                resetItem.y = centerY;
                resetItem.width = 20;
                resetItem.height = 20;
            }

            savePosition();
            appSettings.initialLayoutVersion = 1;
            geometryValidated = true;
            console.log("Initial clean touch layout created and saved.");
            return;
        }

        var changed = false;
        for (var i = 0; i < registeredControls.length; ++i) {
            var item = registeredControls[i];
            var key = item.settingsKey;
            if (!key)
                continue;

            // Read the existing flat QSettings entries; no new config format is needed.
            var savedX = appSettings[key + "_X"];
            var savedY = appSettings[key + "_Y"];
            var savedWidth = appSettings[key + "_W"];
            var savedHeight = item.squareSettingsSize ? savedWidth : appSettings[key + "_H"];

            var valid = savedWidth >= 20 && savedHeight >= 20
                && savedX >= 0 && savedY >= 0
                && savedX % 20 === 0 && savedY % 20 === 0
                && savedWidth % 20 === 0 && savedHeight % 20 === 0
                && savedX + savedWidth <= root.width
                && savedY + savedHeight <= root.height;

            if (!valid) {
                item.x = centerX;
                item.y = centerY;
                item.width = 20;
                item.height = 20;
                console.log("Reset invalid control geometry:", item.objectName || item.toString());
                changed = true;
            }
        }

        geometryValidated = true;
        if (changed) {
            savePosition();
            console.log("Invalid control geometry reset to the screen centre and saved.");
        }
    }

    Timer {
        id: geometryValidationTimer
        interval: 500
        repeat: false
        running: root.visible && !root.geometryValidated
        onTriggered: root.validateControlGeometry()
    }

    onWidthChanged: {
        if (visible && !geometryValidated)
            geometryValidationTimer.restart();
    }
    onHeightChanged: {
        if (visible && !geometryValidated)
            geometryValidationTimer.restart();
    }

    function updateGuides(control) {
        var center = control.mapToItem(root.contentItem, control.width / 2, control.height / 2);
        guideX = center.x;
        guideY = center.y;
        guidesVisible = true;
    }

    function hideGuides() {
        guidesVisible = false;
    }

    // Define a Settings object
    Settings {
        id: appSettings
        category: "uiPositions"
        property int initialLayoutVersion: 0
        property int leftStick_X
        property int leftStick_Y

        property int leftStick_W

        property int rightStick_X
        property int rightStick_Y

        property int rightStick_W

        property int btnMode_X
        property int btnMode_Y
        property int btnMode_W
        property int btnMode_H
        property int btnExit_X
        property int btnExit_Y
        property int btnExit_W
        property int btnExit_H

        property int btnA_X
        property int btnB_X
        property int btnX_X
        property int btnY_X
        property int btnTL_X
        property int btnTL2_X
        property int btnTR_X
        property int btnTR2_X
        property int btnSelect_X
        property int btnStart_X
        property int btnDpadUp_X
        property int btnDpadDown_X
        property int btnDpadLeft_X
        property int btnDpadRight_X

        property int btnA_Y
        property int btnB_Y
        property int btnX_Y
        property int btnY_Y
        property int btnTL_Y
        property int btnTL2_Y
        property int btnTR_Y
        property int btnTR2_Y
        property int btnSelect_Y
        property int btnStart_Y
        property int btnDpadUp_Y
        property int btnDpadDown_Y
        property int btnDpadLeft_Y
        property int btnDpadRight_Y

        property int btnA_W
        property int btnB_W
        property int btnX_W
        property int btnY_W
        property int btnTL_W
        property int btnTL2_W
        property int btnTR_W
        property int btnTR2_W
        property int btnSelect_W
        property int btnStart_W
        property int btnDpadUp_W
        property int btnDpadDown_W
        property int btnDpadLeft_W
        property int btnDpadRight_W

        property int btnA_H
        property int btnB_H
        property int btnX_H
        property int btnY_H
        property int btnTL_H
        property int btnTL2_H
        property int btnTR_H
        property int btnTR2_H
        property int btnSelect_H
        property int btnStart_H
        property int btnDpadUp_H
        property int btnDpadDown_H
        property int btnDpadLeft_H
        property int btnDpadRight_H
    }
    function savePosition() {

        //Saving x and y and with and height of all controls to config file
        appSettings.leftStick_X = leftStick.x;
        appSettings.leftStick_Y = leftStick.y;
        appSettings.leftStick_W = leftStick.width;

        appSettings.rightStick_X = rightStick.x;
        appSettings.rightStick_Y = rightStick.y;

        appSettings.rightStick_W = rightStick.width;

        appSettings.btnMode_X = btnMode.x;
        appSettings.btnMode_Y = btnMode.y;
        appSettings.btnMode_W = btnMode.width;
        appSettings.btnMode_H = btnMode.height;
        appSettings.btnExit_X = btnExit.x;
        appSettings.btnExit_Y = btnExit.y;
        appSettings.btnExit_W = btnExit.width;
        appSettings.btnExit_H = btnExit.height;

        appSettings.btnA_X = btnA.x
        appSettings.btnB_X = btnB.x
        appSettings.btnX_X = btnX.x
        appSettings.btnY_X = btnY.x
        appSettings.btnTL_X = btnTL.x
        appSettings.btnTL2_X = btnTL2.x
        appSettings.btnTR_X = btnTR.x
        appSettings.btnTR2_X = btnTR2.x
        appSettings.btnSelect_X = btnSelect.x
        appSettings.btnStart_X = btnStart.x
        appSettings.btnDpadUp_X = btnDpadUp.x
        appSettings.btnDpadDown_X = btnDpadDown.x
        appSettings.btnDpadLeft_X = btnDpadLeft.x
        appSettings.btnDpadRight_X = btnDpadRight.x

        appSettings.btnA_Y = btnA.y
        appSettings.btnB_Y = btnB.y
        appSettings.btnX_Y = btnX.y
        appSettings.btnY_Y = btnY.y
        appSettings.btnTL_Y = btnTL.y
        appSettings.btnTL2_Y = btnTL2.y
        appSettings.btnTR_Y = btnTR.y
        appSettings.btnTR2_Y = btnTR2.y
        appSettings.btnSelect_Y = btnSelect.y
        appSettings.btnStart_Y = btnStart.y
        appSettings.btnDpadUp_Y = btnDpadUp.y
        appSettings.btnDpadDown_Y = btnDpadDown.y
        appSettings.btnDpadLeft_Y = btnDpadLeft.y
        appSettings.btnDpadRight_Y = btnDpadRight.y

        appSettings.btnA_W = btnA.width
        appSettings.btnB_W = btnB.width
        appSettings.btnX_W = btnX.width
        appSettings.btnY_W = btnY.width
        appSettings.btnTL_W = btnTL.width
        appSettings.btnTL2_W = btnTL2.width
        appSettings.btnTR_W = btnTR.width
        appSettings.btnTR2_W = btnTR2.width
        appSettings.btnSelect_W = btnSelect.width
        appSettings.btnStart_W = btnStart.width
        appSettings.btnDpadUp_W = btnDpadUp.width
        appSettings.btnDpadDown_W = btnDpadDown.width
        appSettings.btnDpadLeft_W = btnDpadLeft.width
        appSettings.btnDpadRight_W = btnDpadRight.width

        appSettings.btnA_H = btnA.height
        appSettings.btnB_H = btnB.height
        appSettings.btnX_H = btnX.height
        appSettings.btnY_H = btnY.height
        appSettings.btnTL_H = btnTL.height
        appSettings.btnTL2_H = btnTL2.height
        appSettings.btnTR_H = btnTR.height
        appSettings.btnTR2_H = btnTR2.height
        appSettings.btnSelect_H = btnSelect.height
        appSettings.btnStart_H = btnStart.height
        appSettings.btnDpadUp_H = btnDpadUp.height
        appSettings.btnDpadDown_H = btnDpadDown.height
        appSettings.btnDpadLeft_H = btnDpadLeft.height
        appSettings.btnDpadRight_H = btnDpadRight.height

    }

    function changeMode() {
        if (root.mode === 0) {
            root.mode = 1;
            message.text = "EDIT MODE";
            message.color = "#35c96f";
            console.log("Edit mode");
        } else {
            root.savePosition();
            root.mode = 0;
            message.text = "";
            console.log("Running mode");
        }
    }

    // Load the button code "struct"
    ButtonCodes {
        id: buttons
    }

    // Full-screen alignment guides shown while a control is being edited.
    Rectangle {
        visible: root.guidesVisible
        x: root.guideX - 1
        y: 0
        width: 2
        height: root.height
        color: "#35c96f"
        opacity: 0.9
        z: 1000
    }
    Rectangle {
        visible: root.guidesVisible
        x: 0
        y: root.guideY - 1
        width: root.width
        height: 2
        color: "#35c96f"
        opacity: 0.9
        z: 1000
    }

    // Message for showing current mode
    Text {
        id: message
        text: ""
        font.pixelSize: 32
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.top * 0.2
    }


        // LEFT JOYSTICK
        Joystick {
            id: leftStick
            settingsKey: "leftStick"
            squareSettingsSize: true
            x: appSettings.leftStick_X || null
            y: appSettings.leftStick_Y || null
            width: appSettings.leftStick_W || null
            height: appSettings.leftStick_W || null
            mode: root.mode
            editorRoot: root
            onJoystickMoved: joystick.moveAxisXY(dx, dy)
        }

        // RIGHT JOYSTICK
        Joystick {
            id: rightStick
            settingsKey: "rightStick"
            squareSettingsSize: true
            x: appSettings.rightStick_X || null
            y: appSettings.rightStick_Y || null
            width: appSettings.rightStick_W || null
            height: appSettings.rightStick_W || null
            mode: root.mode
            editorRoot: root
            onJoystickMoved: joystick.moveAxisRXY(dx, dy)
        }

        // BUTTONS (A, B, X, Y)
        RoundGamepadButton {
            id: btnA
            settingsKey: "btnA"
            x: appSettings.btnA_X || null
            y: appSettings.btnA_Y || null
            width: appSettings.btnA_W || null
            height: appSettings.btnA_H || null
            label: "A"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_A, 1)
            onButtonReleased: joystick.button(buttons.btn_A, 0)
        }

        RoundGamepadButton {
            id: btnB
            settingsKey: "btnB"
            x: appSettings.btnB_X || null
            y: appSettings.btnB_Y || null
            width: appSettings.btnB_W || null
            height: appSettings.btnB_H || null
            label: "B"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_B, 1)
            onButtonReleased: joystick.button(buttons.btn_B, 0)
        }

        RoundGamepadButton {
            id: btnX
            settingsKey: "btnX"
            x: appSettings.btnX_X || null
            y: appSettings.btnX_Y || null
            width: appSettings.btnX_W || null
            height: appSettings.btnX_H || null
            label: "X"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_X, 1)
            onButtonReleased: joystick.button(buttons.btn_X, 0)
        }

        RoundGamepadButton {
            id: btnY
            settingsKey: "btnY"
            x: appSettings.btnY_X || null
            y: appSettings.btnY_Y || null
            width: appSettings.btnY_W || null
            height: appSettings.btnY_H || null
            label: "Y"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_Y, 1)
            onButtonReleased: joystick.button(buttons.btn_Y, 0)
        }

        RectangularGamepadButton {
            id: btnExit
            settingsKey: "btnExit"
            x: appSettings.btnExit_X > 0 ? appSettings.btnExit_X : root.width - width - root.width * 0.01
            y: appSettings.btnExit_Y > 0 ? appSettings.btnExit_Y : root.height * 0.01
            width: appSettings.btnExit_W > 0 ? appSettings.btnExit_W : 160
            height: appSettings.btnExit_H > 0 ? appSettings.btnExit_H : 80
            label: "Exit"
            mode: root.mode
            editorRoot: root
            onButtonPressed: Qt.quit()
        }
        RectangularGamepadButton {
            id: btnMode
            settingsKey: "btnMode"
            x: appSettings.btnMode_X > 0 ? appSettings.btnMode_X : root.width * 0.01
            y: appSettings.btnMode_Y > 0 ? appSettings.btnMode_Y : root.height * 0.01
            width: appSettings.btnMode_W > 0 ? appSettings.btnMode_W : 160
            height: appSettings.btnMode_H > 0 ? appSettings.btnMode_H : 80
            label: "Mode"
            mode: root.mode
            editorRoot: root
            editClickEnabled: true
            onButtonReleased: changeMode();
        }
        RectangularGamepadButton {
            id: btnDpadUp
            settingsKey: "btnDpadUp"
            x: appSettings.btnDpadUp_X || null
            y: appSettings.btnDpadUp_Y || null
            width: appSettings.btnDpadUp_W || null
            height: appSettings.btnDpadUp_H || null
            label: "↑"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_DPAD_UP, 1)
            onButtonReleased: joystick.button(buttons.btn_DPAD_UP, 0)
        }
        RectangularGamepadButton {
            id: btnDpadDown
            settingsKey: "btnDpadDown"
            x: appSettings.btnDpadDown_X || null
            y: appSettings.btnDpadDown_Y || null
            width: appSettings.btnDpadDown_W || null
            height: appSettings.btnDpadDown_H || null
            label: "↓"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_DPAD_DOWN, 1)
            onButtonReleased: joystick.button(buttons.btn_DPAD_DOWN, 0)
        }
        RectangularGamepadButton {
            id: btnDpadRight
            settingsKey: "btnDpadRight"
            x: appSettings.btnDpadRight_X || null
            y: appSettings.btnDpadRight_Y || null
            width: appSettings.btnDpadRight_W || null
            height: appSettings.btnDpadRight_H || null
            label: "→"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_DPAD_RIGHT, 1)
            onButtonReleased: joystick.button(buttons.btn_DPAD_RIGHT, 0)
        }
        RectangularGamepadButton {
            id: btnDpadLeft
            settingsKey: "btnDpadLeft"
            x: appSettings.btnDpadLeft_X || null
            y: appSettings.btnDpadLeft_Y || null
            width: appSettings.btnDpadLeft_W || null
            height: appSettings.btnDpadLeft_H || null
            label: "←"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_DPAD_LEFT, 1)
            onButtonReleased: joystick.button(buttons.btn_DPAD_LEFT, 0)
        }
        RectangularGamepadButton {
            id: btnStart
            settingsKey: "btnStart"
            x: appSettings.btnStart_X || null
            y: appSettings.btnStart_Y || null
            width: appSettings.btnStart_W || null
            height: appSettings.btnStart_H || null
            label: "Start"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_START, 1)
            onButtonReleased: joystick.button(buttons.btn_START, 0)
        }
        RectangularGamepadButton {
            id: btnSelect
            settingsKey: "btnSelect"
            x: appSettings.btnSelect_X || null
            y: appSettings.btnSelect_Y || null
            width: appSettings.btnSelect_W || null
            height: appSettings.btnSelect_H || null
            label: "Select"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_SELECT, 1)
            onButtonReleased: joystick.button(buttons.btn_SELECT, 0)
        }
          RectangularGamepadButton {
            id: btnTL
            settingsKey: "btnTL"
            x: appSettings.btnTL_X || null
            y: appSettings.btnTL_Y || null
            width: appSettings.btnTL_W || null
            height: appSettings.btnTL_H || null
            label: "TL"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_TL, 1)
            onButtonReleased: joystick.button(buttons.btn_TL, 0)
        }
          RectangularGamepadButton {
            id: btnTR
            settingsKey: "btnTR"
            x: appSettings.btnTR_X || null
            y: appSettings.btnTR_Y || null
            width: appSettings.btnTR_W || null
            height: appSettings.btnTR_H || null
            label: "TR"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_TR, 1)
            onButtonReleased: joystick.button(buttons.btn_TR, 0)
        }
          RectangularGamepadButton {
            id: btnTL2
            settingsKey: "btnTL2"
            x: appSettings.btnTL2_X || null
            y: appSettings.btnTL2_Y || null
            width: appSettings.btnTL2_W || null
            height: appSettings.btnTL2_H || null
            label: "TL2"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_TL2, 1)
            onButtonReleased: joystick.button(buttons.btn_TL2, 0)
        }
          RectangularGamepadButton {
            id: btnTR2
            settingsKey: "btnTR2"
            x: appSettings.btnTR2_X || null
            y: appSettings.btnTR2_Y || null
            width: appSettings.btnTR2_W || null
            height: appSettings.btnTR2_H || null
            label: "TR2"
            mode: root.mode
            editorRoot: root
            onButtonPressed: joystick.button(buttons.btn_TR2, 1)
            onButtonReleased: joystick.button(buttons.btn_TR2, 0)
        }

}
