import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../theme"

Item {
    id: cell

    required property int workspace

    readonly property bool current: Hyprland.focusedWorkspace
        && Hyprland.focusedWorkspace.id === cell.workspace

    readonly property bool occupied: {
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++)
            if (list[i].id === cell.workspace)
                return list[i].toplevels.values.length > 0;
        return false;
    }

    implicitWidth: dot.width
    implicitHeight: 8

    Rectangle {
        id: dot

        anchors.verticalCenter: parent.verticalCenter

        width: cell.current ? 22 : 8
        height: 8
        radius: height / 2

        color: cell.current ? Theme.accent
            : Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, cell.occupied ? 0.55 : 0.18)

        scale: pointer.hovered && !cell.current ? 1.3 : 1

        Behavior on width {
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        Behavior on color {
            ColorAnimation { duration: 200 }
        }

        Behavior on scale {
            NumberAnimation { duration: 110 }
        }
    }

    HoverHandler {
        id: pointer
        margin: 4
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        margin: 4
        onTapped: Quickshell.execDetached(["hyprctl", "eval",
            "hl.dispatch(hl.dsp.focus({ workspace = " + cell.workspace + " }))"])
    }
}
