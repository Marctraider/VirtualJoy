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
            var borderWidth = 4 * dpad.uiScale;
            ctx.translate(borderWidth / 2, borderWidth / 2);
            w -= borderWidth;
            h -= borderWidth;
            var armX = w / 3;
            var armY = h / 3;
            ctx.clearRect(0, 0, w, h);
            var radius = Math.max(2 * dpad.uiScale, Math.min(7 * dpad.uiScale, Math.min(w, h) / 15));
            var x1 = armX, x2 = 2 * armX;
            var y1 = armY, y2 = 2 * armY;
            ctx.beginPath();
            ctx.moveTo(x1 + radius, 0);
            ctx.lineTo(x2 - radius, 0);
            ctx.quadraticCurveTo(x2, 0, x2, radius);
            ctx.lineTo(x2, y1 - radius);
            ctx.quadraticCurveTo(x2, y1, x2 + radius, y1);
            ctx.lineTo(w - radius, y1);
            ctx.quadraticCurveTo(w, y1, w, y1 + radius);
            ctx.lineTo(w, y2 - radius);
            ctx.quadraticCurveTo(w, y2, w - radius, y2);
            ctx.lineTo(x2 + radius, y2);
            ctx.quadraticCurveTo(x2, y2, x2, y2 + radius);
            ctx.lineTo(x2, h - radius);
            ctx.quadraticCurveTo(x2, h, x2 - radius, h);
            ctx.lineTo(x1 + radius, h);
            ctx.quadraticCurveTo(x1, h, x1, h - radius);
            ctx.lineTo(x1, y2 + radius);
            ctx.quadraticCurveTo(x1, y2, x1 - radius, y2);
            ctx.lineTo(radius, y2);
            ctx.quadraticCurveTo(0, y2, 0, y2 - radius);
            ctx.lineTo(0, y1 + radius);
            ctx.quadraticCurveTo(0, y1, radius, y1);
            ctx.lineTo(x1 - radius, y1);
            ctx.quadraticCurveTo(x1, y1, x1, y1 - radius);
            ctx.lineTo(x1, radius);
            ctx.quadraticCurveTo(x1, 0, x1 + radius, 0);
            ctx.closePath();
            ctx.fillStyle = "rgba(85, 85, 85, 0.72)";
            ctx.fill();

            ctx.lineWidth = borderWidth;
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
        color: dpad.activeDirections.indexOf("up") !== -1 ? "white" : "#c8c8c8"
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
        color: dpad.activeDirections.indexOf("down") !== -1 ? "white" : "#c8c8c8"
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
        color: dpad.activeDirections.indexOf("left") !== -1 ? "white" : "#c8c8c8"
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
        color: dpad.activeDirections.indexOf("right") !== -1 ? "white" : "#c8c8c8"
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
