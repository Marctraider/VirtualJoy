import QtQuick 6.4
import QtQuick.Controls 6.4

Button {
    id: roundButton
    property alias label: roundButtonLabel.text

    width: 80
    height: 80
    clip: true

    signal buttonPressed()
    signal buttonReleased()
    signal controlSelected()

    property string controlType: ""
    property string controlAction: ""
    property bool isSelected: false

    property int mode: 0
    property var editorRoot
    property real uiScale: roundButton.editorRoot ? roundButton.editorRoot.uiScale : 1
    property string settingsKey: ""
    property string inputShape: "ellipse"
    property string displayShape: "circle"
    property bool squareSettingsSize: false
    property bool resizing: false
    property real pressSceneX: 0
    property real pressSceneY: 0
    property real initialX: 0
    property real initialY: 0
    property real initialWidth: 80
    property real initialHeight: 80

    background: Rectangle {
        id: body
        color: "transparent"
        opacity: 0.6
        radius: roundButton.displayShape === "circle" ? Math.min(width, height) / 2 : 0
        border.color: roundButton.isSelected ? "#f5c542" : roundButton.mode === 1 ? "#35c96f" : "gray"
        border.width: 3 * roundButton.uiScale
    }

    contentItem: Item {
        Text {
            id: roundButtonLabel
            anchors.centerIn: parent
            width: Math.max(0, Math.min(parent.width, parent.height) * 0.70)
            height: width
            text: "A"
            color: roundButton.mode === 1 ? "#35c96f" : "gray"
            font.bold: true
            font.pixelSize: Math.max(roundButton.uiScale, Math.min(roundButton.width, roundButton.height) * 0.55)
            fontSizeMode: Text.Fit
            minimumPixelSize: 1
            wrapMode: Text.NoWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    MultiPointTouchArea {
        id: area
        anchors.fill: parent
        touchPoints: [
            TouchPoint { id: tp1 },
            TouchPoint { id: tp2 }
        ]

        onPressed: {
            var tp = area.touchPoints[0];
            if (roundButton.mode === 0) {
                roundButton.buttonPressed();
                body.color = "white";
                body.opacity = 1;
            } else {
                roundButton.controlSelected();
                roundButton.pressSceneX = tp.sceneX;
                roundButton.pressSceneY = tp.sceneY;
                roundButton.initialX = roundButton.x;
                roundButton.initialY = roundButton.y;
                roundButton.initialWidth = roundButton.width;
                roundButton.initialHeight = roundButton.height;
                roundButton.resizing = tp.x >= roundButton.width * 0.72
                    && tp.y >= roundButton.height * 0.72;
                if (roundButton.editorRoot) roundButton.editorRoot.updateGuides(roundButton);
            }
        }

        onTouchUpdated: {
            var tp = area.touchPoints[0];
            if (roundButton.mode === 1 && (tp.pressed || tp.updated)) {
                var deltaX = tp.sceneX - roundButton.pressSceneX;
                var deltaY = tp.sceneY - roundButton.pressSceneY;
                if (roundButton.resizing) {
                    var sizeDelta = Math.abs(deltaX) > Math.abs(deltaY) ? deltaX : deltaY;
                    var available = Math.min(roundButton.editorRoot.width - roundButton.x, roundButton.editorRoot.height - roundButton.y);
                    var newSize = roundButton.editorRoot.clampSize(roundButton.initialWidth + sizeDelta, roundButton.editorRoot.gridSize, available);
                    roundButton.editorRoot.tryResizeControl(roundButton, newSize, newSize);
                } else {
                    roundButton.editorRoot.tryMoveControl(roundButton, roundButton.initialX + deltaX, roundButton.initialY + deltaY);
                }
                if (roundButton.editorRoot) roundButton.editorRoot.updateGuides(roundButton);
            }
        }

        function finishTouch() {
            if (roundButton.mode === 0)
                roundButton.buttonReleased();
            body.color = "transparent";
            body.opacity = 0.6;
            roundButton.resizing = false;
            if (roundButton.editorRoot) roundButton.editorRoot.hideGuides();
        }

        onReleased: finishTouch()
        onCanceled: finishTouch()
    }

    Component.onCompleted: {
        if (editorRoot) editorRoot.registerControl(roundButton);
    }

    Component.onDestruction: {
        if (editorRoot) editorRoot.unregisterControl(roundButton);
    }

    Rectangle {
        visible: roundButton.mode === 1
        width: Math.min(14 * roundButton.uiScale, Math.max(4 * roundButton.uiScale, roundButton.width * 0.2))
        height: Math.min(14 * roundButton.uiScale, Math.max(4 * roundButton.uiScale, roundButton.height * 0.2))
        radius: 3
        color: "#35c96f"
        border.color: "white"
        border.width: roundButton.uiScale
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: Math.max(4 * roundButton.uiScale, roundButton.width * 0.08)
        anchors.bottomMargin: Math.max(4 * roundButton.uiScale, roundButton.height * 0.08)
        z: 2
    }
}
