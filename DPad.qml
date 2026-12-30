import QtQuick 6.4

Item {
    id: dpad
    width: 120
    height: 120
    clip: true

    signal controlSelected()
    signal directionsChanged(var previous, var current)

    property string label: "D-pad"
    property string controlType: "dpad"
    property string controlAction: "dpad"
    property bool isSelected: false
    property int mode: 0
    property var editorRoot
    property real uiScale: dpad.editorRoot ? dpad.editorRoot.uiScale : 1
    property string settingsKey: ""
    property string inputShape: "dpad"
    property var activeDirections: []
    property bool resizing: false
    property real pressSceneX: 0
    property real pressSceneY: 0
    property real initialX: 0
    property real initialY: 0
    property real initialSize: 120

    function setDirections(next) {
        var previous = activeDirections.slice(0);
        var changed = previous.length !== next.length;
        if (!changed) {
            for (var i = 0; i < previous.length; ++i) {
                if (next.indexOf(previous[i]) === -1) {
                    changed = true;
                    break;
                }
            }
        }
        if (changed) {
            activeDirections = next;
            directionsChanged(previous, next);
        }
    }

    function updateDirectionAt(px, py) {
        var dx = (px / width) - 0.5;
        var dy = (py / height) - 0.5;
        var ax = Math.abs(dx);
        var ay = Math.abs(dy);
        var next = [];
        // The entire central square between the four visible arms is neutral.
        if (px >= width / 3 && px <= 2 * width / 3
                && py >= height / 3 && py <= 2 * height / 3) {
            setDirections(next);
            return;
        }
        if (ax > ay * 2.0) {
            next.push(dx < 0 ? "left" : "right");
        } else if (ay > ax * 2.0) {
            next.push(dy < 0 ? "up" : "down");
        } else {
            next.push(dy < 0 ? "up" : "down");
            next.push(dx < 0 ? "left" : "right");
        }
        setDirections(next);
    }

    Canvas {
        id: crossFace
        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            var w = width;
            var h = height;
            var armX = w / 3;
            var armY = h / 3;
            ctx.clearRect(0, 0, w, h);
            ctx.beginPath();
            ctx.moveTo(armX, 0);
            ctx.lineTo(2 * armX, 0);
            ctx.lineTo(2 * armX, armY);
            ctx.lineTo(w, armY);
            ctx.lineTo(w, 2 * armY);
            ctx.lineTo(2 * armX, 2 * armY);
            ctx.lineTo(2 * armX, h);
            ctx.lineTo(armX, h);
            ctx.lineTo(armX, 2 * armY);
            ctx.lineTo(0, 2 * armY);
            ctx.lineTo(0, armY);
            ctx.lineTo(armX, armY);
            ctx.closePath();
            ctx.fillStyle = "rgba(85, 85, 85, 0.72)";
            ctx.fill();

            ctx.lineWidth = Math.max(dpad.uiScale, Math.min(2 * dpad.uiScale, Math.min(w, h) / 30));
            ctx.strokeStyle = dpad.isSelected ? "#f5c542" : dpad.mode === 1 ? "#35c96f" : "gray";
            ctx.stroke();
        }
    }

    onWidthChanged: crossFace.requestPaint()
    onHeightChanged: crossFace.requestPaint()
    onModeChanged: crossFace.requestPaint()
    onIsSelectedChanged: crossFace.requestPaint()

    Text {
        width: parent.width * 0.32
        height: parent.height * 0.32
        x: (parent.width - width) / 2
        y: parent.height * 0.01
        text: "▲"
        color: dpad.activeDirections.indexOf("up") !== -1 ? "#35c96f" : "#c8c8c8"
        font.pixelSize: parent.height * 0.22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        width: parent.width * 0.32
        height: parent.height * 0.32
        x: (parent.width - width) / 2
        y: parent.height * 0.67
        text: "▼"
        color: dpad.activeDirections.indexOf("down") !== -1 ? "#35c96f" : "#c8c8c8"
        font.pixelSize: parent.height * 0.22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        width: parent.width * 0.32
        height: parent.height * 0.32
        x: parent.width * 0.01
        y: (parent.height - height) / 2
        text: "◀"
        color: dpad.activeDirections.indexOf("left") !== -1 ? "#35c96f" : "#c8c8c8"
        font.pixelSize: parent.height * 0.22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        width: parent.width * 0.32
        height: parent.height * 0.32
        x: parent.width * 0.67
        y: (parent.height - height) / 2
        text: "▶"
        color: dpad.activeDirections.indexOf("right") !== -1 ? "#35c96f" : "#c8c8c8"
        font.pixelSize: parent.height * 0.22
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    MultiPointTouchArea {
        id: area
        anchors.fill: parent
        touchPoints: [ TouchPoint { id: point } ]

        onPressed: {
            console.info("VirtualJoy touch press: D-pad");
            var tp = area.touchPoints[0];
            if (dpad.mode === 0) {
                dpad.updateDirectionAt(tp.x, tp.y);
            } else {
                dpad.controlSelected();
                dpad.pressSceneX = tp.sceneX;
                dpad.pressSceneY = tp.sceneY;
                dpad.initialX = dpad.x;
                dpad.initialY = dpad.y;
                dpad.initialSize = dpad.width;
                dpad.resizing = tp.x >= dpad.width * 0.38
                    && tp.y >= dpad.height - Math.min(24 * dpad.uiScale, dpad.height * 0.2);
                if (dpad.editorRoot) dpad.editorRoot.updateGuides(dpad);
            }
        }

        onTouchUpdated: {
            var tp = area.touchPoints[0];
            if (dpad.mode === 0) {
                if (tp.pressed || tp.updated)
                    dpad.updateDirectionAt(tp.x, tp.y);
            } else if (tp.pressed || tp.updated) {
                var deltaX = tp.sceneX - dpad.pressSceneX;
                var deltaY = tp.sceneY - dpad.pressSceneY;
                if (dpad.resizing) {
                    var sizeDelta = Math.abs(deltaX) > Math.abs(deltaY) ? deltaX : deltaY;
                    var available = Math.min(dpad.editorRoot.width - dpad.x, dpad.editorRoot.height - dpad.y);
                    var newSize = dpad.editorRoot.clampSize(dpad.initialSize + sizeDelta, dpad.editorRoot.gridSize, available);
                    dpad.editorRoot.tryResizeControl(dpad, newSize, newSize);
                } else {
                    dpad.editorRoot.tryMoveControl(dpad, dpad.initialX + deltaX, dpad.initialY + deltaY);
                }
                if (dpad.editorRoot) dpad.editorRoot.updateGuides(dpad);
            }
        }

        onReleased: {
            if (dpad.mode === 0)
                dpad.setDirections([]);
            dpad.resizing = false;
            if (dpad.editorRoot) dpad.editorRoot.hideGuides();
        }
    }

    Rectangle {
        visible: dpad.mode === 1
        width: 14 * dpad.uiScale
        height: 14 * dpad.uiScale
        radius: 3
        color: "#35c96f"
        border.color: "white"
        border.width: dpad.uiScale
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    Component.onCompleted: {
        if (editorRoot) editorRoot.registerControl(dpad);
    }
    Component.onDestruction: {
        if (editorRoot) editorRoot.unregisterControl(dpad);
    }
}
