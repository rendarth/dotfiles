import QtQuick
import Quickshell
import Quickshell.Io
import qs.Modules.Plugins

PluginComponent {
    id: daemonRoot

    Spotlight {
        id: spotlight
    }

    function toggle() {
        spotlight.toggle()
    }

    function open(payload) {
        spotlight.open(payload || "{}")
    }

    function close() {
        spotlight.close()
    }

    IpcHandler {
        target: "dmsSpotlight"
        function toggle(): void {
            spotlight.toggle()
        }
        function open(): void {
            spotlight.open("{}")
        }
        function close(): void {
            spotlight.close()
        }
    }
}
