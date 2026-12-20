import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    layerNamespacePlugin: "dmsSpotlight"

    readonly property var spotlightDaemon: {
        if (!pluginService || !pluginId) return null
        var instances = pluginService.pluginDaemonInstances
        return instances ? instances[pluginId] : null
    }

    pillClickAction: function() {
        if (root.spotlightDaemon) {
            root.spotlightDaemon.toggle()
        } else {
            Quickshell.execDetached(["dms", "ipc", "call", "dmsSpotlight", "toggle"])
        }
    }

    horizontalBarPill: Component {
        RowLayout {
            spacing: Theme.spacingXS

            DIcon {
                name: "search"
                size: Theme.iconSizeSmall
                color: Theme.primary
            }

            StyledText {
                text: "Spotlight"
                color: Theme.surfaceText
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }

    verticalBarPill: Component {
        ColumnLayout {
            spacing: Theme.spacingXS

            DIcon {
                name: "search"
                size: Theme.iconSizeSmall
                color: Theme.primary
            }
        }
    }
}
