import QtQuick
import "../theme"
import "../service"
import "../molecules"

Column {
    id: tab

    spacing: 6

    readonly property int columns: 4
    readonly property real cell: (width - (columns - 1) * Theme.tileSpacing) / columns

    onVisibleChanged: Recent.watching = visible

    Item {
        width: parent.width
        height: 30

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.verticalCenter: parent.verticalCenter

            text: Recent.count > 0
                ? Recent.count + (Recent.count === 1 ? " image" : " images") + " · last hour"
                : "Last hour"
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 0.6
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 2
            anchors.verticalCenter: parent.verticalCenter

            text: "Open folder"
            color: folder.hovered ? Theme.text : Theme.textDim
            font.family: Theme.font
            font.pixelSize: 11

            HoverHandler {
                id: folder
                cursorShape: Qt.PointingHandCursor
            }

            TapHandler {
                onTapped: Recent.reveal()
            }
        }
    }

    Grid {
        width: parent.width
        columns: tab.columns
        spacing: Theme.tileSpacing
        visible: Recent.count > 0

        Repeater {
            model: Recent.images

            ImageTile {
                required property var modelData

                width: tab.cell
                height: Math.round(tab.cell * 0.75)
                image: modelData
            }
        }
    }

    Item {
        width: parent.width
        height: 90
        visible: Recent.count === 0

        Column {
            anchors.centerIn: parent
            spacing: 6

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "󰋩"
                color: Theme.track
                font.family: Theme.font
                font.pixelSize: 20
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "No new downloads or screenshots"
                color: Theme.textDim
                font.family: Theme.font
                font.pixelSize: 11
            }
        }
    }
}
