pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property var folders: [
        home + "/Downloads",
        home + "/Pictures/Screenshots"
    ]
    readonly property var extensions: ["png", "jpg", "jpeg", "webp", "gif", "bmp", "avif", "svg"]
    readonly property int minutes: 60

    property bool watching: false
    property var images: []
    readonly property int count: images.length

    function url(path) {
        return "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    function age(seconds) {
        const s = Math.max(0, Math.floor(Date.now() / 1000 - seconds));
        if (s < 60)
            return "now";
        if (s < 3600)
            return Math.floor(s / 60) + "m";
        return Math.floor(s / 3600) + "h";
    }

    function refresh() {
        if (!scan.running)
            scan.running = true;
    }

    function open(path) {
        Quickshell.execDetached(["xdg-open", path]);
    }

    function reveal() {
        Quickshell.execDetached(["xdg-open", folders[0]]);
    }

    Process {
        id: scan

        command: {
            const names = [];
            for (let i = 0; i < root.extensions.length; i++) {
                if (i > 0)
                    names.push("-o");
                names.push("-iname", "*." + root.extensions[i]);
            }
            return ["find"].concat(root.folders, [
                "-maxdepth", "1", "-type", "f",
                "-mmin", "-" + root.minutes,
                "("
            ], names, [")", "-printf", "%T@\\t%p\\n"]);
        }

        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                const lines = String(text).split("\n");
                for (let i = 0; i < lines.length; i++) {
                    const tab = lines[i].indexOf("\t");
                    if (tab < 0)
                        continue;
                    const path = lines[i].slice(tab + 1);
                    out.push({
                        time: parseFloat(lines[i].slice(0, tab)),
                        path: path,
                        name: path.slice(path.lastIndexOf("/") + 1),
                        url: root.url(path)
                    });
                }
                out.sort((a, b) => b.time - a.time);
                root.images = out;
            }
        }
    }

    Timer {
        interval: 3000
        running: root.watching
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
