import QtQuick 6.4

Item {
    id: stick
    width: 150
    height: 150
    clip: true

    signal joystickMoved(real dx, real dy)
    signal controlSelected()

    property string label: "Joystick"
    property string controlType: ""
    property string controlAction: ""
    property bool isSelected: false

    property int mode: 0
    property var editorRoot
    property real uiScale: stick.editorRoot ? stick.editorRoot.uiScale : 1
    property string settingsKey: ""
    property string inputShape: "ellipse"
    property string displayShape: "circle"
    property bool squareSettingsSize: false
    property bool resizing: false
    property bool touchActive: false
    property bool atMaximum: false
    property real deadzonePercent: 0
    property string axisMode: "absolute"
    property real relativeSensitivity: 100
    property real lastRelativeX: 0
    property real lastRelativeY: 0
    property real pressSceneX: 0
    property real pressSceneY: 0
    property real initialX: 0
    property real initialY: 0
    property real initialSize: 150

    function centerKnob() {
        knob.x = base.width / 2 - knob.width / 2;
        knob.y = base.height / 2 - knob.height / 2;
    }

    onWidthChanged: {
        if (mode !== 0) centerKnob();
    }

    onHeightChanged: {
        if (mode !== 0) centerKnob();
    }

    Rectangle {
        id: base
        anchors.fill: parent
        radius: width / 2
        color: "#555"
        opacity: 0.6
        border.width: stick.atMaximum && stick.mode === 0
            ? Math.min(4 * stick.uiScale, Math.max(2 * stick.uiScale, Math.min(stick.width, stick.height) / 8))
            : Math.min(3 * stick.uiScale, Math.max(1 * stick.uiScale, Math.min(stick.width, stick.height) / 10))
        border.color: stick.mode === 0 && stick.atMaximum ? "white"
            : stick.isSelected ? "#f5c542" : stick.mode === 1 ? "#35c96f" : "gray"

        // Edit-mode preview of the neutral input radius. This is sized
        // against the same maximum knob travel used by the joystick output.
        Rectangle {
            id: deadzonePreview
            readonly property real previewRadius: knob.maxDist
                * Math.max(0, Math.min(30, stick.deadzonePercent)) / 100
            visible: stick.mode === 1 && stick.deadzonePercent > 0
            width: previewRadius * 2
            height: previewRadius * 2
            radius: width / 2
            color: "#5535c96f"
            border.color: "#35c96f"
            border.width: Math.max(1, stick.uiScale)
            anchors.centerIn: parent
            z: 1
        }

        Rectangle {
            id: knob
            width: base.width * 0.4
            height: base.height * 0.4
            radius: width / 2
            color: stick.mode === 0 && stick.touchActive ? "white" : "#ccc"
            opacity: stick.touchActive ? 1 : 0.9
            // Keep the entire knob inside the base circle at every angle.
            // Normalize movement against this travel radius so the full axis
            // range is still reached at the outer edge.
            property real maxDist: Math.max(0, (Math.min(base.width, base.height) - Math.min(width, height)) / 2)
        }

        MultiPointTouchArea {
            id: area
            anchors.fill: parent
            touchPoints: [
                TouchPoint { id: tp1 },
                TouchPoint { id: tp2 }
            ]

            onPressed: {
                console.info("VirtualJoy touch press: Joystick");
                var tp = area.touchPoints[0];
                if (stick.mode === 0) {
                    stick.touchActive = true;
                    stick.atMaximum = false;
                } else {
                    stick.controlSelected();
                    stick.pressSceneX = tp.sceneX;
                    stick.pressSceneY = tp.sceneY;
                    stick.initialX = stick.x;
                    stick.initialY = stick.y;
                    stick.initialSize = stick.width;
                    stick.resizing = tp.x >= stick.width * 0.72
                        && tp.y >= stick.height * 0.72;
                    if (stick.editorRoot) stick.editorRoot.updateGuides(stick);
                }
            }

            onTouchUpdated: {
                var tp = area.touchPoints[0];
                if (stick.mode === 0) {
                    if (tp.pressed || tp.updated) {
                        var dx = tp.x - base.width / 2;
                        var dy = tp.y - base.height / 2;
                        var distance = Math.sqrt(dx * dx + dy * dy);
                        var maxDist = knob.maxDist;
                        var deadzone = maxDist * Math.max(0, Math.min(30, stick.deadzonePercent)) / 100;
                        stick.atMaximum = distance >= maxDist;
                        // Keep the output neutral inside the deadzone, then remap
                        // the remaining travel smoothly to the full axis range.
                        var adjustedDx = 0;
                        var adjustedDy = 0;
                        if (distance > deadzone && maxDist > deadzone) {
                            var adjustedDistance = Math.min(maxDist,
                                ((Math.min(distance, maxDist) - deadzone) / (maxDist - deadzone)) * maxDist);
                            adjustedDx = (dx / distance) * adjustedDistance;
                            adjustedDy = (dy / distance) * adjustedDistance;
                        }

                        knob.x = base.width / 2 + adjustedDx - knob.width / 2;
                        knob.y = base.height / 2 + adjustedDy - knob.height / 2;
                        if (stick.axisMode === "relative") {
                            stick.lastRelativeX = maxDist > 0 ? adjustedDx / maxDist : 0;
                            stick.lastRelativeY = maxDist > 0 ? adjustedDy / maxDist : 0;
                        } else {
                            stick.joystickMoved(maxDist > 0 ? (adjustedDx / maxDist) * 32767 : 0,
                                                maxDist > 0 ? (adjustedDy / maxDist) * 32767 : 0);
                        }
                    }
                } else if (tp.pressed || tp.updated) {
                    var deltaX = tp.sceneX - stick.pressSceneX;
                    var deltaY = tp.sceneY - stick.pressSceneY;
                    if (stick.resizing) {
                        var sizeDelta = Math.abs(deltaX) > Math.abs(deltaY) ? deltaX : deltaY;
                        var available = Math.min(stick.editorRoot.width - stick.x, stick.editorRoot.height - stick.y);
                        var newSize = stick.editorRoot.clampSize(stick.initialSize + sizeDelta, stick.editorRoot.gridSize, available);
                        stick.editorRoot.tryResizeControl(stick, newSize, newSize);
                    } else {
                        stick.editorRoot.tryMoveControl(stick, stick.initialX + deltaX, stick.initialY + deltaY);
                    }
                    if (stick.editorRoot) stick.editorRoot.updateGuides(stick);
                }
            }

            onReleased: {
                if (stick.mode === 0) {
                    stick.touchActive = false;
                    stick.atMaximum = false;
                    stick.lastRelativeX = 0;
                    stick.lastRelativeY = 0;
                    knob.x = base.width / 2 - knob.width / 2;
                    knob.y = base.height / 2 - knob.height / 2;
                    stick.joystickMoved(0, 0);
                }
                stick.resizing = false;
                if (stick.editorRoot) stick.editorRoot.hideGuides();
            }
        }

        Rectangle {
            visible: stick.mode === 1
            width: Math.min(14 * stick.uiScale, Math.max(4 * stick.uiScale, stick.width * 0.2))
            height: Math.min(14 * stick.uiScale, Math.max(4 * stick.uiScale, stick.height * 0.2))
            radius: 3
            color: "#35c96f"
            border.color: "white"
            border.width: stick.uiScale
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: Math.max(4 * stick.uiScale, stick.width * 0.08)
            anchors.bottomMargin: Math.max(4 * stick.uiScale, stick.height * 0.08)
        }
    }

    Timer {
        interval: 16
        repeat: true
        running: stick.mode === 0 && stick.touchActive && stick.axisMode === "relative"
        onTriggered: {
            if (stick.lastRelativeX === 0 && stick.lastRelativeY === 0) return;
            var scale = stick.relativeSensitivity / 100;
            stick.joystickMoved(stick.lastRelativeX * 7 * scale, stick.lastRelativeY * 7 * scale);
        }
    }

    onModeChanged: {
        if (mode !== 0) {
            centerKnob();
            lastRelativeX = 0;
            lastRelativeY = 0;
            joystickMoved(0, 0);
        }
    }

    Component.onCompleted: {
        centerKnob();
        if (editorRoot) editorRoot.registerControl(stick);
    }

    Component.onDestruction: {
        if (editorRoot) editorRoot.unregisterControl(stick);
    }
}
