import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: settingsRoot
    pluginId: "themeSwitcher"

    ToggleSetting {
        settingKey: "showLabel"
        label: "Show Active Theme in Bar"
        description: "Display the active theme name next to the palette icon in horizontal bars."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "showBuiltIn"
        label: "Include Built-in Themes"
        description: "Show DMS stock and dynamic wallpaper themes alongside custom themes."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "closeOnSelect"
        label: "Close Picker on Select"
        description: "Automatically close the popout after applying a theme."
        defaultValue: false
    }
}
