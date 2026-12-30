import QtQuick 6.4
import QtQuick.Controls 6.4

Button {
    id: rectangularButton
    property string label: "A"
    property string glyph: ""

    width: 160
    height: 80
    clip: true

    signal buttonPressed()
    signal buttonReleased()
    signal keyboardPressed()
    signal keyboardReleased()
    signal controlSelected()

    property string controlType: ""
    property string controlAction: ""
    property string keyboardKey: ""
    property var keyboardModifiers: []
    property bool isSelected: false

    property int mode: 0
    property var editorRoot
    property real uiScale: rectangularButton.editorRoot ? rectangularButton.editorRoot.uiScale : 1
    property string settingsKey: ""
    property string inputShape: "rect"
    property string displayShape: "rect"
    property bool squareSettingsSize: false
    property bool editClickEnabled: false
    property bool layoutReserved: false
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
        border.width: 2 * rectangularButton.uiScale
        radius: rectangularButton.displayShape === "circle" ? Math.min(width, height) / 2 : 0
        border.color: rectangularButton.isSelected ? "#f5c542" : rectangularButton.mode === 1 ? "#35c96f" : "gray"
    }

    contentItem: Text {
        id: rectangularButtonLabel
        anchors.fill: parent
        anchors.margins: 1
        text: rectangularButton.glyph.length > 0 ? rectangularButton.glyph : rectangularButton.label
        color: rectangularButton.mode === 1 ? "#35c96f" : "gray"
        font.bold: true
        font.pixelSize: Math.max(rectangularButton.uiScale, Math.min(24 * rectangularButton.uiScale, Math.min(rectangularButton.width, rectangularButton.height) * 0.55))
        fontSizeMode: Text.Fit
        minimumPixelSize: 1
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // The reserved Mode control is a single-tap action, not a multi-touch gamepad button.
    // Give it Qt Quick's native tap recognizer instead of the MultiPointTouchArea used by controls.
    TapHandler {
        enabled: rectangularButton.layoutReserved
        gesturePolicy: TapHandler.ReleaseWithinBounds
        onPressedChanged: {
            body.color = pressed ? "white" : "transparent";
            body.opacity = pressed ? 1 : 0.6;
        }
        onTapped: rectangularButton.buttonReleased()
        onCanceled: {
            body.color = "transparent";
            body.opacity = 0.6;
        }
    }

    MultiPointTouchArea {
        id: area
        enabled: !rectangularButton.layoutReserved
        anchors.fill: parent
        touchPoints: [
            TouchPoint { id: tp1 },
            TouchPoint { id: tp2 }
        ]

        onPressed: {
            console.info("VirtualJoy touch press:", rectangularButton.layoutReserved ? "Mode" : rectangularButton.label);
            var tp = area.touchPoints[0];
            if (rectangularButton.mode === 0) {
                if (rectangularButton.controlType === "keyboardKey") rectangularButton.keyboardPressed();
                else rectangularButton.buttonPressed();
                body.color = "white";
                body.opacity = 1;
            } else {
                if (!rectangularButton.layoutReserved) rectangularButton.controlSelected();
                rectangularButton.pressSceneX = tp.sceneX;
                rectangularButton.pressSceneY = tp.sceneY;
                rectangularButton.editMoved = false;
                rectangularButton.initialX = rectangularButton.x;
                rectangularButton.initialY = rectangularButton.y;
                rectangularButton.initialWidth = rectangularButton.width;
                rectangularButton.initialHeight = rectangularButton.height;
                rectangularButton.resizing = !rectangularButton.layoutReserved
                    && tp.x >= rectangularButton.width - Math.min(30 * rectangularButton.uiScale, rectangularButton.width * 0.35)
                    && tp.y >= rectangularButton.height - Math.min(30 * rectangularButton.uiScale, rectangularButton.height * 0.35);
                if (rectangularButton.editorRoot) rectangularButton.editorRoot.updateGuides(rectangularButton);
            }
        }

        onTouchUpdated: {
            var tp = area.touchPoints[0];
            if (rectangularButton.mode === 1 && (tp.pressed || tp.updated)) {
                var deltaX = tp.sceneX - rectangularButton.pressSceneX;
                var deltaY = tp.sceneY - rectangularButton.pressSceneY;
                if (Math.abs(deltaX) + Math.abs(deltaY) > 4 * rectangularButton.uiScale) rectangularButton.editMoved = true;
                if (rectangularButton.resizing) {
                    if (rectangularButton.displayShape === "circle") {
                        var circleDelta = Math.abs(deltaX) > Math.abs(deltaY) ? deltaX : deltaY;
                        var circleSize = rectangularButton.editorRoot.clampSize(
                            rectangularButton.initialWidth + circleDelta, rectangularButton.editorRoot.gridSize,
                            Math.min(rectangularButton.editorRoot.width - rectangularButton.x,
                                     rectangularButton.editorRoot.height - rectangularButton.y));
                        rectangularButton.editorRoot.tryResizeControl(rectangularButton, circleSize, circleSize);
                    } else {
                        rectangularButton.editorRoot.tryResizeControl(
                            rectangularButton,
                            rectangularButton.initialWidth + deltaX,
                            rectangularButton.initialHeight + deltaY
                        );
                    }
                } else {
                    rectangularButton.editorRoot.tryMoveControl(
                        rectangularButton,
                        rectangularButton.initialX + deltaX,
                        rectangularButton.initialY + deltaY
                    );
                }
                if (rectangularButton.editorRoot) rectangularButton.editorRoot.updateGuides(rectangularButton);
            }
        }

        onReleased: {
            if (rectangularButton.mode === 0 || (rectangularButton.editClickEnabled && !rectangularButton.editMoved && !rectangularButton.resizing)) {
                if (rectangularButton.controlType === "keyboardKey") rectangularButton.keyboardReleased();
                else rectangularButton.buttonReleased();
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
        visible: rectangularButton.mode === 1 && !rectangularButton.layoutReserved
        width: Math.min(20 * rectangularButton.uiScale, Math.max(4 * rectangularButton.uiScale, rectangularButton.width * 0.3))
        height: Math.min(20 * rectangularButton.uiScale, Math.max(4 * rectangularButton.uiScale, rectangularButton.height * 0.3))
        radius: 3
        color: "#35c96f"
        border.color: "white"
        border.width: rectangularButton.uiScale
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 2
    }
}
