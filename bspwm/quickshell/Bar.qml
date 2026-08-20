import QtQuick
import Quickshell

// The bar window. bspwm honors the dock strut natively (no WM patch): the
// panel claims Theme.barHeight px at the top and windows tile below it,
// gaps included. The strut follows the window size, so resizing re-tiles.
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: "transparent"

    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.topMargin: 8
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.bottomMargin: 2

        radius: 10
        color: Qt.alpha(Theme.bg, 0.94)
        border.width: 1
        border.color: Qt.alpha(Theme.accent, 0.35)

        Behavior on color { ColorAnimation { duration: 400 } }
        Behavior on border.color { ColorAnimation { duration: 400 } }

        Row {
            id: leftCluster
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Launcher {}
            Tags {}
            LayoutButton {}
        }

        Title {
            anchors.centerIn: parent
            width: Math.min(implicitWidth,
                parent.width - 2 * Math.max(leftCluster.width, rightCluster.width) - 48)
        }

        Row {
            id: rightCluster
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Media {}
            Weather {}
            Metrics {}
            Volume {}
            Network {}
            Tray {}
            Bell {}
            Clock {}
            CapsLock {}
            Screenshot {}
            PowerButton {}
        }
    }
}
