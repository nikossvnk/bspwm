import QtQuick
import Quickshell
import Quickshell.Io

// Layout + desktop-tweaks popup anchored under the layout button.
// Top: the nine layouts as mini-diagram tiles (click applies, panel
// stays open for experimenting). Bottom: live bspwm tweaks — sliders apply
// instantly through bspc while dragging; releasing persists the value into
// bspwmrc so it survives restarts.
Popout {
    id: root

    cardWidth: 340
    cardHeight: col.implicitHeight + 2 * cardPadding

    // current bspwm settings, re-read on every open
    property int gap: 8
    property int borderW: 4
    property real split: 0.5

    onVisibleChanged: if (visible) cfgRead.running = true

    // scriptable open/close: qs -p ~/.config/bspwm/quickshell ipc call tweaks toggle
    IpcHandler {
        target: "tweaks"
        function toggle(): void { root.visible = !root.visible }
    }

    Process {
        id: cfgRead
        command: ["sh", "-c",
            "for k in window_gap border_width split_ratio; do " +
            "printf '%s=%s\\n' \"$k\" \"$(bspc config $k)\"; done"]
        stdout: SplitParser {
            onRead: line => {
                const i = line.indexOf("=")
                const k = line.slice(0, i), v = line.slice(i + 1).trim()
                if (k === "window_gap") root.gap = parseInt(v)
                else if (k === "border_width") root.borderW = parseInt(v)
                else if (k === "split_ratio") root.split = parseFloat(v)
            }
        }
    }

    function applyCfg(key, val) {
        Quickshell.execDetached(["bspc", "config", key, String(val)])
    }
    // rewrite the matching bspwmrc line, preserving its whitespace
    function persistCfg(key, val) {
        Quickshell.execDetached(["sed", "-i",
            "s/^\\(bspc config " + key + "[[:space:]]*\\).*/\\1" + val + "/",
            Theme.configDir + "/bspwmrc"])
    }

    // --- inline components ---

    component SectionLabel: Text {
        color: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: 12
        font.bold: true
        topPadding: 6
    }

    component TweakSlider: Item {
        id: ts

        property string label
        property string cfgKey
        property real from: 0
        property real to: 40
        property real value: 0
        property bool isInt: true
        property string suffix: ""

        // default to bspc config; overridable for non-bspwm tweaks (bar height)
        property var applyFn: v => root.applyCfg(cfgKey, v)
        property var persistFn: v => root.persistCfg(cfgKey, v)

        signal committed(real v)

        property real drag: 0
        readonly property real shown: ma.pressed ? drag : value

        function fmt(v) { return isInt ? Math.round(v) : Math.round(v * 100) / 100 }

        width: parent.width
        height: 36

        Text {
            anchors.left: parent.left
            anchors.top: parent.top
            text: ts.label
            color: Theme.fg
            font.family: Theme.fontFamily
            font.pixelSize: 11
        }
        Text {
            anchors.right: parent.right
            anchors.top: parent.top
            text: ts.fmt(ts.shown) + ts.suffix
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: true
        }

        Rectangle {
            id: track
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 7
            height: 4
            radius: 2
            color: Qt.alpha(Theme.fg, 0.12)

            Rectangle {
                readonly property real frac: Math.min(Math.max(
                    (ts.shown - ts.from) / (ts.to - ts.from), 0), 1)
                width: frac * parent.width
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
            Rectangle {
                readonly property real frac: Math.min(Math.max(
                    (ts.shown - ts.from) / (ts.to - ts.from), 0), 1)
                x: frac * parent.width - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 12
                radius: 6
                color: Theme.fg
                border.width: 2
                border.color: Theme.bg
            }
        }

        // throttle live bspc calls while dragging
        Timer {
            id: applyThrottle
            interval: 60
            onTriggered: ts.applyFn(ts.fmt(ts.drag))
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            anchors.topMargin: 12
            function at(mx) {
                const f = Math.min(Math.max(mx / width, 0), 1)
                return ts.from + f * (ts.to - ts.from)
            }
            onPressed: m => { ts.drag = at(m.x); applyThrottle.restart() }
            onPositionChanged: m => {
                if (pressed) { ts.drag = at(m.x); applyThrottle.restart() }
            }
            onReleased: {
                const v = ts.fmt(ts.drag)
                ts.applyFn(v)
                ts.persistFn(v)
                ts.committed(v)
            }
        }
    }

    // --- panel --- (chrome comes from Popout)

    Item {
        anchors.fill: parent

        Column {
            id: col
            anchors.fill: parent
            spacing: 6

            SectionLabel { text: "Layout" }

            Grid {
                id: layoutGrid
                width: parent.width
                columns: 3
                spacing: 4

                Repeater {
                    model: Wm.layouts

                    Rectangle {
                        id: tile
                        required property string modelData
                        readonly property bool current: Wm.layout === modelData

                        width: (layoutGrid.width - 8) / 3
                        height: 52
                        radius: 8
                        color: current ? Theme.selbg
                             : tileMa.containsMouse ? Qt.alpha(Theme.fg, 0.12)
                             : Qt.alpha(Theme.fg, 0.04)

                        Behavior on color { ColorAnimation { duration: 120 } }

                        Column {
                            anchors.centerIn: parent
                            spacing: 4

                            LayoutIcon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 26
                                height: 17
                                layout: tile.modelData
                                masterColor: tile.current ? Theme.selfg : Theme.cyan
                                paneColor: tile.current ? Qt.alpha(Theme.selfg, 0.55)
                                                        : Qt.alpha(Theme.fg, 0.38)
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: tile.modelData
                                color: tile.current ? Theme.selfg : Qt.alpha(Theme.fg, 0.8)
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.bold: tile.current
                            }
                        }

                        MouseArea {
                            id: tileMa
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Wm.setLayout(tile.modelData)
                        }
                    }
                }
            }

            SectionLabel { text: "Desktop" }

            TweakSlider {
                label: "window gap"
                cfgKey: "window_gap"
                from: 0; to: 40
                value: root.gap
                suffix: " px"
                onCommitted: v => root.gap = v
            }
            TweakSlider {
                label: "border width"
                cfgKey: "border_width"
                from: 0; to: 12
                value: root.borderW
                suffix: " px"
                onCommitted: v => root.borderW = v
            }
            TweakSlider {
                label: "bar height"
                from: 36; to: 64
                value: Theme.barHeight
                suffix: " px"
                applyFn: v => Theme.barHeight = v
                persistFn: v => Quickshell.execDetached(["sh", "-c",
                    "printf '%s\\n' " + v + " > '" + Theme.configDir + "/bar-height'"])
            }
            TweakSlider {
                label: "element scale"
                from: 0.7; to: 1.5
                value: Theme.barUserScale
                isInt: false
                suffix: "×"
                applyFn: v => Theme.barUserScale = v
                persistFn: v => Quickshell.execDetached(["sh", "-c",
                    "printf '%s\\n' " + v + " > '" + Theme.configDir + "/bar-scale'"])
            }
            TweakSlider {
                label: "split ratio (new splits)"
                cfgKey: "split_ratio"
                from: 0.3; to: 0.7
                value: root.split
                isInt: false
                onCommitted: v => root.split = v
            }
        }
    }
}
