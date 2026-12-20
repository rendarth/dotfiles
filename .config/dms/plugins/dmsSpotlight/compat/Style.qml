pragma Singleton
import QtQuick
import qs.Common

QtObject {
    id: styleRoot

    readonly property QtObject font: QtObject {
        readonly property string family: Theme.fontFamily || "sans-serif"
        readonly property string menuFamily: Theme.fontFamily || "sans-serif"
        readonly property int baseSize: Theme.fontSizeMedium || 14
        readonly property int caption: Math.max(10, (Theme.fontSizeSmall || 12) - 1)
        readonly property int body: Theme.fontSizeSmall || 13
        readonly property int subtitle: Theme.fontSizeMedium || 14
        readonly property int title: Theme.fontSizeLarge || 16
        readonly property int display: Math.round((Theme.fontSizeLarge || 16) * 1.35)
        readonly property int displayLarge: Math.round((Theme.fontSizeLarge || 16) * 1.75)
        readonly property int iconLarge: Theme.iconSizeLarge || 24
    }

    readonly property QtObject spacing: QtObject {
        readonly property int hairline: 1
    }

    function space(units) {
        return Math.round(Number(units) || 0)
    }
}
