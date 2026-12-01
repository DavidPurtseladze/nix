pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var palette: ({})

    readonly property color background: palette.base00 ?? "#000000"
    readonly property color text: palette.base05 ?? "#ffffff"
    readonly property color textDim: palette.base04 ?? "#8d9a9b"
    readonly property color accent: palette.base0D ?? "#6fbfb8"
    readonly property color danger: palette.base08 ?? "#e06c75"

    readonly property color surface: Qt.rgba(text.r, text.g, text.b, 0.05)
    readonly property color surfaceHover: Qt.rgba(text.r, text.g, text.b, 0.09)
    readonly property color line: Qt.rgba(text.r, text.g, text.b, 0.08)
    readonly property color track: Qt.rgba(text.r, text.g, text.b, 0.2)

    readonly property real scale: 1.25

    readonly property color shadow: "#000000"
    readonly property real shadowOpacity: 0.22
    readonly property real shadowBlur: 1.0
    readonly property int shadowBlurMax: 72
    readonly property int shadowOffset: 2

    readonly property int panelWidth: 520
    readonly property int panelPad: 14
    readonly property int tileSpacing: 7
    readonly property int tileHeight: 60

    readonly property string font: "FiraCode Nerd Font"
    readonly property string fontMono: "FiraCode Nerd Font Mono"

    FileView {
        id: file

        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/theme/palette.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.palette = JSON.parse(text());
            } catch (e) {}
        }
    }
}
