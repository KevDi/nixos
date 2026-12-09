import QtQuick 2.15
import SddmComponents 2.0

Rectangle {
    width: 1024
    height: 768
    color: "#1a1b26"

    Image {
        anchors.fill: parent
        source: "login.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    function doLogin() {
        sddm.login(user.text, password.text, sessionModel.lastIndex)
    }

    Rectangle {
        anchors.centerIn: parent
        width: 360
        height: 230
        radius: 16
        color: "#cc1a1b26"
        border.color: "#7aa2f7"
        border.width: 2

        Column {
            anchors.centerIn: parent
            spacing: 12

            TextBox {
                id: user
                width: 300
                text: userModel.lastUser
                KeyNavigation.tab: password
            }

            PasswordBox {
                id: password
                width: 300
                focus: true
                Keys.onReturnPressed: doLogin()
            }

            Button {
                text: "Anmelden"
                width: 300
                onClicked: doLogin()
            }
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            password.focus = true
        }
    }
}
