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

    readonly property int gridSize: 40
    readonly property int reservedTopHeight: 40

    function registerControl(control) {
        if (control.layoutReserved)
            return;
        if (registeredControls.indexOf(control) === -1) {
            registeredControls.push(control);
            // Controls created after startup use the same collision-free allocator.
            if (geometryValidated)
                placeNewControl(control);
        }
    }

    function placeNewControl(control) {
        var position = findRandomFreePosition(control, registeredControls);
        if (!position) {
            control.visible = false;
            console.warn("No free placement available for new control:", control.settingsKey);
            return false;
        }
        control.x = position.x;
        control.y = position.y;
        control.visible = true;
        return true;
    }

    function unregisterControl(control) {
        var index = registeredControls.indexOf(control);
        if (index !== -1)
            registeredControls.splice(index, 1);
    }

    function snapGrid(value) {
        return Math.round(value / gridSize) * gridSize;
    }

    function clampSize(value, minimum, available) {
        var maximum = Math.floor(Math.max(minimum, available) / gridSize) * gridSize;
        return Math.max(minimum, Math.min(snapGrid(value), maximum));
    }

    function overlaps(ax, ay, aw, ah, bx, by, bw, bh) {
        return ax < bx + bw && ax + aw > bx
            && ay < by + bh && ay + ah > by;
    }

    function isAreaFree(control, x, y, width, height, occupiedControls) {
        if (x < 0 || y < reservedTopHeight
                || x + width > root.width || y + height > root.height)
            return false;

        // The Mode button's exact rectangle is permanently reserved.
        if (control !== btnMode && overlaps(x, y, width, height,
                     btnMode.x, btnMode.y, btnMode.width, btnMode.height))
            return false;

        var occupied = occupiedControls || registeredControls;
        for (var i = 0; i < occupied.length; ++i) {
            var other = occupied[i];
            if (other === control)
                continue;
            if (overlaps(x, y, width, height,
                         other.x, other.y, other.width, other.height))
                return false;
        }
        return true;
    }

    function findRandomFreePosition(control, occupiedControls) {
        var maxX = Math.floor((root.width - control.width) / gridSize) * gridSize;
        var maxY = Math.floor((root.height - control.height) / gridSize) * gridSize;
        if (maxX < 0 || maxY < reservedTopHeight)
            return null;

        // Reservoir sampling chooses uniformly from all currently free grid positions.
        var chosen = null;
        var freeCount = 0;
        for (var y = reservedTopHeight; y <= maxY; y += gridSize) {
            for (var x = 0; x <= maxX; x += gridSize) {
                if (isAreaFree(control, x, y, control.width, control.height, occupiedControls)) {
                    ++freeCount;
                    if (Math.floor(Math.random() * freeCount) === 0)
                        chosen = { x: x, y: y };
                }
            }
        }
        return chosen;
    }

    function tryMoveControl(control, requestedX, requestedY) {
        var x = Math.max(0, Math.min(snapGrid(requestedX),
            Math.floor((root.width - control.width) / gridSize) * gridSize));
        var y = Math.max(reservedTopHeight, Math.min(snapGrid(requestedY),
            Math.floor((root.height - control.height) / gridSize) * gridSize));
        if (!isAreaFree(control, x, y, control.width, control.height))
            return false;
        control.x = x;
        control.y = y;
        return true;
    }

    function tryResizeControl(control, requestedWidth, requestedHeight) {
        var width = clampSize(requestedWidth, gridSize, root.width - control.x);
        var height = clampSize(requestedHeight, gridSize, root.height - control.y);
        if (!isAreaFree(control, control.x, control.y, width, height))
            return false;
        control.width = width;
        control.height = height;
        return true;
    }

    function validateControlGeometry() {
        if (geometryValidated || root.width < gridSize || root.height < gridSize)
            return;

        if (appSettings.initialLayoutVersion < 1 && registeredControls.length === 0) {
            geometryValidationTimer.restart();
            return;
        }

        var accepted = [];
        var changed = false;

        // Mode is fixed-size and has priority over every other control.
        // Restore a missing/invalid saved position to its default 15% placement.
        var defaultModeX = snapGrid((root.width - gridSize) / 2);
        var defaultModeY = Math.max(reservedTopHeight,
            Math.floor((root.height * 0.15) / gridSize) * gridSize);
        var modeX = appSettings.btnMode_X;
        var modeY = appSettings.btnMode_Y;
        var modePositionValid = modeX >= 0 && modeY >= reservedTopHeight
            && modeX % gridSize === 0 && modeY % gridSize === 0
            && modeX + gridSize <= root.width
            && modeY + gridSize <= root.height;
        btnMode.width = gridSize;
        btnMode.height = gridSize;
        btnMode.x = modePositionValid ? modeX : defaultModeX;
        btnMode.y = modePositionValid ? modeY : defaultModeY;
        if (!modePositionValid)
            changed = true;

        // First launch: create a clean, non-overlapping layout on the usable grid.
        if (appSettings.initialLayoutVersion < 1) {
            for (var resetIndex = 0; resetIndex < registeredControls.length; ++resetIndex) {
                var resetItem = registeredControls[resetIndex];
                resetItem.width = gridSize;
                resetItem.height = gridSize;
                var resetPosition = findRandomFreePosition(resetItem, accepted);
                if (resetPosition) {
                    resetItem.x = resetPosition.x;
                    resetItem.y = resetPosition.y;
                    accepted.push(resetItem);
                } else {
                    resetItem.visible = false;
                    console.warn("No free placement available for control:", resetItem.settingsKey);
                }
            }
            savePosition();
            appSettings.initialLayoutVersion = 1;
            geometryValidated = true;
            console.log("Initial non-overlapping touch layout created.");
            return;
        }

        // Preserve valid saved placements. Relocate invalid, overlapping or reserved-zone
        // placements into a randomly selected free grid position.
        for (var i = 0; i < registeredControls.length; ++i) {
            var item = registeredControls[i];
            var key = item.settingsKey;
            if (!key)
                continue;

            var savedX = appSettings[key + "_X"];
            var savedY = appSettings[key + "_Y"];
            var savedWidth = appSettings[key + "_W"];
            var savedHeight = item.squareSettingsSize ? savedWidth : appSettings[key + "_H"];

            var valid = savedWidth >= gridSize && savedHeight >= gridSize
                && savedX >= 0 && savedY >= reservedTopHeight
                && savedX % gridSize === 0 && savedY % gridSize === 0
                && savedWidth % gridSize === 0 && savedHeight % gridSize === 0
                && savedX + savedWidth <= root.width
                && savedY + savedHeight <= root.height
                && isAreaFree(item, savedX, savedY, savedWidth, savedHeight, accepted);

            if (valid) {
                item.x = savedX;
                item.y = savedY;
                item.width = savedWidth;
                item.height = savedHeight;
                accepted.push(item);
                continue;
            }

            // Keep a valid size where possible; normalize invalid dimensions to the minimum.
            item.width = savedWidth >= gridSize && savedWidth % gridSize === 0
                ? savedWidth : gridSize;
            item.height = savedHeight >= gridSize && savedHeight % gridSize === 0
                ? savedHeight : gridSize;
            var newPosition = findRandomFreePosition(item, accepted);
            if (newPosition) {
                item.x = newPosition.x;
                item.y = newPosition.y;
                item.visible = true;
                accepted.push(item);
                changed = true;
                console.log("Relocated invalid/overlapping control:", key);
            } else {
                item.visible = false;
                changed = true;
                console.warn("No free placement available; control hidden:", key);
            }
        }

        geometryValidated = true;
        if (changed) {
            savePosition();
            console.log("Invalid control geometry corrected and saved.");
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
        property int btnMode_X: -1
        property int btnMode_Y: -1
        property int leftStick_X
        property int leftStick_Y

        property int leftStick_W

        property int rightStick_X
        property int rightStick_Y

        property int rightStick_W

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

        // Save Mode's movable position; its dimensions are deliberately fixed.
        appSettings.btnMode_X = btnMode.x;
        appSettings.btnMode_Y = btnMode.y;

        //Saving x and y and with and height of all controls to config file
        appSettings.leftStick_X = leftStick.x;
        appSettings.leftStick_Y = leftStick.y;
        appSettings.leftStick_W = leftStick.width;

        appSettings.rightStick_X = rightStick.x;
        appSettings.rightStick_Y = rightStick.y;

        appSettings.rightStick_W = rightStick.width;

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
            console.log("Edit mode");
        } else {
            root.savePosition();
            root.mode = 0;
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
            layoutReserved: true
            x: appSettings.btnMode_X >= 0 ? appSettings.btnMode_X : Math.round((root.width - width) / (2 * root.gridSize)) * root.gridSize
            y: appSettings.btnMode_Y >= root.reservedTopHeight ? appSettings.btnMode_Y : Math.max(root.reservedTopHeight, Math.floor((root.height * 0.15) / root.gridSize) * root.gridSize)
            width: 40
            height: 40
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
