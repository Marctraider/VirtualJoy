import QtQuick 6.4

Item {
    id: touchpad
    width: 240
    height: 160

    property int mode: 0
    property var editorRoot
    property real uiScale: editorRoot ? editorRoot.uiScale : 1
    property string settingsKey: ""
    property string label: "Touchpad"
    property real sensitivity: 100
    property string holdButton: "none"
    property real holdDurationSeconds: 1.0
    property string pointerMode: "relative"
    property int heldButtonCode: 0
    property bool isSelected: false
    property string controlType: "touchpad"
    property string controlAction: "mouseMove"
    property string keyboardKey: ""
    property var keyboardModifiers: []
    property string glyph: ""
    property real deadzonePercent: 0
    property bool squareSettingsSize: false
    property string displayShape: "rect"
    property string inputShape: "rect"
    property bool layoutReserved: false

    property bool editing: false
    property bool resizing: false
    property bool editMoved: false
    property real pressSceneX: 0
    property real pressSceneY: 0
    property real initialX: 0
    property real initialY: 0
    property real initialWidth: 240
    property real initialHeight: 160

    property bool touchActive: false
    property int maximumTouchCount: 0
    property real totalTouchTravel: 0
    property real lastTouchX: 0
    property real lastTouchY: 0
    property real lastSecondTouchX: 0
    property real lastSecondTouchY: 0
    property real holdStartX: 0
    property real holdStartY: 0
    property real fractionalX: 0
    property real fractionalY: 0

    signal cursorMoved(int dx, int dy)
    signal mouseClickRequested(int buttonCode)
    signal mouseButtonChanged(int buttonCode, bool pressed)
    signal absolutePositionChanged(int x, int y, bool pressed)
    signal controlSelected()

    function pressedCount() {
        var count = 0;
        for (var i = 0; i < area.touchPoints.length; ++i) {
            if (area.touchPoints[i].pressed) ++count;
        }
        return count;
    }

    function beginTouch() {
        var count = pressedCount();
        if (count <= 0) return;
        if (!touchActive) {
            touchActive = true;
            heldButtonCode = 0;
            holdStartX = area.touchPoints[0].x;
            holdStartY = area.touchPoints[0].y;
            if (holdButton !== "none") holdTimer.restart();
            if (pointerMode === "absolute") {
                var absolutePoint = area.touchPoints[0];
                absolutePositionChanged(Math.round(absolutePoint.x / width * 1919), Math.round(absolutePoint.y / height * 1199), true);
            }
            maximumTouchCount = count;
            totalTouchTravel = 0;
            var point = area.touchPoints[0];
            lastTouchX = point.x;
            lastTouchY = point.y;
            if (count >= 2) {
                lastSecondTouchX = area.touchPoints[1].x;
                lastSecondTouchY = area.touchPoints[1].y;
            }
        } else if (count > maximumTouchCount) {
            maximumTouchCount = count;
            if (count >= 2) {
                lastSecondTouchX = area.touchPoints[1].x;
                lastSecondTouchY = area.touchPoints[1].y;
            }
        }
    }

    function finishTouch() {
        if (pressedCount() > 0) return;
        if (touchActive) {
            holdTimer.stop();
            var tapLimit = 18 * uiScale;
            if (pointerMode === "absolute") absolutePositionChanged(Math.round(lastTouchX / width * 1919), Math.round(lastTouchY / height * 1199), false);
            if (heldButtonCode !== 0) {
                mouseButtonChanged(heldButtonCode, false);
            } else if (pointerMode === "relative" && totalTouchTravel <= tapLimit) {
                if (maximumTouchCount === 1)
                    mouseClickRequested(272);
                else if (maximumTouchCount >= 2)
                    mouseClickRequested(273);
            }
        }
        touchActive = false;
        maximumTouchCount = 0;
        totalTouchTravel = 0;
        fractionalX = 0;
        fractionalY = 0;
    }

    Timer {
        id: holdTimer
        interval: Math.round(touchpad.holdDurationSeconds * 1000)
        repeat: false
        onTriggered: {
            if (!touchpad.touchActive || touchpad.holdButton === "none" || touchpad.heldButtonCode !== 0) return;
            touchpad.heldButtonCode = touchpad.holdButton === "left" ? 272 : 273;
            touchpad.mouseButtonChanged(touchpad.heldButtonCode, true);
        }
    }

    Rectangle {
        anchors.fill: parent
        color: touchpad.mode === 1 ? "#302f9b68" : "#50303030"
        border.width: touchpad.isSelected ? 3 * touchpad.uiScale : 2 * touchpad.uiScale
        border.color: touchpad.isSelected ? "#f5c542" : (touchpad.mode === 1 ? "#35c96f" : "#909090")
        radius: 8 * touchpad.uiScale
    }

    Text {
        anchors.centerIn: parent
        text: ""
        visible: false
    }

    Rectangle {
        visible: touchpad.mode === 1
        width: Math.min(20 * touchpad.uiScale, Math.max(5 * touchpad.uiScale, touchpad.width * 0.12))
        height: width
        radius: 3 * touchpad.uiScale
        color: "#35c96f"
        border.color: "white"
        border.width: touchpad.uiScale
        anchors.right: parent.right
        anchors.bottom: parent.bottom
    }

    MultiPointTouchArea {
        id: area
        anchors.fill: parent
        touchPoints: [
            TouchPoint { id: firstPoint },
            TouchPoint { id: secondPoint }
        ]

        onPressed: {
            if (touchpad.mode === 1) {
                var point = area.touchPoints[0];
                touchpad.controlSelected();
                touchpad.pressSceneX = point.sceneX;
                touchpad.pressSceneY = point.sceneY;
                touchpad.editMoved = false;
                touchpad.initialX = touchpad.x;
                touchpad.initialY = touchpad.y;
                touchpad.initialWidth = touchpad.width;
                touchpad.initialHeight = touchpad.height;
                touchpad.resizing = point.x >= touchpad.width - Math.min(30 * touchpad.uiScale, touchpad.width * 0.25)
                    && point.y >= touchpad.height - Math.min(30 * touchpad.uiScale, touchpad.height * 0.25);
                if (touchpad.editorRoot) touchpad.editorRoot.updateGuides(touchpad);
            } else {
                touchpad.beginTouch();
            }
        }

        onTouchUpdated: {
            var point = area.touchPoints[0];
            if (touchpad.mode === 1) {
                var deltaX = point.sceneX - touchpad.pressSceneX;
                var deltaY = point.sceneY - touchpad.pressSceneY;
                if (Math.abs(deltaX) + Math.abs(deltaY) > 4 * touchpad.uiScale)
                    touchpad.editMoved = true;
                if (touchpad.resizing) {
                    touchpad.editorRoot.tryResizeControl(
                        touchpad,
                        touchpad.initialWidth + deltaX,
                        touchpad.initialHeight + deltaY
                    );
                } else {
                    touchpad.editorRoot.tryMoveControl(
                        touchpad,
                        touchpad.initialX + deltaX,
                        touchpad.initialY + deltaY
                    );
                }
                if (touchpad.editorRoot) touchpad.editorRoot.updateGuides(touchpad);
                return;
            }

            touchpad.beginTouch();
            if (!touchpad.touchActive) return;
            if (holdTimer.running && touchpad.pressedCount() === 1) {
                var holdDx = point.x - touchpad.holdStartX;
                var holdDy = point.y - touchpad.holdStartY;
                var holdRadius = 15 * touchpad.uiScale;
                if (holdDx * holdDx + holdDy * holdDy > holdRadius * holdRadius)
                    holdTimer.stop();
            }
            if (touchpad.maximumTouchCount >= 2) {
                var first = area.touchPoints[0];
                var second = area.touchPoints[1];
                if (first.pressed) {
                    touchpad.totalTouchTravel += Math.abs(first.x - touchpad.lastTouchX) + Math.abs(first.y - touchpad.lastTouchY);
                    touchpad.lastTouchX = first.x;
                    touchpad.lastTouchY = first.y;
                }
                if (second.pressed) {
                    touchpad.totalTouchTravel += Math.abs(second.x - touchpad.lastSecondTouchX) + Math.abs(second.y - touchpad.lastSecondTouchY);
                    touchpad.lastSecondTouchX = second.x;
                    touchpad.lastSecondTouchY = second.y;
                }
                return;
            }
            if (touchpad.pressedCount() !== 1) return;
            var dx = point.x - touchpad.lastTouchX;
            var dy = point.y - touchpad.lastTouchY;
            touchpad.lastTouchX = point.x;
            touchpad.lastTouchY = point.y;
            touchpad.totalTouchTravel += Math.abs(dx) + Math.abs(dy);
            if (touchpad.pointerMode === "absolute") {
                touchpad.absolutePositionChanged(Math.round(point.x / touchpad.width * 1919), Math.round(point.y / touchpad.height * 1199), true);
                return;
            }
            var scaledX = dx * touchpad.sensitivity / 100 + touchpad.fractionalX;
            var scaledY = dy * touchpad.sensitivity / 100 + touchpad.fractionalY;
            var outputX = Math.round(scaledX);
            var outputY = Math.round(scaledY);
            touchpad.fractionalX = scaledX - outputX;
            touchpad.fractionalY = scaledY - outputY;
            if (outputX !== 0 || outputY !== 0)
                touchpad.cursorMoved(outputX, outputY);
        }

        onReleased: {
            if (touchpad.mode === 0)
                touchpad.finishTouch();
            else {
                touchpad.resizing = false;
                if (touchpad.editorRoot) touchpad.editorRoot.hideGuides();
            }
        }
        onCanceled: {
            holdTimer.stop();
            touchpad.touchActive = false;
            touchpad.maximumTouchCount = 0;
            touchpad.totalTouchTravel = 0;
            touchpad.resizing = false;
            touchpad.fractionalX = 0;
            touchpad.fractionalY = 0;
            if (touchpad.pointerMode === "absolute") touchpad.absolutePositionChanged(Math.round(touchpad.lastTouchX / touchpad.width * 1919), Math.round(touchpad.lastTouchY / touchpad.height * 1199), false);
            if (touchpad.heldButtonCode !== 0)
                touchpad.mouseButtonChanged(touchpad.heldButtonCode, false);
            touchpad.heldButtonCode = 0;
            if (touchpad.editorRoot) touchpad.editorRoot.hideGuides();
        }
    }

    Component.onCompleted: {
        if (editorRoot) editorRoot.registerControl(touchpad);
    }

    Component.onDestruction: {
        if (editorRoot) editorRoot.unregisterControl(touchpad);
    }
}
