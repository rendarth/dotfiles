pragma Singleton
import QtQuick
import qs.Common

QtObject {
    readonly property color foreground: Theme.surfaceText
    readonly property color background: Theme.surface
    readonly property color accent: Theme.primary
    readonly property color urgent: Theme.error

    readonly property QtObject menu: QtObject {
        readonly property color text: Theme.surfaceText
        readonly property color background: Theme.surfaceContainer
        readonly property color scrim: "#000000"
        readonly property color selectedText: Theme.primary
    }

    readonly property QtObject popups: QtObject {
        readonly property color background: Theme.surfaceContainer
    }
}
