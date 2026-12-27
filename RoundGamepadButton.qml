import QtQuick 6.4
import QtQuick.Controls 6.4

Button {
    id: roundButton
    property alias label: roundButtonLabel.text

    width: 80
    height: 80

    signal buttonPressed()
    signal buttonReleased()

    property int mode: 0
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
        radius: width / 2
        border.color: roundButton.mode === 1 ? "#35c96f" : "gray"
        border.width: 4
    }

    contentItem: Text {
        id: roundButtonLabel
        text: "A"
        color: roundButton.mode === 1 ? "#35c96f" : "gray"
        font.bold: true
        font.pixelSize: 24
        width: parent.width
        height: parent.height
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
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
                roundButton.pressSceneX = tp.sceneX;
                roundButton.pressSceneY = tp.sceneY;
                roundButton.initialX = roundButton.x;
                roundButton.initialY = roundButton.y;
                roundButton.initialWidth = roundButton.width;
                roundButton.initialHeight = roundButton.height;
                roundButton.resizing = tp.x >= roundButton.width - 30 && tp.y >= roundButton.height - 30;
            }
        }

        onTouchUpdated: {
            var tp = area.touchPoints[0];
            if (roundButton.mode === 1 && (tp.pressed || tp.updated)) {
                var deltaX = tp.sceneX - roundButton.pressSceneX;
                var deltaY = tp.sceneY - roundButton.pressSceneY;
                if (roundButton.resizing) {
                    roundButton.width = Math.max(48, roundButton.initialWidth + deltaX);
                    roundButton.height = Math.max(48, roundButton.initialHeight + deltaY);
                } else {
                    roundButton.x = roundButton.initialX + deltaX;
                    roundButton.y = roundButton.initialY + deltaY;
                }
            }
        }

        onReleased: {
            if (roundButton.mode === 0) {
                roundButton.buttonReleased();
            }
            body.color = "transparent";
            body.opacity = 0.6;
            roundButton.resizing = false;
        }
    }

    Rectangle {
        visible: roundButton.mode === 1
        width: 20
        height: 20
        radius: 3
        color: "#35c96f"
        border.color: "white"
        border.width: 1
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 2
    }
}
