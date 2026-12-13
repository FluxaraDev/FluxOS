import QtQuick 2.15

// FluxDev boot splash. UNTESTED until VM boot.
Rectangle {
    id: root
    property int stage: 0
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#1C0B26" }
        GradientStop { position: 1.0; color: "#7D22A8" }
    }

    Column {
        anchors.centerIn: parent
        spacing: 20

        Image {
            source: "/usr/share/fluxdev/logo.png"
            width: 200
            height: 200
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 1.06; duration: 1400; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.06; to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
            }
        }

        Text {
            text: "FLUXDEV"
            color: "#E0A8F8"
            font.pixelSize: 40
            font.bold: true
            font.letterSpacing: 10
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rectangle {
            width: 320
            height: 8
            radius: 4
            color: "#2A144A"
            anchors.horizontalCenter: parent.horizontalCenter
            Rectangle {
                height: parent.height
                radius: 4
                width: parent.width * Math.min(1, root.stage / 5)
                Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#A800F8" }
                    GradientStop { position: 0.5; color: "#FF4DFF" }
                    GradientStop { position: 1.0; color: "#E0A8F8" }
                }
            }
        }
    }
}
