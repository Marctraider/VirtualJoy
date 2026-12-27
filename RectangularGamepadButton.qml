import QtQuick 6.4
import QtQuick.Controls 6.4

Button {
    id: rectangularButton
    property alias label: rectangularButtonLabel.text

    width: 160
    height: 80

    signal buttonPressed()
    signal buttonReleased()

    property int mode: 0
    property var editorRoot
    property string settingsKey: ""
    property bool squareSettingsSize: false
    property bool editClickEnabled: false
    property bool editMoved: false
    property bool resizing: false
    property real pressSceneX: 0
    property real pressSceneY: 0
    property real initialX: 0
    property real initialY: 0
    property real initialWidth: 160
    property real initialHeight: 80

    background: Rectangle {
        id: body
        color: "transparent"
        opacity: 0.6
        border.width: 4
        border.color: rectangularButton.mode === 1 ? "#35c96f" : "gray"
    }

    contentItem: Text {
        id: rectangularButtonLabel
        text: "A"
        color: rectangularButton.mode === 1 ? "#35c96f" : "gray"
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
            if (rectangularButton.mode === 0) {
                rectangularButton.buttonPressed();
                body.color = "white";
                body.opacity = 1;
            } else {
                rectangularButton.pressSceneX = tp.sceneX;
                rectangularButton.pressSceneY = tp.sceneY;
                rectangularButton.editMoved = false;
                rectangularButton.initialX = rectangularButton.x;
                rectangularButton.initialY = rectangularButton.y;
                rectangularButton.initialWidth = rectangularButton.width;
                rectangularButton.initialHeight = rectangularButton.height;
                rectangularButton.resizing = tp.x >= rectangularButton.width - 30 && tp.y >= rectangularButton.height - 30;
                if (rectangularButton.editorRoot) rectangularButton.editorRoot.updateGuides(rectangularButton);
            }
        }

        onTouchUpdated: {
            var tp = area.touchPoints[0];
            if (rectangularButton.mode === 1 && (tp.pressed || tp.updated)) {
                var deltaX = tp.sceneX - rectangularButton.pressSceneX;
                var deltaY = tp.sceneY - rectangularButton.pressSceneY;
                if (Math.abs(deltaX) + Math.abs(deltaY) > 4) rectangularButton.editMoved = true;
                if (rectangularButton.resizing) {
                    rectangularButton.width = rectangularButton.editorRoot.clampSize(rectangularButton.initialWidth + deltaX, 50, rectangularButton.editorRoot.width - rectangularButton.x);
                    rectangularButton.height = rectangularButton.editorRoot.clampSize(rectangularButton.initialHeight + deltaY, 50, rectangularButton.editorRoot.height - rectangularButton.y);
                } else {
                    rectangularButton.x = rectangularButton.editorRoot.clampPosition(rectangularButton.initialX + deltaX, rectangularButton.width, rectangularButton.editorRoot.width);
                    rectangularButton.y = rectangularButton.editorRoot.clampPosition(rectangularButton.initialY + deltaY, rectangularButton.height, rectangularButton.editorRoot.height);
                }
                if (rectangularButton.editorRoot) rectangularButton.editorRoot.updateGuides(rectangularButton);
            }
        }

        onReleased: {
            if (rectangularButton.mode === 0 || (rectangularButton.editClickEnabled && !rectangularButton.editMoved && !rectangularButton.resizing)) {
                rectangularButton.buttonReleased();
            }
            body.color = "transparent";
            body.opacity = 0.6;
            rectangularButton.resizing = false;
            if (rectangularButton.editorRoot) rectangularButton.editorRoot.hideGuides();
        }
    }

    Component.onCompleted: {
        if (editorRoot) editorRoot.registerControl(rectangularButton);
    }

    Component.onDestruction: {
        if (editorRoot) editorRoot.unregisterControl(rectangularButton);
    }

    Rectangle {
        visible: rectangularButton.mode === 1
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
