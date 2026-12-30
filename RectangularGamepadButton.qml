import QtQuick 6.4
import QtQuick.Controls 6.4

Button {
    id: rectangularButton
    property string label: "A"
    property string glyph: ""
    onGlyphChanged: glyphCanvas.requestPaint()
    onModeChanged: glyphCanvas.requestPaint()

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
        border.width: 3 * rectangularButton.uiScale
        radius: rectangularButton.displayShape === "circle" ? Math.min(width, height) / 2 : 0
        border.color: rectangularButton.isSelected ? "#f5c542" : rectangularButton.mode === 1 ? "#35c96f" : "gray"
    }

    contentItem: Item {
        Text {
            id: rectangularButtonLabel
            anchors.fill: parent
            anchors.margins: 1
            visible: !rectangularButton.glyph.startsWith("icon:") && !rectangularButton.glyph.startsWith("badge:")
            text: rectangularButton.glyph.length > 0 ? rectangularButton.glyph : rectangularButton.label
            color: rectangularButton.mode === 1 ? "#35c96f" : "gray"
            font.bold: true
            font.pixelSize: Math.max(rectangularButton.uiScale, Math.min(rectangularButton.width, rectangularButton.height) * 0.55)
            fontSizeMode: Text.Fit
            minimumPixelSize: 1
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle {
            visible: rectangularButton.glyph.startsWith("badge:")
            width: Math.max(rectangularButton.uiScale * 25, Math.min(rectangularButton.width, rectangularButton.height) * 0.43)
            height: width
            radius: width * 0.24
            color: rectangularButton.mode === 1 ? "#d92335c96f" : "#b820242b"
            border.color: rectangularButton.mode === 1 ? "#35c96f" : "#b8b8b8"
            border.width: Math.max(1, rectangularButton.uiScale)
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: rectangularButton.width * 0.025
            anchors.topMargin: rectangularButton.height * 0.025
            z: 2
            Text {
                anchors.fill: parent
                text: rectangularButton.glyph.substring(6)
                color: rectangularButton.mode === 1 ? "#35c96f" : "#f2f2f2"
                font.bold: true
                font.pixelSize: parent.width * 0.7
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        Canvas {
            id: glyphCanvas
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) * 0.62
            height: width
            visible: rectangularButton.glyph.startsWith("icon:")
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = rectangularButton.mode === 1 ? "#35c96f" : "#b8b8b8";
                ctx.fillStyle = ctx.strokeStyle;
                ctx.lineWidth = Math.max(2, width * 0.055);
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                var g = rectangularButton.glyph;
                if (g === "icon:steam") {
                    ctx.beginPath(); ctx.arc(width*0.52,height*0.48,width*0.38,0,Math.PI*2); ctx.stroke();
                    ctx.beginPath(); ctx.arc(width*0.67,height*0.31,width*0.13,0,Math.PI*2); ctx.stroke();
                    ctx.beginPath(); ctx.arc(width*0.67,height*0.31,width*0.045,0,Math.PI*2); ctx.fill();
                    ctx.beginPath(); ctx.moveTo(width*0.18,height*0.66); ctx.lineTo(width*0.43,height*0.53); ctx.lineTo(width*0.57,height*0.61); ctx.stroke();
                    ctx.beginPath(); ctx.arc(width*0.62,height*0.62,width*0.16,0,Math.PI*2); ctx.stroke();
                } else if (g === "icon:keyboard") {
                    ctx.beginPath(); ctx.rect(width*0.06,height*0.22,width*0.88,height*0.56,width*0.07); ctx.stroke();
                    for (var row=0; row<2; ++row) for (var col=0; col<6; ++col) {
                        ctx.beginPath(); ctx.rect(width*(0.14+col*0.125),height*(0.31+row*0.17),width*0.07,height*0.09,width*0.015); ctx.fill();
                    }
                    ctx.beginPath(); ctx.rect(width*0.31,height*0.68,width*0.38,height*0.045,width*0.02); ctx.fill();
                } else if (g === "icon:gamepad") {
                    ctx.beginPath(); ctx.moveTo(width*0.23,height*0.35); ctx.quadraticCurveTo(width*0.5,height*0.22,width*0.77,height*0.35); ctx.lineTo(width*0.9,height*0.72); ctx.quadraticCurveTo(width*0.83,height*0.88,width*0.68,height*0.74); ctx.lineTo(width*0.32,height*0.74); ctx.quadraticCurveTo(width*0.17,height*0.88,width*0.1,height*0.72); ctx.closePath(); ctx.stroke();
                    ctx.beginPath(); ctx.moveTo(width*0.27,height*0.43); ctx.lineTo(width*0.27,height*0.63); ctx.moveTo(width*0.17,height*0.53); ctx.lineTo(width*0.37,height*0.53); ctx.stroke();
                    ctx.beginPath(); ctx.arc(width*0.68,height*0.48,width*0.035,0,Math.PI*2); ctx.fill(); ctx.beginPath(); ctx.arc(width*0.78,height*0.6,width*0.035,0,Math.PI*2); ctx.fill();
                } else if (g === "icon:mouse" || g === "icon:touch") {
                    ctx.beginPath(); ctx.rect(width*0.27,height*0.08,width*0.46,height*0.84,width*0.22); ctx.stroke();
                    ctx.beginPath(); ctx.moveTo(width*0.5,height*0.1); ctx.lineTo(width*0.5,height*0.44); ctx.stroke();
                    if (g === "icon:touch") { ctx.beginPath(); ctx.arc(width*0.5,height*0.52,width*0.12,0,Math.PI*2); ctx.stroke(); }
                } else if (g === "icon:power") {
                    ctx.beginPath(); ctx.arc(width*0.5,height*0.55,width*0.32,Math.PI*0.2,Math.PI*1.8); ctx.stroke();
                    ctx.beginPath(); ctx.moveTo(width*0.5,height*0.08); ctx.lineTo(width*0.5,height*0.52); ctx.stroke();
                } else if (g === "icon:home") {
                    ctx.beginPath(); ctx.moveTo(width*0.1,height*0.48); ctx.lineTo(width*0.5,height*0.12); ctx.lineTo(width*0.9,height*0.48); ctx.moveTo(width*0.22,height*0.43); ctx.lineTo(width*0.22,height*0.88); ctx.lineTo(width*0.78,height*0.88); ctx.lineTo(width*0.78,height*0.43); ctx.stroke();
                } else if (g === "icon:back") {
                    ctx.beginPath(); ctx.moveTo(width*0.84,height*0.5); ctx.lineTo(width*0.18,height*0.5); ctx.lineTo(width*0.46,height*0.22); ctx.moveTo(width*0.18,height*0.5); ctx.lineTo(width*0.46,height*0.78); ctx.stroke();
                } else if (g === "icon:menu") {
                    for (var j=0;j<3;++j) { ctx.beginPath(); ctx.moveTo(width*0.18,height*(0.3+j*0.2)); ctx.lineTo(width*0.82,height*(0.3+j*0.2)); ctx.stroke(); }
                } else if (g === "icon:settings") {
                    ctx.beginPath(); ctx.arc(width*0.5,height*0.5,width*0.29,0,Math.PI*2); ctx.stroke(); ctx.beginPath(); ctx.arc(width*0.5,height*0.5,width*0.1,0,Math.PI*2); ctx.stroke();
                    for(var k=0;k<8;++k){var a=k*Math.PI/4;ctx.beginPath();ctx.moveTo(width*(0.5+Math.cos(a)*0.3),height*(0.5+Math.sin(a)*0.3));ctx.lineTo(width*(0.5+Math.cos(a)*0.43),height*(0.5+Math.sin(a)*0.43));ctx.stroke();}
                } else if (g === "icon:volume" || g === "icon:mute") {
                    ctx.beginPath(); ctx.moveTo(width*0.12,height*0.42); ctx.lineTo(width*0.3,height*0.42); ctx.lineTo(width*0.52,height*0.24); ctx.lineTo(width*0.52,height*0.76); ctx.lineTo(width*0.3,height*0.58); ctx.lineTo(width*0.12,height*0.58); ctx.closePath(); ctx.stroke();
                    if (g === "icon:mute") { ctx.beginPath(); ctx.moveTo(width*0.64,height*0.36); ctx.lineTo(width*0.88,height*0.64); ctx.moveTo(width*0.88,height*0.36); ctx.lineTo(width*0.64,height*0.64); ctx.stroke(); }
                    else { ctx.beginPath(); ctx.arc(width*0.48,height*0.5,width*0.32,-0.8,0.8); ctx.stroke(); }
                } else if (g === "icon:mic") {
                    ctx.beginPath(); ctx.rect(width*0.38,height*0.1,width*0.24,height*0.5,width*0.12); ctx.stroke();
                    ctx.beginPath(); ctx.arc(width*0.5,height*0.48,width*0.3,0,Math.PI); ctx.stroke(); ctx.beginPath(); ctx.moveTo(width*0.5,height*0.78); ctx.lineTo(width*0.5,height*0.94); ctx.moveTo(width*0.34,height*0.94); ctx.lineTo(width*0.66,height*0.94); ctx.stroke();
                } else if (g === "icon:display") {
                    ctx.beginPath(); ctx.rect(width*0.08,height*0.12,width*0.84,height*0.62,width*0.04); ctx.stroke();
                    ctx.beginPath(); ctx.moveTo(width*0.5,height*0.75); ctx.lineTo(width*0.5,height*0.9); ctx.moveTo(width*0.3,height*0.9); ctx.lineTo(width*0.7,height*0.9); ctx.stroke();
                }
            }
            onVisibleChanged: requestPaint()
            Component.onCompleted: requestPaint()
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

        function finishTouch() {
            if (rectangularButton.mode === 0 || (rectangularButton.editClickEnabled && !rectangularButton.editMoved && !rectangularButton.resizing)) {
                if (rectangularButton.controlType === "keyboardKey") rectangularButton.keyboardReleased();
                else rectangularButton.buttonReleased();
            }
            body.color = "transparent";
            body.opacity = 0.6;
            rectangularButton.resizing = false;
            if (rectangularButton.editorRoot) rectangularButton.editorRoot.hideGuides();
        }

        onReleased: finishTouch()
        onCanceled: finishTouch()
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
