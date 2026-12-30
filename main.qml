import QtQuick 6.4
import QtQuick.Controls 6.4
import QtQuick.Window 6.4

Window {
    id: root
    visible: false
    width: 800
    height: 480
    title: qsTr("VirtualJoy")
    flags: Qt.FramelessWindowHint
    color: "transparent"

    property int mode: 0
    property real guideX: 0
    property real guideY: 0
    property bool guidesVisible: false
    property bool geometryValidated: false
    property bool addMenuOpen: false
    property bool shapeMenuOpen: false
    property bool opacityMenuOpen: false
    property bool gamepadMenuOpen: false
    property bool keyboardMenuOpen: false
    property bool mouseMenuOpen: false
    property bool modifierMenuOpen: false
    property bool glyphMenuOpen: false
    property bool systemMenuOpen: false
    readonly property var keyboardChoices: [
        "A","B","C","D","E","F","G","H","I","J","K","L","M",
        "N","O","P","Q","R","S","T","U","V","W","X","Y","Z",
        "0","1","2","3","4","5","6","7","8","9",
        "F1","F2","F3","F4","F5","F6","F7","F8","F9","F10","F11","F12",
        "Space","Enter","Escape","Tab","Backspace","Delete","Insert",
        "Home","End","PageUp","PageDown","Up","Down","Left","Right",
        "CapsLock","NumLock","ScrollLock","PrintScreen","Pause","Menu",
        "Minus","Equal","LeftBracket","RightBracket","Backslash","Semicolon","Apostrophe","Comma","Period","Slash",
        "Numpad0","Numpad1","Numpad2","Numpad3","Numpad4","Numpad5","Numpad6","Numpad7","Numpad8","Numpad9",
        "NumpadAdd","NumpadSubtract","NumpadMultiply","NumpadDivide","NumpadEnter","NumpadDecimal",
        "F13","F14","F15","F16","F17","F18","F19","F20","F21","F22","F23","F24",
        "LCtrl","RCtrl","LShift","RShift","LAlt","RAlt","LSuper","RSuper"
    ]
    readonly property var glyphChoices: [
        { symbol: "⌘", name: "Command" }, { symbol: "⇧", name: "Shift" }, { symbol: "⌃", name: "Control" }, { symbol: "⌥", name: "Alt" },
        { symbol: "⎋", name: "Escape" }, { symbol: "↵", name: "Enter" }, { symbol: "␣", name: "Space" }, { symbol: "⇥", name: "Tab" },
        { symbol: "⌫", name: "Backspace" }, { symbol: "⌦", name: "Delete" }, { symbol: "⇱", name: "Home" }, { symbol: "⇲", name: "End" },
        { symbol: "←", name: "Left" }, { symbol: "↑", name: "Up" }, { symbol: "→", name: "Right" }, { symbol: "↓", name: "Down" },
        { symbol: "⏮", name: "Previous" }, { symbol: "▶", name: "Play" }, { symbol: "Ⅱ", name: "Pause" }, { symbol: "⏹", name: "Stop" },
        { symbol: "⏭", name: "Next" }, { symbol: "🔊", name: "Volume" }, { symbol: "🔉", name: "Volume down" }, { symbol: "🔇", name: "Mute" },
        { symbol: "＋", name: "Plus" }, { symbol: "－", name: "Minus" }, { symbol: "✓", name: "Confirm" }, { symbol: "✕", name: "Cancel" },
        { symbol: "★", name: "Star" }, { symbol: "♥", name: "Heart" }, { symbol: "☰", name: "Menu" }, { symbol: "⚙", name: "Settings" },
        { symbol: "icon:steam", preview: "◉", name: "SteamOS" }, { symbol: "icon:keyboard", preview: "⌨", name: "Keyboard" },
        { symbol: "icon:gamepad", preview: "🎮", name: "Gamepad" }, { symbol: "icon:mouse", preview: "▣", name: "Mouse" },
        { symbol: "icon:power", preview: "⏻", name: "Power" }, { symbol: "icon:home", preview: "⌂", name: "Home" },
        { symbol: "icon:back", preview: "↶", name: "Back" }, { symbol: "icon:menu", preview: "☰", name: "Menu" },
        { symbol: "icon:settings", preview: "⚙", name: "Settings" }, { symbol: "icon:volume", preview: "◖))", name: "Volume" },
        { symbol: "icon:mute", preview: "◖×", name: "Mute" }, { symbol: "icon:mic", preview: "♩", name: "Microphone" },
        { symbol: "icon:touch", preview: "☝", name: "Touch" }, { symbol: "icon:display", preview: "▭", name: "Display" },
        { symbol: "badge:⌖", name: "Target (compact)" }, { symbol: "badge:⚔", name: "Attack (compact)" },
        { symbol: "badge:➤", name: "Move (compact)" }, { symbol: "badge:↗", name: "Attack-move (compact)" },
        { symbol: "badge:⛨", name: "Guard (compact)" }, { symbol: "badge:Ⅱ", name: "Hold position (compact)" },
        { symbol: "badge:⛔", name: "Stop (compact)" }, { symbol: "badge:◎", name: "Focus target (compact)" },
        { symbol: "badge:⇄", name: "Patrol (compact)" }, { symbol: "badge:⚑", name: "Rally point (compact)" },
        { symbol: "badge:＋", name: "Add to group (compact)" }, { symbol: "badge:↪", name: "Assign group (compact)" },
        { symbol: "badge:①", name: "Group 1 (compact)" }, { symbol: "badge:②", name: "Group 2 (compact)" },
        { symbol: "badge:③", name: "Group 3 (compact)" }, { symbol: "badge:④", name: "Group 4 (compact)" },
        { symbol: "badge:⑤", name: "Group 5 (compact)" }, { symbol: "badge:⑥", name: "Group 6 (compact)" },
        { symbol: "badge:⑦", name: "Group 7 (compact)" }, { symbol: "badge:⑧", name: "Group 8 (compact)" },
        { symbol: "badge:⑨", name: "Group 9 (compact)" }
    ]
    readonly property var modifierChoices: [
        { id: "LCtrl", label: "Left Ctrl" }, { id: "RCtrl", label: "Right Ctrl" },
        { id: "LShift", label: "Left Shift" }, { id: "RShift", label: "Right Shift" },
        { id: "LAlt", label: "Left Alt" }, { id: "RAlt", label: "Right Alt" },
        { id: "LSuper", label: "Left Super" }, { id: "RSuper", label: "Right Super" }
    ]
    property real overlayOpacity: Math.max(0.10, Math.min(1.0, Number(controlConfig.value("overlayOpacity", 100)) / 100))
    property var registeredControls: []
    property var selectedControl: null

    onModeChanged: {
        for (var i = 0; i < registeredControls.length; ++i)
            registeredControls[i].mode = mode;
        if (mode === 0) {
            if (selectedControl) selectedControl.isSelected = false;
            selectedControl = null;
            addMenuOpen = false;
            shapeMenuOpen = false;
            opacityMenuOpen = false;
            gamepadMenuOpen = false;
            keyboardMenuOpen = false;
            mouseMenuOpen = false;
            modifierMenuOpen = false;
            glyphMenuOpen = false;
            systemMenuOpen = false;
            hideGuides();
        }
        updateInputRegion();
    }

    // Use the Legion Go 2 panel's native 1920x1200 resolution as the
    // reference in both Gamescope and KDE. Qt reports KDE's 180% desktop
    // scaling as a smaller logical window, so this naturally produces the
    // same physical control size without a second DPR division.
    readonly property real effectiveUiScale: Math.min(width / 1920, height / 1200)
    // Child controls use editorRoot.uiScale for touch thresholds and resize handles.
    // Keep this compatibility property tied to the unified effective scale.
    readonly property real uiScale: effectiveUiScale
    property real appliedUiScale: 1
    readonly property real gridSize: 80 * effectiveUiScale
    readonly property real reservedTopHeight: 80 * effectiveUiScale
    function s(value) { return value * effectiveUiScale; }
    function saveControlGeometry(control) {
        controlConfig.saveGeometry(control.settingsKey,
            Math.round(control.x / effectiveUiScale), Math.round(control.y / effectiveUiScale),
            Math.round(control.width / effectiveUiScale), Math.round(control.height / effectiveUiScale));
    }

    function updateInputRegion() {
        // The window and controls are resized during startup. Do not publish
        // an input region based on provisional geometry; it can leave the
        // Mode button outside the Wayland surface's input region.
        if (!geometryValidated)
            return;

        var rectangles = [];
        if (mode === 1)
            rectangles.push({ x: 0, y: 0, width: root.width, height: root.height });
        var controls = registeredControls.slice(0);
        controls.push(btnMode);
        for (var i = 0; i < controls.length; ++i) {
            var control = controls[i];
            if (!control || !control.visible) continue;
            var point = control.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: point.x, y: point.y, width: control.width, height: control.height,
                              shape: control.inputShape || "rect", inset: 2,
                              id: control === btnMode ? "mode" : "" });
        }
        if (editorToolbar.visible) {
            var barPoint = editorToolbar.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: barPoint.x, y: barPoint.y, width: editorToolbar.width, height: editorToolbar.height });
        }
        if (shapeMenu.visible) {
            var shapePoint = shapeMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: shapePoint.x, y: shapePoint.y, width: shapeMenu.width, height: shapeMenu.height });
        }
        if (addMenu.visible) {
            var menuPoint = addMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: menuPoint.x, y: menuPoint.y, width: addMenu.width, height: addMenu.height });
        }
        if (opacityMenu.visible) {
            var opacityPoint = opacityMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: opacityPoint.x, y: opacityPoint.y, width: opacityMenu.width, height: opacityMenu.height });
        }
        if (gamepadMenu.visible) {
            var gamepadPoint = gamepadMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: gamepadPoint.x, y: gamepadPoint.y, width: gamepadMenu.width, height: gamepadMenu.height });
        }
        if (keyboardMenu.visible) {
            var keyboardPoint = keyboardMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: keyboardPoint.x, y: keyboardPoint.y, width: keyboardMenu.width, height: keyboardMenu.height });
        }
        if (modifierMenu.visible) {
            var modifierPoint = modifierMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: modifierPoint.x, y: modifierPoint.y, width: modifierMenu.width, height: modifierMenu.height });
        }
        if (mouseMenu.visible) {
            var mousePoint = mouseMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: mousePoint.x, y: mousePoint.y, width: mouseMenu.width, height: mouseMenu.height });
        }
        if (systemMenu.visible) {
            var systemPoint = systemMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: systemPoint.x, y: systemPoint.y, width: systemMenu.width, height: systemMenu.height });
        }
        if (glyphMenu.visible) {
            var glyphPoint = glyphMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: glyphPoint.x, y: glyphPoint.y, width: glyphMenu.width, height: glyphMenu.height });
        }
        if (systemMenu.visible) {
            var systemPoint = systemMenu.mapToItem(root.contentItem, 0, 0);
            rectangles.push({ x: systemPoint.x, y: systemPoint.y, width: systemMenu.width, height: systemMenu.height });
        }
        overlayInput.setInteractiveRects(rectangles);
    }

    Timer {
        interval: 100
        repeat: true
        running: root.visible
        onTriggered: root.updateInputRegion()
    }

    // In edit mode, empty overlay space is interactive so it can clear selection.
    // This MouseArea sits beneath controls and toolbar items.
    MouseArea {
        anchors.fill: parent
        enabled: root.mode === 1
        z: 1
        onClicked: {
            root.addMenuOpen = false;
            root.shapeMenuOpen = false;
            root.opacityMenuOpen = false;
            root.clearSelection();
        }
    }

    function registerControl(control) {
        if (control.layoutReserved)
            return;
        if (registeredControls.indexOf(control) === -1)
            registeredControls.push(control);
    }

    function unregisterControl(control) {
        var index = registeredControls.indexOf(control);
        if (index !== -1)
            registeredControls.splice(index, 1);
        if (selectedControl === control)
            selectedControl = null;
    }

    function snapGrid(value) {
        return Math.round(value / gridSize) * gridSize;
    }

    // Allow for sub-pixel rounding at the native-resolution grid boundary.
    readonly property real gridBoundaryEpsilon: 0.1 * effectiveUiScale

    function maxGridPosition(totalSize, controlSize) {
        return Math.max(0, Math.floor((totalSize - controlSize + gridBoundaryEpsilon) / gridSize) * gridSize);
    }

    function clampSize(value, minimum, available) {
        var maximum = Math.floor((Math.max(minimum, available) + gridBoundaryEpsilon) / gridSize) * gridSize;
        return Math.max(minimum, Math.min(snapGrid(value), maximum));
    }

    function overlaps(ax, ay, aw, ah, bx, by, bw, bh) {
        return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
    }

    function isAreaFree(control, x, y, width, height, occupiedControls) {
        if (x < 0 || y < reservedTopHeight || x + width > root.width + gridBoundaryEpsilon || y + height > root.height + gridBoundaryEpsilon)
            return false;
        if (control !== btnMode && overlaps(x, y, width, height, btnMode.x, btnMode.y, btnMode.width, btnMode.height))
            return false;
        var occupied = occupiedControls || registeredControls;
        for (var i = 0; i < occupied.length; ++i) {
            var other = occupied[i];
            if (other === control) continue;
            if (overlaps(x, y, width, height, other.x, other.y, other.width, other.height))
                return false;
        }
        return true;
    }

    function findRandomFreePosition(control, occupiedControls) {
        var maxX = maxGridPosition(root.width, control.width);
        var maxY = maxGridPosition(root.height, control.height);
        if (maxX < 0 || maxY < reservedTopHeight) return null;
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

    function placeNewControl(control) {
        var position = findRandomFreePosition(control, registeredControls);
        if (!position) return false;
        control.x = position.x;
        control.y = position.y;
        control.visible = true;
        root.saveControlGeometry(control);
        return true;
    }

    function tryMoveControl(control, requestedX, requestedY) {
        var x = Math.max(0, Math.min(snapGrid(requestedX), maxGridPosition(root.width, control.width)));
        var y = Math.max(reservedTopHeight, Math.min(snapGrid(requestedY), maxGridPosition(root.height, control.height)));
        if (!isAreaFree(control, x, y, control.width, control.height)) return false;
        control.x = x;
        control.y = y;
        return true;
    }

    function tryResizeControl(control, requestedWidth, requestedHeight) {
        var width = clampSize(requestedWidth, gridSize, root.width - control.x);
        var height = clampSize(requestedHeight, gridSize, root.height - control.y);
        if (!isAreaFree(control, control.x, control.y, width, height)) return false;
        control.width = width;
        control.height = height;
        return true;
    }

    function selectControl(control) {
        if (!control || control.layoutReserved) return;
        if (selectedControl) selectedControl.isSelected = false;
        selectedControl = control;
        selectedControl.isSelected = true;
    }

    function clearSelection() {
        if (selectedControl) selectedControl.isSelected = false;
        selectedControl = null;
        hideGuides();
    }

    function tapSystemButton(code) {
        joystick.button(code, 1);
        Qt.callLater(function() { joystick.button(code, 0); });
    }

    function sendSystemShortcut(keyCode) {
        joystick.keyboardKey(42, true); // Left Shift
        joystick.keyboardKey(keyCode, true);
        joystick.keyboardKey(keyCode, false);
        joystick.keyboardKey(42, false);
    }

    function openSteamMenu() {
        tapSystemButton(316); // BTN_MODE / Guide
        systemMenuOpen = false;
    }

    function openQuickAccessMenu() {
        tapSystemButton(314); // BTN_SELECT, best-effort QAM mapping
        systemMenuOpen = false;
    }

    function openSteamKeyboard() {
        joystick.button(316, 1);
        joystick.keyboardKey(45, true); // X
        joystick.keyboardKey(45, false);
        joystick.button(316, 0);
        systemMenuOpen = false;
    }

    function openSteamOverlay() {
        joystick.keyboardKey(42, true); // Left Shift
        joystick.keyboardKey(15, true); // Tab
        joystick.keyboardKey(15, false);
        joystick.keyboardKey(42, false);
        systemMenuOpen = false;
    }

    function setOverlayOpacity(percent) {
        var safePercent = Math.max(10, Math.min(100, Math.round(percent)));
        overlayOpacity = safePercent / 100;
        controlConfig.setValue("overlayOpacity", safePercent);
        btnMode.opacity = overlayOpacity;
        for (var i = 0; i < registeredControls.length; ++i)
            registeredControls[i].opacity = overlayOpacity;
    }

    function setSelectedShape(shape) {
        var control = selectedControl;
        if (!control || control.controlType === "leftStick" || control.controlType === "rightStick" || control.controlType === "touchpad")
            return;
        if (shape !== "rect" && shape !== "circle") return;
        if (shape === "circle" && control.width !== control.height) {
            controlConfig.setValue(control.settingsKey + "_RectW", Math.round(control.width / effectiveUiScale));
            controlConfig.setValue(control.settingsKey + "_RectH", Math.round(control.height / effectiveUiScale));
            var diameter = Math.min(control.width, control.height);
            if (!isAreaFree(control, control.x, control.y, diameter, diameter)) return;
            control.width = diameter;
            control.height = diameter;
        } else if (shape === "rect" && control.displayShape === "circle") {
            var savedWidth = Number(controlConfig.value(control.settingsKey + "_RectW", control.width / effectiveUiScale)) * effectiveUiScale;
            var savedHeight = Number(controlConfig.value(control.settingsKey + "_RectH", control.height / effectiveUiScale)) * effectiveUiScale;
            if (isAreaFree(control, control.x, control.y, savedWidth, savedHeight)) {
                control.width = savedWidth;
                control.height = savedHeight;
            }
        }
        control.displayShape = shape;
        control.inputShape = shape === "circle" ? "ellipse" : "rect";
        controlConfig.setValue(control.settingsKey + "_Shape", shape);
        root.saveControlGeometry(control);
        updateInputRegion();
    }

    function keyboardPartLabel(key) {
        var names = { "Escape": "Esc", "PageUp": "PgUp", "PageDown": "PgDn",
            "LCtrl": "Ctrl", "RCtrl": "Ctrl", "LShift": "Shift", "RShift": "Shift",
            "LAlt": "Alt", "RAlt": "Alt", "LSuper": "Super", "RSuper": "Super",
            "Up": "↑", "Down": "↓", "Left": "←", "Right": "→" };
        return names[key] || key;
    }

    function keyboardLabel(key, modifiers) {
        var parts = (modifiers || []).map(function(item) { return keyboardPartLabel(item); });
        parts.push(keyboardPartLabel(key || "?"));
        return parts.join("\n");
    }

    function controlLabel(entry) {
        if (entry.type === "keyboardKey")
            return keyboardLabel(entry.key, entry.modifiers || []);
        if (entry.action === "leftStick") return "L";
        if (entry.action === "rightStick") return "R";
        if (entry.action === "DPAD_UP") return "↑";
        if (entry.action === "DPAD_DOWN") return "↓";
        if (entry.action === "DPAD_LEFT") return "←";
        if (entry.action === "DPAD_RIGHT") return "→";
        if (entry.action === "dpad") return "D-pad";
        if (entry.action === "MOUSE_LEFT") return "Left Click";
        if (entry.action === "MOUSE_RIGHT") return "Right Click";
        if (entry.action === "mouseMove") return "Touchpad";
        if (entry.action === "quit") return "Exit";
        if (entry.action === "SYSTEM_GUIDE") return "Steam Menu";
        if (entry.action === "SYSTEM_QAM") return "Quick Access";
        if (entry.action === "SYSTEM_KEYBOARD") return "Steam Keyboard";
        if (entry.action === "SYSTEM_OVERLAY") return "Steam Overlay";
        return entry.action.replace(/_/g, "\n");
    }

    function defaultDimensions(entry) {
        if (entry.kind === "joystick") return { width: 150, height: 150 };
        if (entry.kind === "dpad") return { width: 120, height: 120 };
        if (entry.kind === "round" || entry.kind === "keyboard") return { width: 80, height: 80 };
        if (entry.kind === "touchpad") return { width: 240, height: 160 };
        return { width: 160, height: 80 };
    }

    signal keyboardInputRequested(string key, var modifiers, bool pressed)

    onKeyboardInputRequested: {
        var held = modifiers || [];
        if (pressed) {
            for (var i = 0; i < held.length; ++i)
                joystick.keyboardKeyByName(held[i], true);
            joystick.keyboardKeyByName(key, true);
        } else {
            joystick.keyboardKeyByName(key, false);
            for (var i = held.length - 1; i >= 0; --i)
                joystick.keyboardKeyByName(held[i], false);
        }
    }

    function setSelectedKeyboardModifier(modifier, enabled) {
        if (!selectedControl || selectedControl.controlType !== "keyboardKey") return;
        var next = (selectedControl.keyboardModifiers || []).slice(0);
        var index = next.indexOf(modifier);
        if (enabled && index === -1) next.push(modifier);
        else if (!enabled && index !== -1) next.splice(index, 1);
        selectedControl.keyboardModifiers = next;
        controlConfig.setValue(selectedControl.settingsKey + "_Modifiers", next);
        selectedControl.label = keyboardLabel(selectedControl.keyboardKey, next);
    }

    function setSelectedGlyph(symbol) {
        if (!selectedControl) return;
        selectedControl.glyph = symbol || "";
        controlConfig.setValue(selectedControl.settingsKey + "_Glyph", selectedControl.glyph);
        glyphMenuOpen = false;
    }

    function setSelectedTouchpadSensitivity(percent) {
        if (!selectedControl || selectedControl.controlType !== "touchpad") return;
        var safePercent = Math.max(10, Math.min(300, Math.round(percent / 10) * 10));
        selectedControl.sensitivity = safePercent;
        controlConfig.setValue(selectedControl.settingsKey + "_Sensitivity", safePercent);
    }

    function setSelectedJoystickAxisMode(mode) {
        if (!selectedControl || (selectedControl.controlType !== "leftStick" && selectedControl.controlType !== "rightStick")) return;
        if (mode !== "absolute" && mode !== "relative") return;
        selectedControl.axisMode = mode;
        controlConfig.setValue(selectedControl.settingsKey + "_AxisMode", mode);
    }

    function setSelectedJoystickRelativeSensitivity(percent) {
        if (!selectedControl || (selectedControl.controlType !== "leftStick" && selectedControl.controlType !== "rightStick")) return;
        var safePercent = Math.max(10, Math.min(300, Math.round(percent / 10) * 10));
        selectedControl.relativeSensitivity = safePercent;
        controlConfig.setValue(selectedControl.settingsKey + "_RelativeSensitivity", safePercent);
    }

    function setSelectedTouchpadPointerMode(mode) {
        if (!selectedControl || selectedControl.controlType !== "touchpad") return;
        if (mode !== "relative" && mode !== "absolute") return;
        selectedControl.pointerMode = mode;
        controlConfig.setValue(selectedControl.settingsKey + "_PointerMode", mode);
    }

    function setSelectedTouchpadHoldButton(button) {
        if (!selectedControl || selectedControl.controlType !== "touchpad") return;
        if (button !== "none" && button !== "left" && button !== "right") return;
        selectedControl.holdButton = button;
        controlConfig.setValue(selectedControl.settingsKey + "_HoldButton", button);
    }

    function setSelectedTouchpadHoldDuration(milliseconds) {
        if (!selectedControl || selectedControl.controlType !== "touchpad") return;
        var safeMilliseconds = Math.max(250, Math.min(1500, Math.round(milliseconds / 250) * 250));
        selectedControl.holdDurationMs = safeMilliseconds;
        controlConfig.setValue(selectedControl.settingsKey + "_HoldDurationMs", safeMilliseconds);
    }

    function setSelectedJoystickDeadzone(percent) {
        if (!selectedControl
                || (selectedControl.controlType !== "leftStick" && selectedControl.controlType !== "rightStick"))
            return;
        var safePercent = Math.max(0, Math.min(30, Math.round(percent)));
        selectedControl.deadzonePercent = safePercent;
        controlConfig.setValue(selectedControl.settingsKey + "_Deadzone", safePercent);
    }

    function dispatchAction(action, pressed) {
        // Steam's Guide shortcuts must be sent as gamepad buttons on the
        // same virtual device. Separate keyboard events are not seen as a
        // Steam-button chord by the Game Mode shortcut handler.
        if (action === "SYSTEM_GUIDE") { if (pressed) joystick.keyboardChordTap(42, 15); return; }
        // Steam Deck exposes Quick Access as its own BTN_BASE input, not
        // as a Guide+A chord.
        if (action === "SYSTEM_QAM") { if (pressed) joystick.keyboardChordTap3(29, 42, 15); return; }
        if (action === "SYSTEM_KEYBOARD") { if (pressed) joystick.steamChord(307); return; }
        if (action === "SYSTEM_OVERLAY") {
            // This is a tap shortcut, not a held button. Gamescope may take
            // focus as the overlay opens and swallow the touch-release event.
            if (pressed) joystick.keyboardChordTap(42, 15); // Shift + Tab
            return;
        }
        if (action === "quit") {
            if (pressed) Qt.quit();
            return;
        }
        if (action === "MOUSE_LEFT" || action === "MOUSE_RIGHT") {
            joystick.mouseButton(action === "MOUSE_LEFT" ? 272 : 273, pressed ? 1 : 0);
            return;
        }
        if (!pressed) {
            var releaseCode = buttons["btn_" + action];
            if (releaseCode !== undefined) joystick.button(releaseCode, 0);
            return;
        }
        var code = buttons["btn_" + action];
        if (code !== undefined) joystick.button(code, 1);
    }

    function createControl(entry, isNew) {
        var dimensions = defaultDimensions(entry);
        var width = entry.width >= 80 ? entry.width * effectiveUiScale : dimensions.width * effectiveUiScale;
        var height = entry.height >= 80 ? entry.height * effectiveUiScale : dimensions.height * effectiveUiScale;
        if (entry.kind === "joystick" || entry.kind === "dpad" || entry.shape === "circle" || (!entry.shape && entry.kind === "round")) height = width;
        var props = {
            settingsKey: entry.id,
            label: controlLabel(entry),
            x: entry.x >= 0 ? entry.x * effectiveUiScale : 0,
            y: entry.y >= 80 ? entry.y * effectiveUiScale : reservedTopHeight,
            width: width,
            height: height,
            mode: root.mode,
            editorRoot: root,
            controlType: entry.type,
            controlAction: entry.action,
            keyboardKey: entry.key || "",
            keyboardModifiers: entry.modifiers || [],
            glyph: controlConfig.value(entry.id + "_Glyph", ""),
            deadzonePercent: Number(controlConfig.value(entry.id + "_Deadzone", 0)),
            axisMode: String(controlConfig.value(entry.id + "_AxisMode", "absolute")),
            relativeSensitivity: Number(controlConfig.value(entry.id + "_RelativeSensitivity", 100)),
            holdButton: String(controlConfig.value(entry.id + "_HoldButton", "none")),
            holdDurationMs: Number(controlConfig.value(entry.id + "_HoldDurationMs", Number(controlConfig.value(entry.id + "_HoldDuration", 1)) * 1000)),
            pointerMode: String(controlConfig.value(entry.id + "_PointerMode", "relative")),
            sensitivity: Number(controlConfig.value(entry.id + "_Sensitivity", 100)),
            isSelected: false,
            squareSettingsSize: entry.kind === "joystick",
            displayShape: entry.kind === "joystick" ? "circle" : (entry.shape || (entry.kind === "round" ? "circle" : "rect")),
            inputShape: entry.kind === "dpad" ? "dpad" : (entry.kind === "joystick" || entry.shape === "circle" || (!entry.shape && entry.kind === "round") ? "ellipse" : "rect"),
            z: 2,
            opacity: root.overlayOpacity
        };
        var component = entry.kind === "joystick" ? joystickComponent
                     : entry.kind === "dpad" ? dpadComponent
                     : entry.kind === "touchpad" ? touchpadComponent
                     : entry.kind === "round" ? roundButtonComponent : rectangularButtonComponent;
        var control = component.createObject(root, props);
        if (!control) {
            console.error("Could not create control:", entry.id);
            return null;
        }
        control.controlType = entry.type;
        control.controlAction = entry.action;
        control.isSelected = false;
        control.controlSelected.connect(function() { root.selectControl(control); });
        if (entry.kind === "dpad") {
            control.directionsChanged.connect(function(previous, next) {
                for (var p = 0; p < previous.length; ++p) {
                    if (next.indexOf(previous[p]) === -1)
                        root.dispatchAction("DPAD_" + previous[p].toUpperCase(), false);
                }
                for (var n = 0; n < next.length; ++n) {
                    if (previous.indexOf(next[n]) === -1)
                        root.dispatchAction("DPAD_" + next[n].toUpperCase(), true);
                }
            });
        } else if (entry.kind === "keyboard") {
            control.keyboardPressed.connect(function() { root.keyboardInputRequested(control.keyboardKey, control.keyboardModifiers || [], true); });
            control.keyboardReleased.connect(function() { root.keyboardInputRequested(control.keyboardKey, control.keyboardModifiers || [], false); });
        } else if (entry.kind === "touchpad") {
            control.cursorMoved.connect(function(dx, dy) { joystick.moveMouse(dx, dy); });
            control.mouseClickRequested.connect(function(buttonCode) {
                joystick.mouseButton(buttonCode, 1);
                joystick.mouseButton(buttonCode, 0);
            });
            control.mouseButtonChanged.connect(function(buttonCode, pressed) {
                joystick.mouseButton(buttonCode, pressed ? 1 : 0);
            });
            control.absolutePositionChanged.connect(function(x, y, pressed) {
                joystick.moveAbsoluteMouse(x, y, pressed);
            });
        } else if (entry.kind === "joystick") {
            control.joystickMoved.connect(function(dx, dy) {
                if (control.axisMode === "relative") joystick.moveMouse(Math.round(dx * control.relativeSensitivity / 100), Math.round(dy * control.relativeSensitivity / 100));
                else if (entry.action === "leftStick") joystick.moveAxisXY(dx, dy);
                else joystick.moveAxisRXY(dx, dy);
            });
        } else {
            control.buttonPressed.connect(function() { root.dispatchAction(entry.action, true); });
            control.buttonReleased.connect(function() { root.dispatchAction(entry.action, false); });
        }
        if (isNew && geometryValidated && !placeNewControl(control)) {
            controlConfig.removeControl(entry.id);
            control.destroy();
            return null;
        }
        return control;
    }

    function loadControls() {
        var entries = controlConfig.controls();
        for (var i = 0; i < entries.length; ++i)
            createControl(entries[i], false);
        geometryValidationTimer.restart();
    }

    function addControl(typeId) {
        addMenuOpen = false;
        gamepadMenuOpen = false;
        keyboardMenuOpen = false;
        mouseMenuOpen = false;
        systemMenuOpen = false;
        var id = controlConfig.addControl(typeId);
        if (!id) return;
        var entry = controlConfig.control(id);
        var created = createControl(entry, true);
        if (!created) {
            controlConfig.removeControl(id);
            console.warn("No free space for new control:", typeId);
            return;
        }
        selectControl(created);
        savePosition();
    }

    function addKeyboardControl(key) {
        addMenuOpen = false;
        keyboardMenuOpen = false;
        var id = controlConfig.addKeyboardControl(key);
        if (!id) return;
        var entry = controlConfig.control(id);
        var created = createControl(entry, true);
        if (!created) {
            controlConfig.removeControl(id);
            console.warn("No free space for keyboard key:", key);
            return;
        }
        selectControl(created);
        savePosition();
    }

    function removeSelectedControl() {
        if (!selectedControl) return;
        var control = selectedControl;
        var id = control.settingsKey;
        if (control.isSelected) control.isSelected = false;
        selectedControl = null;
        unregisterControl(control);
        controlConfig.removeControl(id);
        control.destroy();
        savePosition();
    }

    function savePosition() {
        controlConfig.setValue("btnMode_X", Math.round(btnMode.x / effectiveUiScale));
        controlConfig.setValue("btnMode_Y", Math.round(btnMode.y / effectiveUiScale));
        for (var i = 0; i < registeredControls.length; ++i) {
            var item = registeredControls[i];
            saveControlGeometry(item);
        }
    }

    function validateControlGeometry() {
        if (geometryValidated || root.width < gridSize || root.height < gridSize) return;
        var defaultModeX = snapGrid((root.width - gridSize) / 2);
        var defaultModeY = Math.max(reservedTopHeight, Math.floor((root.height * 0.15) / gridSize) * gridSize);
        var savedModeX = Number(controlConfig.value("btnMode_X", -1)) * effectiveUiScale;
        var savedModeY = Number(controlConfig.value("btnMode_Y", -1)) * effectiveUiScale;
        var modeX = savedModeX >= 0 ? Math.max(0, Math.min(snapGrid(savedModeX), root.width - gridSize)) : defaultModeX;
        var modeY = savedModeY >= reservedTopHeight
            ? Math.max(reservedTopHeight, Math.min(snapGrid(savedModeY), root.height - gridSize)) : defaultModeY;
        var modeValid = savedModeX === modeX && savedModeY === modeY;
        btnMode.width = gridSize;
        btnMode.height = gridSize;
        btnMode.x = modeX;
        btnMode.y = modeY;

        var accepted = [];
        var changed = !modeValid;
        var firstLayout = Number(controlConfig.value("initialLayoutVersion", 0)) < 1;
        if (firstLayout) {
            for (var r = 0; r < registeredControls.length; ++r) {
                var reset = registeredControls[r];
                reset.width = gridSize;
                reset.height = gridSize;
                var resetPosition = findRandomFreePosition(reset, accepted);
                if (resetPosition) {
                    reset.x = resetPosition.x;
                    reset.y = resetPosition.y;
                    reset.visible = true;
                    accepted.push(reset);
                } else {
                    reset.visible = false;
                }
            }
            controlConfig.setValue("initialLayoutVersion", 1);
            savePosition();
            geometryValidated = true;
            updateInputRegion();
            return;
        }

        for (var i = 0; i < registeredControls.length; ++i) {
            var item = registeredControls[i];
            var entry = controlConfig.control(item.settingsKey);
            var sx = Number(entry.x) * effectiveUiScale, sy = Number(entry.y) * effectiveUiScale;
            var sw = Number(entry.width) * effectiveUiScale, sh = Number(entry.height) * effectiveUiScale;
            var requiresSquare = entry.kind === "joystick" || entry.kind === "dpad"
                || entry.shape === "circle" || (!entry.shape && entry.kind === "round");

            // Normalize geometry saved by older 30px-grid builds onto the current 40px grid.
            var nx = Math.max(0, snapGrid(sx));
            var ny = Math.max(reservedTopHeight, snapGrid(sy));
            nx = Math.min(nx, maxGridPosition(root.width, gridSize));
            ny = Math.min(ny, maxGridPosition(root.height, gridSize));
            var nw = clampSize(sw, gridSize, root.width - nx);
            var nh = clampSize(sh, gridSize, root.height - ny);
            if (requiresSquare) {
                var diameter = clampSize(Math.min(nw, nh), gridSize,
                    Math.min(root.width - nx, root.height - ny));
                nw = diameter;
                nh = diameter;
            }

            var geometryUnchanged = sx === nx && sy === ny && sw === nw && sh === nh;
            if (isAreaFree(item, nx, ny, nw, nh, accepted)) {
                item.x = nx; item.y = ny; item.width = nw; item.height = nh;
                item.visible = true;
                accepted.push(item);
                if (!geometryUnchanged) changed = true;
                continue;
            }

            item.width = nw;
            item.height = nh;
            var newPosition = findRandomFreePosition(item, accepted);
            if (newPosition) {
                item.x = newPosition.x; item.y = newPosition.y; item.visible = true;
                accepted.push(item);
            } else {
                item.visible = false;
            }
            changed = true;
        }
        geometryValidated = true;
        if (changed) savePosition();
        updateInputRegion();
    }

    Timer {
        id: geometryValidationTimer
        interval: 500
        repeat: false
        running: root.visible && !root.geometryValidated
        onTriggered: root.validateControlGeometry()
    }

    onWidthChanged: if (visible && !geometryValidated) geometryValidationTimer.restart()
    onHeightChanged: if (visible && !geometryValidated) geometryValidationTimer.restart()
    onEffectiveUiScaleChanged: {
        if (appliedUiScale <= 0 || Math.abs(effectiveUiScale - appliedUiScale) < 0.0001) return;
        var factor = effectiveUiScale / appliedUiScale;
        if (geometryValidated) {
            btnMode.x *= factor;
            btnMode.y *= factor;
            btnMode.width *= factor;
            btnMode.height *= factor;
        }
        for (var i = 0; i < registeredControls.length; ++i) {
            var control = registeredControls[i];
            control.x *= factor;
            control.y *= factor;
            control.width *= factor;
            control.height *= factor;
            if (control.controlType === "leftStick" || control.controlType === "rightStick")
                control.centerKnob();
        }
        appliedUiScale = effectiveUiScale;
        if (selectedControl) updateGuides(selectedControl);
        updateInputRegion();
    }

    function updateGuides(control) {
        var center = control.mapToItem(root.contentItem, control.width / 2, control.height / 2);
        guideX = center.x;
        guideY = center.y;
        guidesVisible = true;
    }
    function hideGuides() { guidesVisible = false; }

    ButtonCodes { id: buttons }

    Rectangle {
        visible: root.guidesVisible
        x: root.guideX - root.s(1); y: 0; width: root.s(2); height: root.height
        color: "#35c96f"; opacity: 0.9; z: 1000
    }
    Rectangle {
        visible: root.guidesVisible
        x: 0; y: root.guideY - root.s(1); width: root.width; height: root.s(2)
        color: "#35c96f"; opacity: 0.9; z: 1000
    }

    RectangularGamepadButton {
        id: btnMode
        objectName: "modeButton"
        layoutReserved: true
        x: Number(controlConfig.value("btnMode_X", -1)) >= 0 ? Number(controlConfig.value("btnMode_X", -1)) * root.effectiveUiScale : Math.round((root.width - width) / (2 * root.gridSize)) * root.gridSize
        y: Number(controlConfig.value("btnMode_Y", -1)) >= 80 ? Number(controlConfig.value("btnMode_Y", -1)) * root.effectiveUiScale : Math.max(root.reservedTopHeight, Math.floor((root.height * 0.15) / root.gridSize) * root.gridSize)
        width: root.gridSize; height: root.gridSize
        label: "Mode"
        mode: root.mode
        editorRoot: root
        editClickEnabled: true
        opacity: root.overlayOpacity
        z: 2
        onButtonReleased: {
            if (root.mode === 0) {
                root.mode = 1;
            } else {
                root.addMenuOpen = false;
                root.shapeMenuOpen = false;
                root.savePosition();
                root.mode = 0;
                if (root.selectedControl) root.selectedControl.isSelected = false;
                root.selectedControl = null;
            }
        }
    }

    Rectangle {
        id: editorToolbar
        visible: root.mode === 1
        x: root.s(0); y: root.s(0); width: root.width; height: root.reservedTopHeight
        color: "#20242b"
        border.color: "#35c96f"
        z: 2000

        Button {

            padding: root.s(4)
            id: addButton
            x: root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Add element"
            font.pointSize: 10
            onClicked: {
                root.shapeMenuOpen = false;
                root.opacityMenuOpen = false;
                root.shapeMenuOpen = false;
                root.modifierMenuOpen = false;
                root.glyphMenuOpen = false;
                root.gamepadMenuOpen = false;
                root.keyboardMenuOpen = false;
                root.mouseMenuOpen = false;
                root.addMenuOpen = !root.addMenuOpen;
            }
        }
        Button {
            id: removeButton
            padding: root.s(4)
            x: addButton.x + addButton.width + root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Remove element"
            font.pointSize: 10
            enabled: root.selectedControl !== null
            onClicked: root.removeSelectedControl()
        }
        Button {
            id: shapeButton
            padding: root.s(4)
            x: removeButton.x + removeButton.width + root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Shape"
            font.pointSize: 10
            enabled: root.selectedControl !== null
                && root.selectedControl.controlType !== "touchpad"
                && root.selectedControl.controlType !== "leftStick"
                && root.selectedControl.controlType !== "rightStick"
                && root.selectedControl.controlType !== "dpad"
            onClicked: {
                root.addMenuOpen = false;
                root.opacityMenuOpen = false;
                root.shapeMenuOpen = !root.shapeMenuOpen;
            }
        }
        Button {
            id: opacityButton
            padding: root.s(4)
            x: shapeButton.x + shapeButton.width + root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Opacity: " + Math.round(root.overlayOpacity * 100) + "%"
            font.pointSize: 10
            onClicked: {
                root.addMenuOpen = false;
                root.shapeMenuOpen = false;
                root.opacityMenuOpen = !root.opacityMenuOpen;
            }
        }
        Button {
            id: glyphButton
            padding: root.s(4)
            x: opacityButton.x + opacityButton.width + root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Glyph"
            font.pointSize: 10
            enabled: root.selectedControl !== null
                && root.selectedControl.controlType !== "leftStick"
                && root.selectedControl.controlType !== "rightStick"
                && root.selectedControl.controlType !== "touchpad"
                && root.selectedControl.controlType !== "dpad"
            onClicked: {
                root.addMenuOpen = false;
                root.modifierMenuOpen = false;
                root.glyphMenuOpen = !root.glyphMenuOpen;
            }
        }
        Button {
            id: modifiersButton
            padding: root.s(4)
            x: glyphButton.x + glyphButton.width + root.s(8); y: root.s(3); width: implicitWidth; height: root.reservedTopHeight - root.s(6)
            text: "Modifiers"
            font.pointSize: 10
            enabled: root.selectedControl !== null && root.selectedControl.controlType === "keyboardKey"
            onClicked: {
                root.addMenuOpen = false;
                root.gamepadMenuOpen = false;
                root.keyboardMenuOpen = false;
                root.modifierMenuOpen = !root.modifierMenuOpen;
            }
        }
        ComboBox {
            id: controlModeBox
            visible: root.selectedControl
                && (root.selectedControl.controlType === "leftStick" || root.selectedControl.controlType === "rightStick"
                    || root.selectedControl.controlType === "touchpad")
            anchors.right: holdDurationBox.visible ? holdDurationBox.left : holdButtonBox.visible ? holdButtonBox.left : parent.right
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(112)
            model: root.selectedControl && root.selectedControl.controlType === "touchpad"
                ? ["Relative", "Absolute"] : ["Absolute", "Relative"]
            currentIndex: !root.selectedControl ? 0
                : root.selectedControl.controlType === "touchpad"
                    ? (root.selectedControl.pointerMode === "absolute" ? 1 : 0)
                    : (root.selectedControl.axisMode === "relative" ? 1 : 0)
            onActivated: {
                if (!root.selectedControl) return;
                if (root.selectedControl.controlType === "touchpad")
                    root.setSelectedTouchpadPointerMode(currentIndex === 1 ? "absolute" : "relative");
                else
                    root.setSelectedJoystickAxisMode(currentIndex === 1 ? "relative" : "absolute");
            }
        }
        ComboBox {
            id: holdButtonBox
            visible: root.selectedControl && root.selectedControl.controlType === "touchpad"
            anchors.right: parent.right
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(100)
            model: ["Hold off", "Hold L", "Hold R"]
            currentIndex: !root.selectedControl ? 0
                : (root.selectedControl.holdButton === "left" ? 1 : root.selectedControl.holdButton === "right" ? 2 : 0)
            onActivated: root.setSelectedTouchpadHoldButton(currentIndex === 1 ? "left" : currentIndex === 2 ? "right" : "none")
        }
        ComboBox {
            id: holdDurationBox
            visible: root.selectedControl && root.selectedControl.controlType === "touchpad"
            anchors.right: holdButtonBox.left
            anchors.rightMargin: root.s(6)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(82)
            model: ["250 ms", "500 ms", "750 ms", "1000 ms", "1250 ms", "1500 ms"]
            currentIndex: root.selectedControl
                ? Math.max(0, Math.min(5, Math.round(root.selectedControl.holdDurationMs / 250) - 1)) : 0
            onActivated: root.setSelectedTouchpadHoldDuration((currentIndex + 1) * 250)
        }
        Text {
            id: sensitivityLabel
            visible: root.selectedControl && root.selectedControl.controlType === "touchpad"
                && root.selectedControl.pointerMode === "relative"
            anchors.right: sensitivitySlider.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            text: "Sensitivity: " + (root.selectedControl ? root.selectedControl.sensitivity : 100) + "%"
            color: "#d8dee9"
            font.pixelSize: root.s(13)
        }
        Slider {
            id: sensitivitySlider
            visible: sensitivityLabel.visible
            anchors.right: controlModeBox.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(130)
            from: 10
            to: 300
            stepSize: 10
            value: root.selectedControl ? root.selectedControl.sensitivity : 100
            onMoved: root.setSelectedTouchpadSensitivity(value)
        }
        Text {
            id: deadzoneLabel
            visible: root.selectedControl
                && (root.selectedControl.controlType === "leftStick" || root.selectedControl.controlType === "rightStick")
                && root.selectedControl.axisMode === "absolute"
            anchors.right: deadzoneSlider.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            text: "Deadzone: " + (root.selectedControl ? root.selectedControl.deadzonePercent : 0) + "%"
            color: "#d8dee9"
            font.pixelSize: root.s(13)
        }
        Slider {
            id: deadzoneSlider
            visible: deadzoneLabel.visible
            anchors.right: controlModeBox.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(110)
            from: 0
            to: 30
            stepSize: 1
            value: root.selectedControl ? root.selectedControl.deadzonePercent : 0
            onMoved: root.setSelectedJoystickDeadzone(value)
        }
        Text {
            id: relativeSensitivityLabel
            visible: root.selectedControl
                && (root.selectedControl.controlType === "leftStick" || root.selectedControl.controlType === "rightStick")
                && root.selectedControl.axisMode === "relative"
            anchors.right: relativeSensitivitySlider.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            text: "Sensitivity: " + (root.selectedControl ? root.selectedControl.relativeSensitivity : 100) + "%"
            color: "#d8dee9"
            font.pixelSize: root.s(13)
        }
        Slider {
            id: relativeSensitivitySlider
            visible: relativeSensitivityLabel.visible
            anchors.right: controlModeBox.left
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            width: root.s(110)
            from: 10
            to: 300
            stepSize: 10
            value: root.selectedControl ? root.selectedControl.relativeSensitivity : 100
            onMoved: root.setSelectedJoystickRelativeSensitivity(value)
        }
        Text {
            anchors.left: modifiersButton.right
            anchors.leftMargin: root.s(12)
            anchors.right: controlModeBox.visible
                ? (sensitivityLabel.visible ? sensitivityLabel.left : deadzoneLabel.visible ? deadzoneLabel.left
                    : relativeSensitivityLabel.visible ? relativeSensitivityLabel.left : controlModeBox.left)
                : parent.right
            anchors.rightMargin: root.s(8)
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedControl ? "Selected: " + root.selectedControl.label : "Select a control to remove"
            color: "#d8dee9"
            font.pixelSize: root.s(13)
        }
    }

    Rectangle {
        id: opacityMenu
        visible: root.mode === 1 && root.opacityMenuOpen
        x: root.s(370); y: root.reservedTopHeight
        width: root.s(250); height: root.s(76)
        color: "#20242b"
        border.color: "#35c96f"
        z: 2200

        Column {
            anchors.fill: parent
            anchors.margins: root.s(10)
            spacing: root.s(4)
            Text {
                text: "Overlay visibility (10–100%)"
                color: "#d8dee9"
                font.pixelSize: root.s(12)
            }
            Slider {
                width: parent.width
                from: 10
                to: 100
                stepSize: 5
                value: root.overlayOpacity * 100
                onValueChanged: {
                    if (pressed)
                        root.setOverlayOpacity(value);
                }
            }
        }
    }

    Rectangle {
        id: shapeMenu
        visible: root.mode === 1 && root.shapeMenuOpen
        x: root.s(268); y: root.reservedTopHeight
        width: root.s(150); height: root.s(86)
        color: "#20242b"
        border.color: "#35c96f"
        z: 2200

        Column {
            anchors.fill: parent
            anchors.margins: root.s(6)
            spacing: root.s(4)
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(34)
                text: "Circular"
                font.pointSize: 10
                onClicked: {
                    root.setSelectedShape("circle");
                    root.shapeMenuOpen = false;
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(34)
                text: "Square"
                font.pointSize: 10
                onClicked: {
                    root.setSelectedShape("rect");
                    root.shapeMenuOpen = false;
                }
            }
        }
    }

    Rectangle {
        id: addMenu
        visible: root.mode === 1 && root.addMenuOpen
        x: root.s(8); y: root.reservedTopHeight
        width: root.s(210); height: root.s(154)
        color: "#20242b"
        border.color: "#35c96f"
        z: 2100
        clip: true

        Column {
            anchors.fill: parent
            anchors.margins: root.s(6)
            spacing: root.s(4)
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(32)
                text: "Gamepad  ›"
                font.pointSize: 10
                onClicked: {
                    root.keyboardMenuOpen = false;
                    root.mouseMenuOpen = false;
                    root.gamepadMenuOpen = !root.gamepadMenuOpen;
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(32)
                text: "Keyboard  ›"
                font.pointSize: 10
                onClicked: {
                    root.gamepadMenuOpen = false;
                    root.mouseMenuOpen = false;
                    root.keyboardMenuOpen = !root.keyboardMenuOpen;
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(32)
                text: "Mouse  ›"
                font.pointSize: 10
                onClicked: {
                    root.gamepadMenuOpen = false;
                    root.keyboardMenuOpen = false;
                    root.mouseMenuOpen = !root.mouseMenuOpen;
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(32)
                text: "System  ›"
                font.pointSize: 10
                onClicked: {
                    root.gamepadMenuOpen = false;
                    root.keyboardMenuOpen = false;
                    root.mouseMenuOpen = false;
                    root.systemMenuOpen = !root.systemMenuOpen;
                }
            }
        }
    }

    Rectangle {
        id: systemMenu
        visible: root.mode === 1 && root.systemMenuOpen && root.addMenuOpen
        x: root.s(222)
        y: root.reservedTopHeight
        width: root.s(250)
        height: Math.min(root.s(180), systemColumn.implicitHeight + root.s(12))
        color: "#20242b"
        border.color: "#35c96f"
        z: 2104
        clip: true
        Column {
            id: systemColumn
            anchors.fill: parent
            anchors.margins: root.s(6)
            spacing: root.s(2)
            Repeater {
                model: controlConfig.availableSystemTypes()
                delegate: Button {
                    width: systemColumn.width
                    height: root.s(34)
                    text: modelData.label
                    font.pointSize: 10
                    onClicked: root.addControl(modelData.id)
                }
            }
        }
    }
    Rectangle {
        id: mouseMenu
        visible: root.mode === 1 && root.mouseMenuOpen
        x: root.s(222); y: root.reservedTopHeight
        width: root.s(230); height: Math.min(root.s(180), mouseColumn.implicitHeight + root.s(12))
        color: "#20242b"
        border.color: "#35c96f"
        z: 2103
        clip: true
        Column {
            id: mouseColumn
            anchors.fill: parent
            anchors.margins: root.s(6)
            spacing: root.s(2)
            Repeater {
                model: controlConfig.availableMouseTypes()
                delegate: Button {
                    width: mouseColumn.width
                    height: root.s(34)
                    text: modelData.label
                    font.pointSize: 10
                    onClicked: root.addControl(modelData.id)
                }
            }
        }
    }

    Rectangle {
        id: gamepadMenu
        visible: root.mode === 1 && root.gamepadMenuOpen
        x: root.s(222); y: root.reservedTopHeight
        width: root.s(230); height: Math.min(root.s(420), gamepadColumn.implicitHeight + root.s(12))
        color: "#20242b"
        border.color: "#35c96f"
        z: 2101
        clip: true
        Flickable {
            anchors.fill: parent
            anchors.margins: root.s(6)
            contentWidth: width
            contentHeight: gamepadColumn.implicitHeight
            clip: true
            Column {
                id: gamepadColumn
                width: parent.width
                spacing: root.s(2)
                Repeater {
                    model: controlConfig.availableTypes()
                    delegate: Button {
                        width: gamepadColumn.width
                        height: root.s(34)
                        text: modelData.label
                        font.pointSize: 10
                        onClicked: root.addControl(modelData.id)
                    }
                }
            }
        }
    }

    Rectangle {
        id: keyboardMenu
        visible: root.mode === 1 && root.keyboardMenuOpen
        x: root.s(222); y: root.reservedTopHeight
        width: root.s(230); height: Math.min(root.s(420), keyboardColumn.implicitHeight + root.s(12))
        color: "#20242b"
        border.color: "#35c96f"
        z: 2102
        clip: true
        Flickable {
            anchors.fill: parent
            anchors.margins: root.s(6)
            contentWidth: width
            contentHeight: keyboardColumn.implicitHeight
            clip: true
            Column {
                id: keyboardColumn
                width: parent.width
                spacing: root.s(2)
                Repeater {
                    model: root.keyboardChoices
                    delegate: Button {
                        width: keyboardColumn.width
                        height: root.s(32)
                        text: modelData
                        font.pointSize: 10
                        onClicked: root.addKeyboardControl(modelData)
                    }
                }
            }
        }
    }

    Rectangle {
        id: glyphMenu
        visible: root.mode === 1 && root.glyphMenuOpen
        x: root.s(584); y: root.reservedTopHeight
        width: root.s(280); height: root.s(250)
        color: "#20242b"
        border.color: "#35c96f"
        z: 2202
        Column {
            anchors.fill: parent
            anchors.margins: root.s(8)
            spacing: root.s(6)
            Text { text: "Choose display glyph"; color: "#d8dee9"; font.pixelSize: root.s(12) }
            GridView {
                id: glyphGrid
                width: parent.width
                height: root.s(180)
                cellWidth: root.s(88)
                cellHeight: root.s(48)
                clip: true
                model: root.glyphChoices
                delegate: Button {
                    width: root.s(84); height: root.s(44)
                    onClicked: root.setSelectedGlyph(modelData.symbol)
                    contentItem: Row {
                        spacing: root.s(4)
                        anchors.centerIn: parent
                        Text {
                            text: modelData.preview || (modelData.symbol.startsWith("badge:")
                                  ? modelData.symbol.substring(6)
                                  : modelData.symbol.startsWith("icon:") ? "◇" : modelData.symbol)
                            color: "#35c96f"
                            font.bold: true
                            font.pixelSize: root.s(19)
                            verticalAlignment: Text.AlignVCenter
                        }
                        Text {
                            text: modelData.name.replace(" (compact)", "")
                            color: "#e5e7eb"
                            font.pixelSize: root.s(9)
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                            width: root.s(48)
                        }
                    }
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(30)
                text: "Use text label"
                font.pointSize: 10
                onClicked: root.setSelectedGlyph("")
            }
        }
    }

    Rectangle {
        id: modifierMenu
        visible: root.mode === 1 && root.modifierMenuOpen
        x: root.s(668); y: root.reservedTopHeight
        width: root.s(190); height: root.s(310)
        color: "#20242b"
        border.color: "#35c96f"
        z: 2201
        Column {
            anchors.fill: parent
            anchors.margins: root.s(6)
            spacing: root.s(3)
            Text {
                text: "Held modifiers"
                color: "#d8dee9"
                font.pixelSize: root.s(12)
            }
            Repeater {
                model: root.modifierChoices
                delegate: Button {
                    width: parent.width
                    height: root.s(30)
                    text: modelData.label
                    checkable: true
                    checked: root.selectedControl
                        ? (root.selectedControl.keyboardModifiers || []).indexOf(modelData.id) !== -1
                        : false
                    onToggled: root.setSelectedKeyboardModifier(modelData.id, checked)
                }
            }
            Button {
                padding: root.s(4)
                width: parent.width
                height: root.s(30)
                text: "Done"
                font.pointSize: 10
                onClicked: root.modifierMenuOpen = false
            }
        }
    }

    Component {
        id: dpadComponent
        DPad {
            mode: root.mode
            editorRoot: root
        }
    }
    Component {
        id: joystickComponent
        Joystick {
            mode: root.mode
            editorRoot: root
        }
    }
    Component {
        id: roundButtonComponent
        RoundGamepadButton {
            mode: root.mode
            editorRoot: root
        }
    }
    Component {
        id: rectangularButtonComponent
        RectangularGamepadButton {
            mode: root.mode
            editorRoot: root
        }
    }
    Component {
        id: touchpadComponent
        Touchpad {
            mode: root.mode
            editorRoot: root
        }
    }

    Component.onCompleted: {
        loadControls();
        appliedUiScale = effectiveUiScale;
    }
}
