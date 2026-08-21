import QtQuick
import Quickshell

// The bar window, effectiveBarHeight px tall (the height slider's value,
// grown as needed to fit scaled elements). bspwm ignores dock struts —
// the space is reserved via monitor top_padding, which each Bar keeps in
// sync for its own monitor below: that's what re-tiles windows live when
// the sliders resize the bar, and it heals stale padding on startup.
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.effectiveBarHeight
    color: "transparent"
    // map once, at final size — see Theme.barStateReady
    visible: Theme.barStateReady

    readonly property int reserved: Theme.effectiveBarHeight
    onReservedChanged: syncPadding()
    Component.onCompleted: syncPadding()
    function syncPadding() {
        Quickshell.execDetached(["bspc", "config", "-m", screen.name,
                                 "top_padding", String(reserved)])
    }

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
