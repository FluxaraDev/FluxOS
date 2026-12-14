import QtQuick 2.15
import QtQuick.Controls 2.15
import SddmComponents 2.0

// FluxDev login. UNTESTED until the Codespace VM boot — if this theme
// fails, SDDM falls back and /etc/sddm.conf.d/fluxdev.conf is the one
// file to remove. Design: panel gradient #1C0B26 -> #7D22A8, magenta
// pill button, accent #FF4DFF, slow lerp-in on load.
Rectangle {
    id: root
    width: 1920
    height: 1080
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#1C0B26" }
        GradientStop { position: 0.55; color: "#402880" }
        GradientStop { position: 1.0; color: "#7D22A8" }
    }

    property int sessionIndex: sessionModel.lastIndex

    Connections {
        target: sddm
        function onLoginSucceeded() { errorText.text = "" }
        function onLoginFailed() {
            errorText.text = "Nope — wrong password"
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
    }

    Column {
        id: card
        anchors.centerIn: parent
        spacing: 18
        opacity: 0
        scale: 0.96
        Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        Behavior on scale { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
        Component.onCompleted: { opacity = 1; scale = 1 }

        Image {
            source: "/usr/share/fluxdev/logo.png"
            width: 180
            height: 180
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: "FLUXDEV"
            color: "#E0A8F8"
            font.pixelSize: 44
            font.bold: true
            font.letterSpacing: 8
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            id: clockText
            color: "#F0E6FF"
            font.pixelSize: 22
            anchors.horizontalCenter: parent.horizontalCenter
            Timer {
                interval: 1000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: clockText.text = Qt.formatDateTime(new Date(), "dddd, MMMM d  •  h:mm AP")
            }
        }

        TextField {
            id: userField
            width: 340
            placeholderText: "User"
            text: userModel.lastUser
            color: "#F0E6FF"
            placeholderTextColor: "#A082C8"
            background: Rectangle {
                radius: 24
                color: "#2A144A"
                border.color: "#A800F8"
                border.width: 1
            }
            anchors.horizontalCenter: parent.horizontalCenter
        }

        TextField {
            id: passwordField
            width: 340
            placeholderText: "Password"
            echoMode: TextInput.Password
            color: "#F0E6FF"
            placeholderTextColor: "#A082C8"
            background: Rectangle {
                radius: 24
                color: "#2A144A"
                border.color: "#FF4DFF"
                border.width: 1
            }
            anchors.horizontalCenter: parent.horizontalCenter
            Keys.onReturnPressed: sddm.login(userField.text, passwordField.text, root.sessionIndex)
            Component.onCompleted: forceActiveFocus()
        }

        Button {
            id: loginButton
            text: "Enter"
            width: 340
            height: 48
            anchors.horizontalCenter: parent.horizontalCenter
            background: Rectangle {
                radius: 24
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#D81FD8" }
                    GradientStop { position: 1.0; color: "#A80FB4" }
                }
            }
            contentItem: Text {
                text: loginButton.text
                color: "white"
                font.pixelSize: 18
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            scale: hovered ? 1.06 : 1.0
            Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutCubic; easing.overshoot: 2.4 } }
            onClicked: sddm.login(userField.text, passwordField.text, root.sessionIndex)
        }

        Text {
            id: errorText
            color: "#FF5A78"
            font.pixelSize: 15
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 24
        spacing: 12
        Button {
            text: "Restart"
            onClicked: sddm.reboot()
        }
        Button {
            text: "Power Off"
            onClicked: sddm.powerOff()
        }
    }
}
