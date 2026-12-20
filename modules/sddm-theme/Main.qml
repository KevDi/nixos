import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root
    width: 1024
    height: 768
    color: "#1a1b26"

    Image {
        anchors.fill: parent
        source: "login.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    function doLogin() {
        sddm.login(userField.text, passwordField.text, sessionModel.lastIndex)
    }

    Rectangle {
        anchors.centerIn: parent
        width: 360
        height: profileImage.visible ? 380 : 240
        radius: 16
        color: "#cc1a1b26"
        border.color: "#7aa2f7"
        border.width: 2

        Column {
            anchors.centerIn: parent
            spacing: 12

            Image {
                id: profileImage
                anchors.horizontalCenter: parent.horizontalCenter
                width: 112
                height: 112
                source: "profile.jpeg"
                fillMode: Image.PreserveAspectFit
                visible: userField.text === "kev"
            }

            TextField {
                id: userField
                width: 300
                placeholderText: "Benutzer"
                text: userModel.lastUser
                color: "#c0caf5"
                KeyNavigation.tab: passwordField
                background: Rectangle {
                    radius: 8
                    color: "#24283b"
                    border.color: userField.activeFocus ? "#bb9af7" : "#292e42"
                    border.width: 2
                }
            }

            TextField {
                id: passwordField
                width: 300
                placeholderText: "Passwort"
                echoMode: TextInput.Password
                color: "#c0caf5"
                focus: true
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                background: Rectangle {
                    radius: 8
                    color: "#24283b"
                    border.color: passwordField.activeFocus ? "#bb9af7" : "#292e42"
                    border.width: 2
                }
            }

            Button {
                width: 300
                text: "Anmelden"
                onClicked: root.doLogin()
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            passwordField.text = ""
            passwordField.forceActiveFocus()
        }
    }
}
