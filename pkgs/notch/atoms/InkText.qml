import QtQuick

Item {
    id: root

    property alias text: label.text
    property alias color: label.color
    property alias font: label.font

    implicitWidth: label.implicitWidth
    implicitHeight: parent ? parent.height : label.implicitHeight

    TextMetrics {
        id: ink
        font: label.font
        text: label.text
    }

    Text {
        id: label

        y: Math.round(root.height / 2
            - (label.baselineOffset + ink.tightBoundingRect.y + ink.tightBoundingRect.height / 2))
    }
}
