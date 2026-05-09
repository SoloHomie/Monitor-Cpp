import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "qrc:/common"

Item {
    id: profileItem

    signal loginRequested()
    signal logoutRequested()

    property bool isLoggedIn: false
    property bool saveLoginInfo: false
    property string imagePath: ""
    property string userEmail: ""

    Component.onCompleted: {
        isLoggedIn = stateManager.isLoggedIn
        saveLoginInfo = stateManager.saveLoginInfo
        userEmail = logManager.getUserEmail()
    }

    Connections {
        target: logManager

        function onLoginSuccess(accessToken) {
            console.log("Login successful! Token:", accessToken)
            isLoggedIn = true
            stateManager.saveIsLoggedIn(true)
            loginStatus.text = "已登录"
        }

        function onLoginFailed(errorMessage) {
            console.log("Login failed:", errorMessage)
            isLoggedIn = false
            stateManager.saveIsLoggedIn(false)
            loginStatus.text = "登录失败"
        }

        function onAvatarUrlReady(avatarUrl) {
            console.log("Avatar URL ready:", avatarUrl)
            stateManager.saveAvatarUrl(avatarUrl)
        }

        function onUserEmailReady(email) {
            console.log("User Email ready:", email)
            userEmail = email
            stateManager.saveUserEmail(email)
            settingsManager.setUserEmail(email)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingXl
        anchors.bottomMargin: DesignSystem.spacingXl
        spacing: DesignSystem.spacingXl

        Rectangle {
            id: avatarContainer
            width: 140
            height: 140
            radius: 70
            Layout.alignment: Qt.AlignHCenter
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "#5865F2" }
                GradientStop { position: 1.0; color: "#7289DA" }
            }

            Rectangle {
                id: avatarInner
                anchors.centerIn: parent
                width: 130
                height: 130
                radius: 65
                color: DesignSystem.bgCard

                Rectangle {
                    id: avatarCircle
                    width: 120
                    height: 120
                    anchors.centerIn: parent
                    color: DesignSystem.bgElevated
                    radius: 60
                    clip: true

                    Text {
                        anchors.fill: parent
                        text: "?"
                        font.pixelSize: 60
                        font.bold: true
                        color: DesignSystem.primary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        visible: stateManager.avatarUrl === ""
                    }

                    Canvas {
                        id: avatarCanvas
                        anchors.fill: parent

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            if (avatarImage.status !== Image.Ready || stateManager.avatarUrl === "") {
                                return
                            }

                            ctx.save()
                            ctx.beginPath()
                            ctx.arc(width / 2, height / 2, width / 2, 0, Math.PI * 2)
                            ctx.clip()

                            ctx.drawImage(avatarImage, 0, 0, width, height)
                            ctx.restore()
                        }

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            source: stateManager.avatarUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            visible: false
                            onStatusChanged: {
                                avatarCanvas.requestPaint()
                            }

                            onSourceChanged: {
                                if (source !== "") {
                                    avatarCanvas.requestPaint()
                                }
                            }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        color: "transparent"
                        visible: avatarImage.status === Image.Loading

                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 1000
                            loops: Animation.Infinite
                        }

                        Rectangle {
                            width: 30
                            height: 6
                            radius: 3
                            color: DesignSystem.primary
                            y: 12
                        }
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: 70
                color: "transparent"
                border.width: 2
                border.color: DesignSystem.primary
                opacity: 0.3
            }
        }

        Text {
            id: loginStatus
            objectName: "loginStatusText"
            text: isLoggedIn ? "已登录" : "未登录"
            font.pixelSize: DesignSystem.fontSizeLg
            color: DesignSystem.primary
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
        }

        Text {
            id: emailStatus
            objectName: "emailStatusText"
            text: userEmail || ""
            font.pixelSize: DesignSystem.fontSizeSm
            color: DesignSystem.textMuted
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
            visible: userEmail !== ""
        }

        Button {
            id: discordLoginBtn
            objectName: "discordLoginButton"
            text: isLoggedIn ? "退出登录" : "Discord验证登录"
            font.pixelSize: DesignSystem.fontSizeBase
            font.bold: true
            Layout.fillWidth: true
            Layout.preferredHeight: DesignSystem.buttonHeightBase
            flat: true

            background: Rectangle {
                color: isLoggedIn ? DesignSystem.danger : "#7289da"
                radius: DesignSystem.radiusSm
            }

            contentItem: Text {
                text: discordLoginBtn.text
                color: DesignSystem.textPrimary
                font.pixelSize: DesignSystem.fontSizeBase
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            onClicked: {
                if (isLoggedIn) {
                    isLoggedIn = false
                    stateManager.saveIsLoggedIn(false)
                    stateManager.saveAvatarUrl("")
                    settingsManager.logout()
                    loginStatus.text = "未登录"
                } else {
                    logManager.discordLogin()
                }
            }
        }

        RowLayout {
            id: saveLoginLayout
            Layout.fillWidth: true
            Layout.preferredHeight: DesignSystem.buttonHeightBase

            Text {
                text: qsTr("保存登录信息")
                font.pixelSize: DesignSystem.fontSizeBase
                color: DesignSystem.primary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            CustomSwitch {
                id: saveLoginSwitch
                objectName: "saveLoginSwitch"
                checked: profileItem.saveLoginInfo
                onToggled: {
                    profileItem.saveLoginInfo = checked
                    stateManager.saveSaveLoginInfo(profileItem.saveLoginInfo)
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: DesignSystem.borderLight
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: DesignSystem.spacingSm

            Text {
                text: qsTr("账户设置")
                font.pixelSize: DesignSystem.fontSizeBase
                font.bold: true
                color: DesignSystem.primary
                Layout.fillWidth: true
            }

            Rectangle {
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusSm
                Layout.fillWidth: true
                Layout.preferredHeight: DesignSystem.buttonHeightBase

                Text {
                    text: qsTr("个人资料")
                    font.pixelSize: DesignSystem.fontSizeSm
                    color: DesignSystem.primary
                    anchors.left: parent.left
                    anchors.leftMargin: DesignSystem.spacingMd
                    anchors.verticalCenter: parent.verticalCenter
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        console.log("个人资料")
                    }
                }
            }

            Rectangle {
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusSm
                Layout.fillWidth: true
                Layout.preferredHeight: DesignSystem.buttonHeightBase

                Text {
                    text: qsTr("通知设置")
                    font.pixelSize: DesignSystem.fontSizeSm
                    color: DesignSystem.primary
                    anchors.left: parent.left
                    anchors.leftMargin: DesignSystem.spacingMd
                    anchors.verticalCenter: parent.verticalCenter
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        console.log("通知设置")
                    }
                }
            }
        }
    }
}