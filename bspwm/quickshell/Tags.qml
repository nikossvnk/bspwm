import QtQuick

// 12 bspwm desktops: focused = wide accent pill, occupied = numbered cell,
// empty = small dot. Widths and colors animate on every report line.
Item {
    implicitWidth: tagRow.implicitWidth
    implicitHeight: 22

    WheelHandler {
        onWheel: ev => Wm.cycleTag(ev.angleDelta.y > 0 ? -1 : 1)
    }

    Row {
        id: tagRow
        spacing: 4
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: Wm.tagCount

            Rectangle {
                id: tag
                required property int index
                readonly property bool selected: (Wm.seltags & (1 << index)) !== 0
                readonly property bool occupied: (Wm.occtags & (1 << index)) !== 0
                readonly property bool urgent: (Wm.urgtags & (1 << index)) !== 0

                width: selected ? 30 : occupied ? 22 : 12
                height: 22
                radius: 7
                anchors.verticalCenter: parent.verticalCenter
                color: urgent ? Theme.red
                     : selected ? Theme.selbg
                     : occupied ? Qt.alpha(Theme.fg, 0.08)
                     : "transparent"

                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 180 } }

                SequentialAnimation on opacity {
                    running: tag.urgent
                    loops: Animation.Infinite
                    alwaysRunToEnd: true
                    NumberAnimation { to: 0.5; duration: 500; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 1.0; duration: 500; easing.type: Easing.InOutQuad }
                }

                Text {
                    anchors.centerIn: parent
                    visible: tag.occupied || tag.selected
                    text: tag.index + 1
                    color: tag.urgent ? Theme.bg
                         : tag.selected ? Theme.selfg
                         : Qt.alpha(Theme.fg, 0.85)
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: tag.selected
                    Behavior on color { ColorAnimation { duration: 180 } }
                }

                Rectangle {
                    visible: !tag.occupied && !tag.selected
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Qt.alpha(Theme.fg, 0.25)
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: m => {
                        if (m.button === Qt.MiddleButton)
                            Wm.sendToTag(tag.index)
                        else
                            Wm.viewTag(tag.index)
                    }
                }
            }
        }
    }
}
