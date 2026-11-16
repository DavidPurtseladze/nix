import QtQuick
import Quickshell.Widgets
import "../theme"
import "../service"

ClippingRectangle {
    id: tile

    property var image: null
    property url dragIcon

    radius: 12
    color: Theme.surface

    Drag.dragType: Drag.Automatic
    Drag.supportedActions: Qt.CopyAction
    Drag.proposedAction: Qt.CopyAction
    Drag.active: dragger.active
    Drag.imageSource: tile.dragIcon
    Drag.hotSpot.x: 40
    Drag.hotSpot.y: 30
    Drag.mimeData: tile.image ? {
        "text/uri-list": tile.image.url + "\r\n",
        "text/plain": tile.image.path
    } : {}

    Image {
        id: picture

        anchors.fill: parent
        source: tile.image ? tile.image.url : ""
        sourceSize.width: tile.width * 2
        sourceSize.height: tile.height * 2
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        opacity: status === Image.Ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 160 }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 22
        color: Qt.rgba(0, 0, 0, 0.6)
        opacity: pointer.hovered ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 110 }
        }

        Text {
            anchors.left: parent.left
            anchors.right: when.left
            anchors.leftMargin: 7
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            text: tile.image ? tile.image.name : ""
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 9
            elide: Text.ElideMiddle
        }

        Text {
            id: when

            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            text: tile.image ? Recent.age(tile.image.time) : ""
            color: Theme.textDim
            font.family: Theme.fontMono
            font.pixelSize: 9
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: tile.radius
        color: "transparent"
        border.width: 1
        border.color: pointer.hovered ? Theme.accent : Theme.line

        Behavior on border.color {
            ColorAnimation { duration: 110 }
        }
    }

    HoverHandler {
        id: pointer

        cursorShape: dragger.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        onHoveredChanged: if (hovered && picture.status === Image.Ready)
            picture.grabToImage(r => tile.dragIcon = r.url, Qt.size(80, 60))
    }

    DragHandler {
        id: dragger

        target: null
    }

    TapHandler {
        onTapped: if (tile.image) Recent.open(tile.image.path)
    }
}
