import QtQuick 2.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.components 3.0 as PlasmaComponents

// FluxDev clock widget. UNTESTED until VM boot.
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property string timeText: ""
    property string dateText: ""

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date()
            root.timeText = Qt.formatDateTime(now, "h:mm AP")
            root.dateText = Qt.formatDateTime(now, "ddd MMM d")
        }
    }

    fullRepresentation: Column {
        id: clockColumn
        scale: hover.hovered ? 1.18 : 1.0
        Behavior on scale { NumberAnimation { duration: 420; easing.type: Easing.OutBack; easing.overshoot: 2.2 } }
        HoverHandler { id: hover }
        spacing: 0
        PlasmaComponents.Label {
            text: root.timeText
            color: "#FF4DFF"
            font.pixelSize: 18
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }
        PlasmaComponents.Label {
            text: root.dateText
            color: "#E0A8F8"
            font.pixelSize: 11
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }
    preferredRepresentation: fullRepresentation
}
