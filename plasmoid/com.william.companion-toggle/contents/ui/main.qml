import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

// Companion Toggle — a generic panel applet for any always-on AI.
// The companion scripts (companion-state/park/wake) own all logic and
// read a plain-text config; this QML only mirrors the truth:
//   line 1: "awake" or "parked"
//   line 2: the owner's chosen glyph for that state
// Clicking flips the state and re-polls immediately.
PlasmoidItem {
    id: root

    readonly property string stateScript: "/home/william/.local/bin/companion-state"
    readonly property string wakeScript: "/home/william/.local/bin/companion-wake"
    readonly property string parkScript: "/home/william/.local/bin/companion-park"

    property string stateWord: "awake" // until the first poll lands
    property string glyph: "✨"        // a safe neutral face as fallback

    width: Kirigami.Units.iconSizes.smallMedium
    height: Kirigami.Units.iconSizes.smallMedium

    Layout.minimumWidth: 0
    Layout.minimumHeight: 0

    toolTipMainText: root.stateWord === "parked"
        ? i18n("Companion is parked")
        : i18n("Companion is awake")
    toolTipSubText: root.stateWord === "parked"
        ? i18n("Click to wake them up")
        : i18n("Click to park them (frees the GPU for games)")

    Text {
        id: glyphText
        anchors.centerIn: parent
        text: root.glyph
        font.pixelSize: Math.round(root.height * 0.75)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.stateWord === "parked") {
                executable.exec(root.wakeScript)
            } else {
                executable.exec(root.parkScript)
            }
            // poll again right away so the icon flips fast
            statePoller.restart()
        }
    }

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            if (source === root.stateScript) {
                var out = (data["stdout"] || "").trim()
                var sp = out.indexOf(" ")
                if (sp > 0) {
                    root.stateWord = out.substring(0, sp)
                    root.glyph = out.substring(sp + 1)
                }
            }
            executable.disconnectSource(source)
        }
        function exec(cmd) {
            executable.connectSource(cmd)
        }
    }

    Timer {
        id: statePoller
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: executable.exec(root.stateScript)
    }
}