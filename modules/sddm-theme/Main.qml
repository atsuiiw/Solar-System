import QtQuick
import Qt5Compat.GraphicalEffects

Item {
    id: root

    readonly property string textColor: "#ecf0f1"
    readonly property string mutedColor: "#88a9c9"
    readonly property string borderColor: "#2e3f52"
    readonly property string fillColor: "#141a24"
    readonly property string fontFamily: "JetBrains Mono"

    // Starts on the last user who logged in, else the first user SDDM lists.
    property string username: userModel.lastUser
    property string userLabel: username

    property date currentTime: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: "file://@wallpaper@"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    FastBlur {
        anchors.fill: parent
        source: wallpaper
        radius: 48
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: 0.45
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -120
        text: Qt.formatTime(root.currentTime, "hh:mm AP")
        color: root.textColor
        font.family: root.fontFamily
        font.pixelSize: 64
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -50
        text: Qt.formatDate(root.currentTime, "dddd, MMMM d")
        color: root.mutedColor
        font.family: root.fontFamily
        font.pixelSize: 20
    }

    Rectangle {
        id: passwordField
        width: 300
        height: 50
        radius: height / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 40
        color: root.fillColor
        opacity: 0.9
        border.width: 2
        border.color: failed ? "#c0392b" : root.borderColor

        property bool failed: false

        Behavior on border.color {
            ColorAnimation { duration: 200 }
        }

        Text {
            anchors.centerIn: parent
            text: "Enter Password"
            color: "#7f8c8d"
            font.family: root.fontFamily
            font.pixelSize: 16
            visible: passwordInput.text.length === 0
        }

        TextInput {
            id: passwordInput
            anchors.fill: parent
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            verticalAlignment: TextInput.AlignVCenter
            horizontalAlignment: TextInput.AlignHCenter
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: 18
            echoMode: TextInput.Password
            passwordCharacter: "•"
            clip: true

            Component.onCompleted: forceActiveFocus()

            Keys.onReturnPressed: root.doLogin()
            Keys.onEnterPressed: root.doLogin()
        }
    }

    function doLogin() {
        sddm.login(root.username, passwordInput.text, sessionModel.lastIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            passwordField.failed = true
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
            resetTimer.restart()
        }
        function onLoginSucceeded() {
            passwordField.opacity = 0
        }
    }

    Timer {
        id: resetTimer
        interval: 600
        onTriggered: passwordField.failed = false
    }

    // Closes the user list when clicking anywhere else.
    MouseArea {
        anchors.fill: parent
        visible: userList.visible
        onClicked: {
            userList.visible = false
            passwordInput.forceActiveFocus()
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 24
        spacing: 16

        // User picker: shows the selected user, click to choose another.
        Rectangle {
            id: userChip
            height: 36
            width: Math.min(userChipText.implicitWidth, 240) + 32
            radius: 18
            color: userList.visible ? root.fillColor : "transparent"
            border.width: 1
            border.color: root.borderColor

            Text {
                id: userChipText
                anchors.centerIn: parent
                width: Math.min(implicitWidth, 240)
                elide: Text.ElideMiddle
                text: root.userLabel + (userModel.count > 1 ? "  ▴" : "")
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 14
            }

            MouseArea {
                anchors.fill: parent
                enabled: userModel.count > 1
                onClicked: userList.visible = !userList.visible
            }

            Rectangle {
                id: userList
                visible: false
                anchors.bottom: parent.top
                anchors.bottomMargin: 8
                anchors.right: parent.right

                // Widest entry, so the popup fits the longest (capped) name.
                property real entryWidth: 0
                readonly property int entryHeight: 32
                readonly property int entrySpacing: 4

                // Capped to half the screen; scrolls (wheel or drag) beyond that.
                width: Math.max(entryWidth, parent.width) + 16
                height: Math.min(userColumn.height, root.height / 2) + 16
                radius: 12
                color: root.fillColor
                opacity: 0.95
                border.width: 1
                border.color: root.borderColor

                // Scroll the selected user into view whenever the list opens.
                onVisibleChanged: {
                    if (!visible)
                        return
                    for (var i = 0; i < userRepeater.count; i++) {
                        var item = userRepeater.itemAt(i)
                        if (item && item.userName === root.username) {
                            var y = item.y + item.height / 2 - userFlick.height / 2
                            userFlick.contentY = Math.max(0, Math.min(y, userFlick.contentHeight - userFlick.height))
                            break
                        }
                    }
                }

                Flickable {
                    id: userFlick
                    anchors.fill: parent
                    anchors.margins: 8
                    contentWidth: width
                    contentHeight: userColumn.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    // Thin scroll indicator, shown only when the list overflows.
                    Rectangle {
                        parent: userFlick
                        visible: userFlick.contentHeight > userFlick.height
                        anchors.right: parent.right
                        width: 3
                        radius: 1.5
                        color: root.mutedColor
                        opacity: 0.6
                        height: userFlick.visibleArea.heightRatio * userFlick.height
                        y: userFlick.visibleArea.yPosition * userFlick.height
                    }

                    Column {
                        id: userColumn
                        width: userFlick.width
                        spacing: userList.entrySpacing

                        Repeater {
                            id: userRepeater
                            model: userModel
                            delegate: Rectangle {
                                readonly property string userName: model.name
                                readonly property string label: model.realName ? model.realName : model.name
                                width: userColumn.width
                                height: userList.entryHeight
                                radius: 8
                                color: entryMouse.containsMouse ? root.borderColor : "transparent"

                                Component.onCompleted: {
                                    userList.entryWidth = Math.max(userList.entryWidth,
                                                                   Math.min(entryText.implicitWidth, 240) + 32)
                                    if (root.username === "" && index === 0)
                                        root.username = model.name
                                    if (root.username === model.name)
                                        root.userLabel = label
                                }

                                Text {
                                    id: entryText
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.leftMargin: 16
                                    anchors.rightMargin: 16
                                    text: parent.label
                                    elide: Text.ElideMiddle
                                    color: model.name === root.username ? root.textColor : root.mutedColor
                                    font.family: root.fontFamily
                                    font.pixelSize: 14
                                }

                                MouseArea {
                                    id: entryMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        root.username = model.name
                                        root.userLabel = parent.label
                                        userList.visible = false
                                        passwordInput.text = ""
                                        passwordInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Repeater {
            model: [
                { glyph: "⏻", action: function() { sddm.powerOff() }, enabled: sddm.canPowerOff },
                { glyph: "⟲", action: function() { sddm.reboot() }, enabled: sddm.canReboot },
                { glyph: "⏾", action: function() { sddm.suspend() }, enabled: sddm.canSuspend }
            ]
            delegate: Rectangle {
                width: 36
                height: 36
                radius: 18
                color: "transparent"
                border.width: 1
                border.color: root.borderColor
                visible: modelData.enabled

                Text {
                    anchors.centerIn: parent
                    text: modelData.glyph
                    color: root.textColor
                    font.pixelSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: modelData.action()
                }
            }
        }
    }
}
