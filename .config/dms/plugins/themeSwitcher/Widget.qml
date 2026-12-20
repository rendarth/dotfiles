import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    popoutWidth: 460
    popoutHeight: 520

    property bool showLabel: pluginData.showLabel !== undefined ? pluginData.showLabel : true
    property bool showBuiltIn: pluginData.showBuiltIn !== undefined ? pluginData.showBuiltIn : true
    property bool closeOnSelect: pluginData.closeOnSelect !== undefined ? pluginData.closeOnSelect : false

    property bool overlayOpen: false
    property int selectedIndex: 0
    property int previewRevision: 0
    property string searchQuery: ""
    property string activeCategory: "all" // "all", "custom", "builtin"
    property var customThemes: []
    property bool isScanning: false

    readonly property var stockThemeList: [
        { id: "dynamic", name: "Dynamic (Wallpaper)", category: "builtin", isDynamic: true },
        { id: "blue", name: "Blue", category: "builtin" },
        { id: "purple", name: "Purple", category: "builtin" },
        { id: "green", name: "Green", category: "builtin" },
        { id: "orange", name: "Orange", category: "builtin" },
        { id: "red", name: "Red", category: "builtin" },
        { id: "cyan", name: "Cyan", category: "builtin" },
        { id: "pink", name: "Pink", category: "builtin" },
        { id: "amber", name: "Amber", category: "builtin" },
        { id: "coral", name: "Coral", category: "builtin" }
    ]

    readonly property string activeThemeLabel: {
        if (Theme.currentTheme === "custom") {
            if (Theme.currentThemeLabel && Theme.currentThemeLabel.length > 0)
                return Theme.currentThemeLabel;
            if (typeof SettingsData !== "undefined" && SettingsData.customThemeFile) {
                const parts = SettingsData.customThemeFile.split("/");
                return parts.length >= 2 ? parts[parts.length - 2] : "Custom";
            }
            return "Custom";
        }
        if (Theme.currentTheme === "dynamic")
            return "Dynamic";
        const name = Theme.currentTheme || "Theme";
        return name.charAt(0).toUpperCase() + name.slice(1);
    }

    readonly property var filteredThemes: {
        const q = (searchQuery || "").trim().toLowerCase();
        const result = [];

        if (activeCategory === "all" || activeCategory === "custom") {
            for (let i = 0; i < customThemes.length; i++) {
                const t = customThemes[i];
                if (!q || t.name.toLowerCase().includes(q) || t.id.toLowerCase().includes(q) || (t.author && t.author.toLowerCase().includes(q))) {
                    result.push(t);
                }
            }
        }

        if (showBuiltIn && (activeCategory === "all" || activeCategory === "builtin")) {
            for (let j = 0; j < stockThemeList.length; j++) {
                const s = stockThemeList[j];
                if (!q || s.name.toLowerCase().includes(q) || s.id.toLowerCase().includes(q)) {
                    const colors = s.isDynamic ? {
                        surface: Theme.surface.toString(),
                        surfaceContainer: Theme.surfaceContainer.toString(),
                        primary: Theme.primary.toString(),
                        secondary: Theme.secondary.toString(),
                        surfaceText: Theme.surfaceText.toString()
                    } : Theme.getThemeColors(s.id);
                    result.push({
                        id: s.id,
                        name: s.name,
                        category: "builtin",
                        isCustom: false,
                        isDynamic: !!s.isDynamic,
                        author: "DMS",
                        themeFile: "",
                        previewDark: "",
                        previewLight: "",
                        palette: colors || {}
                    });
                }
            }
        }

        return result;
    }

    function isThemeActive(item) {
        if (item.isCustom) {
            return Theme.currentTheme === "custom"
                && typeof SettingsData !== "undefined"
                && SettingsData.customThemeFile === item.themeFile;
        }
        return Theme.currentTheme === item.id;
    }

    function applyTheme(item) {
        if (item.isCustom && item.themeFile) {
            if (typeof SettingsData !== "undefined") {
                SettingsData.set("customThemeFile", item.themeFile);
            }
            Theme.switchTheme("custom", true, true);
        } else {
            Theme.switchTheme(item.id, true, true);
        }
        if (closeOnSelect && typeof root.closePopout === "function") {
            root.closePopout();
        }
    }

    function scanCustomThemes() {
        if (scanProcess.running)
            return;
        isScanning = true;
        scanProcess.running = true;
    }

    Component.onCompleted: {
        scanCustomThemes();
    }

    Process {
        id: scanProcess
        command: [
            "python3", "-c",
            "import json, os, glob\n" +
            "base = os.path.expanduser('~/.config/dms/themes')\n" +
            "out = []\n" +
            "if os.path.isdir(base):\n" +
            "    for entry in sorted(os.listdir(base)):\n" +
            "        d = os.path.join(base, entry)\n" +
            "        tf = os.path.join(d, 'theme.json')\n" +
            "        if not os.path.isfile(tf):\n" +
            "            continue\n" +
            "        try:\n" +
            "            with open(tf, 'r', encoding='utf-8') as f:\n" +
            "                data = json.load(f)\n" +
            "        except Exception:\n" +
            "            continue\n" +
            "        def find_prev(names):\n" +
            "            for n in names:\n" +
            "                p = os.path.join(d, n)\n" +
            "                if os.path.isfile(p):\n" +
            "                    return 'file://' + p\n" +
            "            bg_dir = os.path.join(d, 'backgrounds')\n" +
            "            if os.path.isdir(bg_dir):\n" +
            "                for fn in sorted(os.listdir(bg_dir)):\n" +
            "                    if fn.lower().endswith(('.png', '.jpg', '.jpeg', '.webp', '.gif', '.svg')):\n" +
            "                        return 'file://' + os.path.join(bg_dir, fn)\n" +
            "            return ''\n" +
            "        pdark = find_prev(['preview-dark.svg', 'preview-dark.png', 'preview-dark.jpg', 'preview-dark.webp', 'preview.png', 'preview.jpg', 'preview.webp', 'preview.svg'])\n" +
            "        plight = find_prev(['preview-light.svg', 'preview-light.png', 'preview-light.jpg', 'preview-light.webp', 'preview.png', 'preview.jpg', 'preview.webp', 'preview.svg'])\n" +
            "        dark = data.get('dark') if isinstance(data.get('dark'), dict) else data\n" +
            "        light = data.get('light') if isinstance(data.get('light'), dict) else dark\n" +
            "        def pal(src, is_light):\n" +
            "            return {\n" +
            "                'background': src.get('background', src.get('surface', '#eff1f5' if is_light else '#181825')),\n" +
            "                'surface': src.get('surface', '#eff1f5' if is_light else '#1e1e2e'),\n" +
            "                'surfaceContainer': src.get('surfaceContainer', src.get('surfaceVariant', '#e6e9ef' if is_light else '#24273a')),\n" +
            "                'surfaceContainerHigh': src.get('surfaceContainerHigh', src.get('surfaceVariant', '#dce0e8' if is_light else '#313244')),\n" +
            "                'surfaceContainerHighest': src.get('surfaceContainerHighest', '#ccd0da' if is_light else '#45475a'),\n" +
            "                'primary': src.get('primary', '#1e66f5' if is_light else '#89b4fa'),\n" +
            "                'primaryText': src.get('primaryText', '#ffffff' if is_light else '#11111b'),\n" +
            "                'secondary': src.get('secondary', src.get('primaryContainer', '#8839ef' if is_light else '#cba6f7')),\n" +
            "                'surfaceText': src.get('surfaceText', '#4c4f69' if is_light else '#cdd6f4'),\n" +
            "                'surfaceVariantText': src.get('surfaceVariantText', '#6c6f85' if is_light else '#a6adc8'),\n" +
            "                'outline': src.get('outline', src.get('primary', '#89b4fa')),\n" +
            "                'error': src.get('error', '#d20f39' if is_light else '#f38ba8'),\n" +
            "                'warning': src.get('warning', '#df8e1d' if is_light else '#f9e2af'),\n" +
            "                'info': src.get('info', src.get('primary', '#89b4fa'))\n" +
            "            }\n" +
            "        out.append({\n" +
            "            'id': str(data.get('id') or entry),\n" +
            "            'name': str(data.get('name') or entry),\n" +
            "            'author': str(data.get('author') or ''),\n" +
            "            'category': 'custom',\n" +
            "            'isCustom': True,\n" +
            "            'isDynamic': False,\n" +
            "            'themeFile': tf,\n" +
            "            'previewDark': pdark,\n" +
            "            'previewLight': plight,\n" +
            "            'dark': pal(dark, False),\n" +
            "            'light': pal(light, True)\n" +
            "        })\n" +
            "print(json.dumps(out))"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                root.isScanning = false;
                try {
                    const parsed = JSON.parse(this.text.trim() || "[]");
                    if (Array.isArray(parsed)) {
                        root.customThemes = parsed;
                    }
                } catch (e) {
                    console.warn("themeSwitcher: failed to parse custom themes:", e);
                }
            }
        }
        onExited: {
            root.isScanning = false;
        }
    }

    function openOverlay() {
        searchQuery = "";
        activeCategory = "all";
        let activeIdx = 0;
        for (let i = 0; i < filteredThemes.length; i++) {
            if (isThemeActive(filteredThemes[i])) {
                activeIdx = i;
                break;
            }
        }
        selectedIndex = activeIdx;
        overlayOpen = true;
    }

    function closeOverlay() {
        overlayOpen = false;
    }

    function toggleOverlay() {
        if (overlayOpen)
            closeOverlay();
        else
            openOverlay();
    }

    function capturePreview() {
        let targetDir = "";
        let targetFile = "preview.png";

        if (Theme.currentTheme === "custom" && typeof SettingsData !== "undefined" && SettingsData.customThemeFile) {
            const idx = SettingsData.customThemeFile.lastIndexOf("/");
            if (idx > 0) {
                targetDir = SettingsData.customThemeFile.slice(0, idx);
            }
        } else if (Theme.currentTheme) {
            targetDir = Quickshell.env("HOME") + "/.cache/dms/theme-switcher/previews";
            targetFile = Theme.currentTheme + ".png";
        }

        if (!targetDir)
            return;

        captureProcess.targetDir = targetDir;
        captureProcess.targetFile = targetFile;
        closeOverlay();
        if (typeof root.closePopout === "function")
            root.closePopout();
        captureDelayTimer.restart();
    }

    Timer {
        id: captureDelayTimer
        interval: 300
        repeat: false
        onTriggered: {
            captureProcess.command = [
                "sh", "-c",
                "mkdir -p \"$1\" && dms screenshot full --no-clipboard -d \"$1\" --filename \"$2\"",
                "_", captureProcess.targetDir, captureProcess.targetFile
            ];
            captureProcess.running = true;
        }
    }

    Process {
        id: captureProcess
        property string targetDir: ""
        property string targetFile: "preview.png"
        onExited: (exitCode) => {
            if (exitCode === 0) {
                root.previewRevision += 1;
                root.scanCustomThemes();
            }
        }
    }

    IpcHandler {
        target: "themeSwitcher"

        function toggle(): string {
            root.toggleOverlay();
            return root.overlayOpen ? "opened" : "closed";
        }

        function open(): string {
            root.openOverlay();
            return "opened";
        }

        function close(): string {
            root.closeOverlay();
            return "closed";
        }

        function refresh(): string {
            root.scanCustomThemes();
            return "refreshing";
        }

        function capture(): string {
            root.capturePreview();
            return "capturing";
        }
    }

    PanelWindow {
        id: pickerOverlay
        visible: root.overlayOpen
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.overlayOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "dms-theme-switcher"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        // Subtle scrim so the live wallpaper shows through — click outside to close
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.35)

            MouseArea {
                anchors.fill: parent
                onClicked: root.closeOverlay()
            }
        }

        // Keyboard controller
        FocusScope {
            id: overlayFocus
            anchors.fill: parent
            focus: root.overlayOpen

            onVisibleChanged: {
                if (visible) forceActiveFocus();
            }

            Keys.onPressed: event => {
                const count = root.filteredThemes.length;
                if (event.key === Qt.Key_Escape) {
                    if (root.searchQuery.length > 0) {
                        root.searchQuery = "";
                        root.selectedIndex = 0;
                    } else {
                        root.closeOverlay();
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                    if (count > 0) {
                        root.selectedIndex = (root.selectedIndex - 1 + count) % count;
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                    if (count > 0) {
                        root.selectedIndex = (root.selectedIndex + 1) % count;
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (count > 0 && root.selectedIndex >= 0 && root.selectedIndex < count) {
                        root.applyTheme(root.filteredThemes[root.selectedIndex]);
                        root.closeOverlay();
                    }
                    event.accepted = true;
                } else if (event.key === Qt.Key_S && (event.modifiers & Qt.ControlModifier)) {
                    root.capturePreview();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Backspace) {
                    if (root.searchQuery.length > 0) {
                        root.searchQuery = root.searchQuery.slice(0, -1);
                        root.selectedIndex = 0;
                    }
                    event.accepted = true;
                } else if ((event.text && event.text.length === 1 && !event.modifiers) || (event.modifiers === Qt.ShiftModifier && event.text.length === 1)) {
                    const ch = event.text;
                    if (ch >= " " && ch <= "~") {
                        root.searchQuery += ch;
                        root.selectedIndex = 0;
                        event.accepted = true;
                    }
                }
            }

            // Minimal floating search pill (only visible while typing to filter)
            Rectangle {
                visible: root.searchQuery.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: fanStage.top
                anchors.bottomMargin: Theme.spacingM
                implicitWidth: Math.max(220, filterText.implicitWidth + Theme.spacingL * 2)
                height: 36
                radius: 18
                color: Qt.rgba(0, 0, 0, 0.72)
                border.width: 1
                border.color: Theme.primary

                RowLayout {
                    anchors.centerIn: parent
                    spacing: Theme.spacingXS
                    DIcon {
                        name: "search"
                        size: Theme.iconSizeSmall
                        color: Theme.primary
                    }
                    StyledText {
                        id: filterText
                        text: root.searchQuery
                        color: Theme.surfaceText
                        font.pixelSize: Theme.fontSizeMedium
                    }
                }
            }

            // Overlapping CoverFlow fan stage
            Item {
                id: fanStage
                anchors.centerIn: parent
                width: parent.width
                readonly property real heroWidth: Math.min(parent.width * 0.50, 920)
                readonly property real heroHeight: Math.round(heroWidth * 9 / 16)
                height: heroHeight

                WheelHandler {
                    onWheel: event => {
                        const count = root.filteredThemes.length;
                        if (count <= 0) return;
                        if (event.angleDelta.y > 0 || event.angleDelta.x > 0) {
                            root.selectedIndex = (root.selectedIndex - 1 + count) % count;
                        } else if (event.angleDelta.y < 0 || event.angleDelta.x < 0) {
                            root.selectedIndex = (root.selectedIndex + 1) % count;
                        }
                    }
                }

                Repeater {
                    model: root.filteredThemes

                    delegate: Item {
                        id: fanCard
                        required property var modelData
                        required property int index

                        readonly property int count: root.filteredThemes.length
                        readonly property int rawOffset: index - root.selectedIndex
                        readonly property int offset: {
                            if (count <= 1) return 0;
                            let d = rawOffset;
                            const half = Math.floor(count / 2);
                            if (d > half) d -= count;
                            if (d < -half) d += count;
                            return d;
                        }
                        readonly property int absOffset: Math.abs(offset)
                        readonly property bool isCenter: offset === 0
                        readonly property bool active: root.isThemeActive(modelData)
                        readonly property var pal: modelData.isCustom
                            ? (Theme.isLightMode ? modelData.light : modelData.dark)
                            : (modelData.palette || {})
                        readonly property string previewSrc: modelData.isCustom
                            ? (Theme.isLightMode ? (modelData.previewLight || modelData.previewDark) : (modelData.previewDark || modelData.previewLight))
                            : ""

                        visible: absOffset <= 4
                        width: fanStage.heroWidth
                        height: fanStage.heroHeight
                        z: 100 - absOffset

                        // Fan cards tightly behind the center hero card
                        readonly property real stepX: {
                            if (offset === 0) return 0;
                            const sign = offset > 0 ? 1 : -1;
                            const firstPeek = fanStage.heroWidth * 0.24;
                            const extraPeek = fanStage.heroWidth * 0.11;
                            return sign * (firstPeek + (absOffset - 1) * extraPeek);
                        }

                        x: (fanStage.width - width) / 2 + stepX
                        y: (fanStage.height - height) / 2
                        scale: isCenter ? 1.0 : Math.max(0.76, 0.90 - (absOffset - 1) * 0.04)
                        opacity: isCenter ? 1.0 : Math.max(0.45, 0.88 - (absOffset - 1) * 0.12)

                        Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 160 } }

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: pal.background || pal.surface || Theme.background
                            border.width: fanCard.isCenter ? 3 : 1
                            border.color: fanCard.isCenter
                                ? (pal.primary || Theme.primary)
                                : Qt.rgba(1, 1, 1, 0.18)
                            clip: true

                            // Image / SVG / wallpaper preview if available
                            Image {
                                anchors.fill: parent
                                anchors.margins: fanCard.isCenter ? 3 : 1
                                visible: fanCard.previewSrc !== ""
                                source: fanCard.previewSrc !== "" ? (fanCard.previewSrc + "?v=" + root.previewRevision) : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                                smooth: true
                            }

                            // 16:9 Tiled Desktop Screenshot Mockup (Omarchy style) when no preview image exists
                            Item {
                                anchors.fill: parent
                                anchors.margins: fanCard.isCenter ? 3 : 1
                                visible: fanCard.previewSrc === ""

                                // Top bar
                                Rectangle {
                                    id: mockTopBar
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    height: 20
                                    color: pal.surfaceContainer || Theme.surfaceContainer

                                    Row {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 6
                                        Rectangle { width: 16; height: 6; radius: 3; color: pal.primary || Theme.primary }
                                        Rectangle { width: 6; height: 6; radius: 3; color: pal.surfaceVariantText || Theme.surfaceVariantText; opacity: 0.5 }
                                        Rectangle { width: 6; height: 6; radius: 3; color: pal.surfaceVariantText || Theme.surfaceVariantText; opacity: 0.5 }
                                    }

                                    StyledText {
                                        anchors.centerIn: parent
                                        text: "Friday 12:47"
                                        color: pal.surfaceText || Theme.surfaceText
                                        font.pixelSize: Theme.fontSizeSmall
                                    }

                                    Row {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 5
                                        Rectangle { width: 6; height: 6; radius: 3; color: pal.primary || Theme.primary }
                                        Rectangle { width: 6; height: 6; radius: 3; color: pal.warning || pal.secondary || Theme.secondary }
                                        Rectangle { width: 6; height: 6; radius: 3; color: pal.error || Theme.error }
                                    }
                                }

                                // 2x2 Tiled desktop panes
                                GridLayout {
                                    anchors.top: mockTopBar.bottom
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 8
                                    columns: 2
                                    rows: 2
                                    columnSpacing: 8
                                    rowSpacing: 8

                                    // Top-left: Code editor
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.rowSpan: 1
                                        radius: 4
                                        color: pal.surface || Theme.surface
                                        border.width: 1
                                        border.color: pal.primary || Theme.primary
                                        clip: true

                                        Column {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 7
                                            Repeater {
                                                model: [
                                                    { w: 0.55, c: pal.primary || Theme.primary },
                                                    { w: 0.78, c: pal.surfaceText || Theme.surfaceText },
                                                    { w: 0.62, c: pal.secondary || Theme.secondary },
                                                    { w: 0.85, c: pal.surfaceVariantText || Theme.surfaceVariantText },
                                                    { w: 0.48, c: pal.info || pal.primary || Theme.primary },
                                                    { w: 0.72, c: pal.surfaceText || Theme.surfaceText },
                                                    { w: 0.40, c: pal.warning || pal.secondary || Theme.secondary }
                                                ]
                                                delegate: Rectangle {
                                                    required property var modelData
                                                    width: parent.width * modelData.w
                                                    height: 5
                                                    radius: 2.5
                                                    color: modelData.c
                                                    opacity: 0.85
                                                }
                                            }
                                        }
                                    }

                                    // Top-right: System monitor (btop style)
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: 4
                                        color: pal.surface || Theme.surface
                                        border.width: 1
                                        border.color: pal.outline || pal.surfaceContainerHigh || Theme.outline
                                        clip: true

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 6

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                radius: 3
                                                color: pal.surfaceContainer || Theme.surfaceContainer
                                                border.width: 1
                                                border.color: pal.secondary || Theme.secondary

                                                Row {
                                                    anchors.bottom: parent.bottom
                                                    anchors.left: parent.left
                                                    anchors.right: parent.right
                                                    anchors.margins: 6
                                                    spacing: 4
                                                    Repeater {
                                                        model: [0.35, 0.65, 0.50, 0.80, 0.45, 0.70, 0.55, 0.90, 0.40, 0.60]
                                                        delegate: Rectangle {
                                                            required property real modelData
                                                            width: 8
                                                            height: Math.max(8, parent.parent.height * 0.65 * modelData)
                                                            anchors.bottom: parent.bottom
                                                            radius: 2
                                                            color: pal.primary || Theme.primary
                                                            opacity: 0.8
                                                        }
                                                    }
                                                }
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                height: 16
                                                spacing: 6
                                                Rectangle { Layout.fillWidth: true; height: 8; radius: 4; color: pal.error || Theme.error; opacity: 0.8 }
                                                Rectangle { Layout.fillWidth: true; height: 8; radius: 4; color: pal.warning || pal.secondary || Theme.secondary; opacity: 0.8 }
                                                Rectangle { Layout.fillWidth: true; height: 8; radius: 4; color: pal.info || pal.primary || Theme.primary; opacity: 0.8 }
                                            }
                                        }
                                    }

                                    // Bottom-left: Terminal
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: 4
                                        color: pal.surface || Theme.surface
                                        border.width: 1
                                        border.color: pal.outline || pal.surfaceContainerHigh || Theme.outline
                                        clip: true

                                        Column {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 6
                                            Repeater {
                                                model: [
                                                    { w: 0.35, c: pal.primary || Theme.primary },
                                                    { w: 0.82, c: pal.surfaceVariantText || Theme.surfaceVariantText },
                                                    { w: 0.68, c: pal.surfaceText || Theme.surfaceText },
                                                    { w: 0.74, c: pal.secondary || Theme.secondary },
                                                    { w: 0.52, c: pal.surfaceVariantText || Theme.surfaceVariantText }
                                                ]
                                                delegate: Rectangle {
                                                    required property var modelData
                                                    width: parent.width * modelData.w
                                                    height: 5
                                                    radius: 2.5
                                                    color: modelData.c
                                                    opacity: 0.8
                                                }
                                            }
                                        }
                                    }

                                    // Bottom-right: File manager with colored folders
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: 4
                                        color: pal.surfaceContainer || Theme.surfaceContainer
                                        border.width: 1
                                        border.color: pal.outline || pal.surfaceContainerHigh || Theme.outline
                                        clip: true

                                        RowLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            Rectangle {
                                                Layout.fillHeight: true
                                                width: 48
                                                color: pal.surfaceContainerHigh || pal.surface || Theme.surfaceContainerHigh
                                                Column {
                                                    anchors.fill: parent
                                                    anchors.margins: 6
                                                    spacing: 6
                                                    Rectangle { width: parent.width; height: 6; radius: 3; color: pal.primary || Theme.primary }
                                                    Rectangle { width: parent.width * 0.7; height: 5; radius: 2.5; color: pal.surfaceVariantText || Theme.surfaceVariantText; opacity: 0.5 }
                                                    Rectangle { width: parent.width * 0.8; height: 5; radius: 2.5; color: pal.surfaceVariantText || Theme.surfaceVariantText; opacity: 0.5 }
                                                }
                                            }

                                            GridLayout {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                Layout.margins: 10
                                                columns: 3
                                                rowSpacing: 10
                                                columnSpacing: 10

                                                Repeater {
                                                    model: 6
                                                    delegate: Rectangle {
                                                        Layout.fillWidth: true
                                                        height: 26
                                                        radius: 4
                                                        color: index === 0 ? (pal.primary || Theme.primary) : (pal.surfaceContainerHighest || pal.surfaceContainerHigh || Theme.surfaceContainerHighest)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (fanCard.isCenter) {
                                    root.applyTheme(modelData);
                                    root.closeOverlay();
                                } else {
                                    root.selectedIndex = fanCard.index;
                                }
                            }
                        }
                    }
                }
            }

            // Clean theme name + subtle capture button centered directly below the hero card
            RowLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: fanStage.bottom
                anchors.topMargin: Theme.spacingM
                spacing: Theme.spacingS

                StyledText {
                    text: (root.filteredThemes.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.filteredThemes.length)
                        ? root.filteredThemes[root.selectedIndex].name
                        : "No matching themes"
                    color: "#ffffff"
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    width: 30
                    height: 30
                    radius: 15
                    color: capHover.hovered ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.45)

                    DIcon {
                        anchors.centerIn: parent
                        name: "photo_camera"
                        size: Theme.iconSizeSmall
                        color: "#ffffff"
                    }

                    HoverHandler { id: capHover }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.capturePreview()
                    }
                }
            }
        }
    }

    horizontalBarPill: Component {
        RowLayout {
            spacing: Theme.spacingXS

            DIcon {
                name: "palette"
                size: Theme.iconSizeSmall
                color: Theme.primary
            }

            StyledText {
                visible: root.showLabel
                text: root.activeThemeLabel
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
                Layout.maximumWidth: 140
            }
        }
    }

    verticalBarPill: Component {
        ColumnLayout {
            spacing: Theme.spacingXS

            DIcon {
                name: "palette"
                size: Theme.iconSizeSmall
                color: Theme.primary
            }
        }
    }

    popoutContent: Component {
        PopoutComponent {
            id: popout
            headerText: "Theme Switcher"
            detailsText: root.activeThemeLabel + (Theme.isLightMode ? " (Light)" : " (Dark)")
            showCloseButton: true

            ColumnLayout {
                width: parent.width
                spacing: Theme.spacingS

                // Search bar + mode toggle + refresh
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingXS

                    Rectangle {
                        Layout.fillWidth: true
                        height: 36
                        radius: Theme.cornerRadius
                        color: Theme.surfaceContainerHigh
                        border.width: searchInput.activeFocus ? 1 : 0
                        border.color: Theme.primary

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.spacingS
                            anchors.rightMargin: Theme.spacingS
                            spacing: Theme.spacingXS

                            DIcon {
                                name: "search"
                                size: Theme.iconSizeSmall
                                color: Theme.surfaceVariantText
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                color: Theme.surfaceText
                                font.pixelSize: Theme.fontSizeSmall
                                clip: true
                                text: root.searchQuery
                                onTextChanged: root.searchQuery = text

                                StyledText {
                                    anchors.fill: parent
                                    verticalAlignment: Text.AlignVCenter
                                    text: "Filter themes..."
                                    color: Theme.surfaceVariantText
                                    font.pixelSize: Theme.fontSizeSmall
                                    visible: !searchInput.text && !searchInput.activeFocus
                                }
                            }

                            MouseArea {
                                visible: searchInput.text.length > 0
                                width: 20
                                height: 20
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    searchInput.text = "";
                                    root.searchQuery = "";
                                }
                                DIcon {
                                    anchors.centerIn: parent
                                    name: "close"
                                    size: Theme.iconSizeSmall
                                    color: Theme.surfaceVariantText
                                }
                            }
                        }
                    }

                    Rectangle {
                        width: 36
                        height: 36
                        radius: Theme.cornerRadius
                        color: modeHover.hovered ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh

                        DIcon {
                            anchors.centerIn: parent
                            name: Theme.isLightMode ? "dark_mode" : "light_mode"
                            size: Theme.iconSizeSmall
                            color: Theme.surfaceText
                        }

                        HoverHandler { id: modeHover }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Theme.toggleLightMode(true)
                        }
                    }

                    Rectangle {
                        width: 36
                        height: 36
                        radius: Theme.cornerRadius
                        color: refreshHover.hovered ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh

                        DIcon {
                            anchors.centerIn: parent
                            name: "refresh"
                            size: Theme.iconSizeSmall
                            color: Theme.surfaceText
                        }

                        HoverHandler { id: refreshHover }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.scanCustomThemes()
                        }
                    }
                }

                // Category filter chips
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingXS

                    Repeater {
                        model: [
                            { key: "all", label: "All" },
                            { key: "custom", label: "Custom (" + root.customThemes.length + ")" },
                            { key: "builtin", label: "Built-in" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool selected: root.activeCategory === modelData.key
                            height: 28
                            radius: Theme.cornerRadius
                            color: selected ? Theme.primary : Theme.surfaceContainerHigh
                            implicitWidth: chipLabel.implicitWidth + Theme.spacingM * 2

                            StyledText {
                                id: chipLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                font.pixelSize: Theme.fontSizeSmall
                                color: parent.selected ? Theme.primaryText : Theme.surfaceText
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.activeCategory = modelData.key
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }
                }

                // Visual theme card grid
                Flickable {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 360
                    contentWidth: width
                    contentHeight: themeGrid.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    GridLayout {
                        id: themeGrid
                        width: parent.width
                        columns: 2
                        columnSpacing: Theme.spacingS
                        rowSpacing: Theme.spacingS

                        Repeater {
                            model: root.filteredThemes

                            delegate: Rectangle {
                                id: card
                                required property var modelData
                                readonly property bool active: root.isThemeActive(modelData)
                                readonly property var pal: modelData.isCustom
                                    ? (Theme.isLightMode ? modelData.light : modelData.dark)
                                    : (modelData.palette || {})
                                readonly property string previewSrc: modelData.isCustom
                                    ? (Theme.isLightMode ? (modelData.previewLight || modelData.previewDark) : (modelData.previewDark || modelData.previewLight))
                                    : ""

                                Layout.fillWidth: true
                                implicitHeight: 112
                                radius: Theme.cornerRadius
                                color: cardHover.hovered ? Theme.surfaceContainerHighest : Theme.surfaceContainer
                                border.width: active ? 2 : 1
                                border.color: active ? Theme.primary : Theme.outlineVariant

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: Theme.spacingXS
                                    spacing: Theme.spacingXS

                                    // Preview area (image or mini palette swatch)
                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: Math.max(4, Theme.cornerRadius - 4)
                                        color: pal.surface || Theme.surface
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            visible: card.previewSrc !== ""
                                            source: card.previewSrc
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                            smooth: true
                                        }

                                        // Fallback crisp palette preview when no image preview exists
                                        Item {
                                            anchors.fill: parent
                                            visible: card.previewSrc === ""

                                            // Simulated top bar
                                            Rectangle {
                                                anchors.top: parent.top
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                anchors.margins: 6
                                                height: 10
                                                radius: 4
                                                color: pal.surfaceContainer || Theme.surfaceContainer
                                            }

                                            // Swatch circles
                                            Row {
                                                anchors.centerIn: parent
                                                anchors.verticalCenterOffset: 6
                                                spacing: 8

                                                Rectangle {
                                                    width: 22
                                                    height: 22
                                                    radius: 11
                                                    color: pal.primary || Theme.primary
                                                }
                                                Rectangle {
                                                    width: 22
                                                    height: 22
                                                    radius: 11
                                                    color: pal.secondary || Theme.secondary
                                                }
                                                Rectangle {
                                                    width: 22
                                                    height: 22
                                                    radius: 11
                                                    color: pal.surfaceContainer || Theme.surfaceContainerHigh
                                                    border.width: 1
                                                    border.color: pal.surfaceText || Theme.surfaceText
                                                }
                                            }
                                        }

                                        // Active checkmark badge
                                        Rectangle {
                                            visible: card.active
                                            anchors.top: parent.top
                                            anchors.right: parent.right
                                            anchors.margins: 6
                                            width: 22
                                            height: 22
                                            radius: 11
                                            color: Theme.primary

                                            DIcon {
                                                anchors.centerIn: parent
                                                name: "check"
                                                size: Theme.iconSizeSmall
                                                color: Theme.primaryText
                                            }
                                        }
                                    }

                                    // Theme title row
                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: Theme.spacingXS

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            color: card.active ? Theme.primary : Theme.surfaceText
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.weight: card.active ? Font.DemiBold : Font.Normal
                                            elide: Text.ElideRight
                                        }

                                        StyledText {
                                            text: modelData.isCustom ? "Custom" : (modelData.isDynamic ? "Auto" : "Stock")
                                            color: Theme.surfaceVariantText
                                            font.pixelSize: Theme.fontSizeSmall
                                        }
                                    }
                                }

                                HoverHandler { id: cardHover }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.applyTheme(modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
