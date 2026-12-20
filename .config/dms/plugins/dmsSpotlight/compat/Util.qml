pragma Singleton
import QtQuick
import Quickshell

QtObject {
    function alpha(c, a) {
        var col = Qt.color(c)
        return Qt.rgba(col.r, col.g, col.b, Math.max(0, Math.min(1, Number(a))))
    }

    function clamp(v, lo, hi) {
        var n = Number(v)
        if (isNaN(n)) return lo
        return Math.max(lo, Math.min(hi, n))
    }

    function fileUrl(path) {
        if (!path) return ""
        var s = String(path)
        if (s.indexOf("file://") === 0) return s
        return "file://" + s
    }

    function execArgv(argv) {
        if (!argv || !argv.length) return
        var cmd = []
        for (var i = 0; i < argv.length; i++) cmd.push(String(argv[i]))

        // Translate Omarchy-specific wrappers to portable Wayland/DMS equivalents
        if (cmd[0] === "uwsm-app" && cmd[1] === "--" && cmd.length > 2) {
            cmd = cmd.slice(2)
        } else if (cmd[0] === "omarchy-launch-browser" && cmd.length > 1) {
            cmd = ["xdg-open", cmd[1]]
        } else if (cmd[0] === "omarchy-launch-terminal") {
            var term = Quickshell.env("TERMINAL") || "alacritty"
            cmd = [term, "-e"].concat(cmd.slice(1))
        } else if (cmd[0] === "omarchy" && cmd[1] === "launch" && cmd[2] === "editor" && cmd.length > 3) {
            cmd = [
                "sh", "-c",
                "f=\"$1\"; " +
                "if [ -n \"$VISUAL\" ]; then exec $VISUAL \"$f\"; fi; " +
                "if [ -n \"$EDITOR\" ]; then exec \"${TERMINAL:-alacritty}\" -e $EDITOR \"$f\"; fi; " +
                "mime=$(xdg-mime query filetype \"$f\" 2>/dev/null); " +
                "if [ -n \"$mime\" ] && [ -n \"$(xdg-mime query default \"$mime\" 2>/dev/null)\" ]; then exec xdg-open \"$f\"; fi; " +
                "tp=$(xdg-mime query default text/plain 2>/dev/null); " +
                "if [ -n \"$tp\" ]; then exec gtk-launch \"$tp\" \"$f\"; fi; " +
                "for ed in micro nvim vim nano; do if command -v \"$ed\" >/dev/null 2>&1; then exec \"${TERMINAL:-alacritty}\" -e \"$ed\" \"$f\"; fi; done; " +
                "exec xdg-open \"$f\"",
                "--",
                cmd[3]
            ]
        } else if (cmd[0] === "omarchy" && cmd[1] === "notification" && cmd[2] === "send") {
            var title = cmd[cmd.length - 2] || "Spotlight"
            var body = cmd[cmd.length - 1] || ""
            cmd = ["notify-send", "-a", "Spotlight", title, body]
        } else if (cmd[0] === "omarchy-shell") {
            cmd = ["dms", "ipc", "call", "dmsSpotlight", "toggle"]
        }

        Quickshell.execDetached(cmd)
    }
}
