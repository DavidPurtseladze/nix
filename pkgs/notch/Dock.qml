import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import "state"
import "service"
import "theme"
import "molecules"
import "atoms"

PanelWindow {
    id: win

    required property bool open

    color: "transparent"
    exclusiveZone: 0
    exclusionMode: ExclusionMode.Ignore

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: box.height + 40

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "dock"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    readonly property bool focused: Hyprland.focusedMonitor
        && Hyprland.focusedMonitor.name === win.screen.name

    readonly property bool showing: win.focused && (win.open || pointer.hovered)

    readonly property var workspaces: {
        const ids = {};
        const list = Hyprland.workspaces.values;
        for (let i = 0; i < list.length; i++)
            if (list[i].id > 0)
                ids[list[i].id] = true;
        if (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id > 0)
            ids[Hyprland.focusedWorkspace.id] = true;
        return Object.keys(ids).map(Number).sort((a, b) => a - b);
    }

    mask: Region {
        item: box
    }

    Rectangle {
        id: shadowShape

        x: box.x
        y: box.y
        width: box.width
        height: box.height
        color: Theme.background

        topLeftRadius: box.topLeftRadius
        topRightRadius: box.topRightRadius

        visible: false
    }

    MultiEffect {
        source: shadowShape
        anchors.fill: shadowShape
        z: -1
        opacity: win.showing ? 1 : 0

        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: Theme.shadow
        shadowOpacity: Theme.shadowOpacity
        shadowBlur: Theme.shadowBlur
        blurMax: Theme.shadowBlurMax
        shadowVerticalOffset: -Theme.shadowOffset

        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }
    }

    ClippingRectangle {
        id: box

        anchors.horizontalCenter: parent.horizontalCenter
        y: win.showing ? win.height - height : win.height
        color: Theme.background

        width: content.implicitWidth * Theme.scale
        height: content.implicitHeight * Theme.scale

        topLeftRadius: 14 * Theme.scale
        topRightRadius: topLeftRadius
        bottomLeftRadius: 0
        bottomRightRadius: 0

        Behavior on y {
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }

        Behavior on width {
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            id: pointer
        }

        Item {
            id: content

            implicitWidth: layout.implicitWidth + 28
            implicitHeight: 28

            width: implicitWidth
            height: implicitHeight
            transformOrigin: Item.TopLeft
            scale: Theme.scale

            Row {
                id: layout

                anchors.centerIn: parent
                spacing: 14

                Item {
                    id: alerts

                    readonly property int count: Notifications.count

                    implicitWidth: alertsRow.implicitWidth
                    implicitHeight: 28
                    opacity: alertsTap.pressed ? 0.6 : alertsHover.hovered ? 0.8 : 1

                    Row {
                        id: alertsRow

                        height: 28
                        spacing: 5

                        InkText {
                            text: Notifications.dnd ? "󰂛" : alerts.count > 0 ? "󰂚" : "󰂜"
                            color: alerts.count > 0 && !Notifications.dnd ? Theme.accent : Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }

                        InkText {
                            visible: alerts.count > 0
                            text: alerts.count
                            color: Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }

                    HoverHandler {
                        id: alertsHover
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        id: alertsTap
                        onTapped: Shell.open("alerts")
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 12
                    color: Theme.line
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Repeater {
                        model: win.workspaces

                        WorkspaceDot {
                            required property int modelData

                            anchors.verticalCenter: parent.verticalCenter
                            workspace: modelData
                        }
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: battery.visible
                    width: 1
                    height: 12
                    color: Theme.line
                }

                Item {
                    id: battery

                    readonly property bool low: Power.percent <= 15 && !Power.charging

                    visible: Power.hasBattery
                    implicitWidth: batteryRow.implicitWidth
                    implicitHeight: 28
                    opacity: batteryTap.pressed ? 0.6 : batteryHover.hovered ? 0.8 : 1

                    Row {
                        id: batteryRow

                        height: 28
                        spacing: 5

                        InkText {
                            text: Power.percent + "%"
                            color: battery.low ? "#e06c75" : Theme.text
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }

                        InkText {
                            text: Power.icon
                            color: battery.low ? "#e06c75" : Power.charging ? Theme.accent : Theme.textDim
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }
                    }

                    HoverHandler {
                        id: batteryHover
                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        id: batteryTap
                        onTapped: Shell.open("control")
                    }
                }
            }
        }
    }
}
