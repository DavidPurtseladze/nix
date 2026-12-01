import QtQuick
import "../theme"

Item {
    id: bar

    property var tabs: []
    property string current: ""

    signal picked(string value)

    implicitHeight: 26

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Repeater {
            model: bar.tabs

            Rectangle {
                required property var modelData
                required property int index

                readonly property bool selected: modelData.value === bar.current

                width: 46
                height: 26
                radius: 13

                color: selected
                    ? Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.12)
                    : (pointer.hovered ? Theme.surface : "transparent")

                Behavior on color {
                    ColorAnimation { duration: 110 }
                }

                Text {
                    anchors.centerIn: parent

                    text: modelData.icon ? modelData.icon : modelData.text
                    color: selected
                        ? Theme.accent
                        : (pointer.hovered ? Theme.text : Theme.textDim)
                    font.family: Theme.font
                    font.pixelSize: 15

                    Behavior on color {
                        ColorAnimation { duration: 110 }
                    }
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.top: parent.top
                    anchors.topMargin: 3
                    visible: index < 9

                    text: index + 1
                    color: selected ? Theme.accent : Theme.textDim
                    opacity: 0.7
                    font.family: Theme.fontMono
                    font.pixelSize: 7
                    font.weight: Font.Bold
                }

                HoverHandler {
                    id: pointer
                    cursorShape: Qt.PointingHandCursor
                }

                TapHandler {
                    onTapped: bar.picked(modelData.value)
                }
            }
        }
    }
}
