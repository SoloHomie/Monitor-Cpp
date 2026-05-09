import QtQuick
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.2
import "qrc:/common"

Rectangle {
    id: menuRect
    x: 276
    y: 0
    height: 64
    topRightRadius: DesignSystem.radiusLg
    color: DesignSystem.bgCard

    Button {
        id: closeBtn
        objectName: "closeButton"
        width: 64
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.rightMargin: 0
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        icon.source: "qrc:/svg/common/窗体-关闭.svg"
        icon.color: DesignSystem.textPrimary
        icon.cache: false
        flat: true
        hoverEnabled: true

        background: Rectangle {
            anchors.fill: parent
            topRightRadius: DesignSystem.radiusLg
            color: closeBtn.hovered ? DesignSystem.danger : "transparent"
        }
        onClicked: {
            Window.window.animateClose()
        }
    }

    Button {
        id: maxBtn
        objectName: "maximizeButton"
        width: 64
        anchors.right: closeBtn.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.rightMargin: 0
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        icon.source: "qrc:/svg/common/窗体-最大化.svg"
        icon.color: DesignSystem.textPrimary
        icon.cache: false
        flat: true
        hoverEnabled: true

        background: Rectangle {
            anchors.fill: parent
            color: maxBtn.hovered ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.1) : "transparent"
        }
        onClicked: {
            Window.window.animateMaximize()
        }
    }

    Button {
        id: minBtn
        objectName: "minimizeButton"
        width: 64
        anchors.right: maxBtn.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.rightMargin: 0
        anchors.topMargin: 0
        anchors.bottomMargin: 0
        icon.color: DesignSystem.textPrimary
        icon.cache: false
        icon.source: "qrc:/svg/common/窗体-最小化.svg"
        flat: true
        hoverEnabled: true

        background: Rectangle {
            anchors.fill: parent
            color: minBtn.hovered ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.1) : "transparent"
        }
        onClicked: {
            Window.window.animateMinimize()
        }
    }

    MouseArea {
        id: mouseArea
        anchors.left: parent.left
        anchors.right: avatarContainer.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.rightMargin: 0
        anchors.topMargin: 0
        hoverEnabled: false
        property point startPoint: Qt.point(0, 0)
        onPressed: function(mouse) {
            startPoint = Qt.point(mouse.x, mouse.y)
        }
        onPositionChanged: function(mouse) {
            let delta = Qt.point(mouse.x - startPoint.x, mouse.y - startPoint.y)
            Window.window.x += delta.x
            Window.window.y += delta.y
        }
    }

    Rectangle {
        id: avatarContainer
        width: 44
        height: 44
        color: "transparent"
        radius: 22
        anchors.right: minBtn.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.rightMargin: 10
        anchors.topMargin: 10
        anchors.bottomMargin: 10

        Rectangle {
            id: avatarBg
            anchors.fill: parent
            color: DesignSystem.primary
            radius: 22
        }

        Rectangle {
            id: avatarCircle
            width: 40
            height: 40
            anchors.centerIn: parent
            color: DesignSystem.bgCard
            radius: 20
            clip: true

            Text {
                anchors.fill: parent
                text: "?"
                font.pixelSize: 18
                font.bold: true
                color: DesignSystem.accentLegacy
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

            Connections {
                target: stateManager
                function onAvatarUrlChanged(url) {
                    if (url !== "") {
                        Qt.callLater(function() {
                            avatarCanvas.requestPaint()
                        }, 50)
                    }
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: 15
                height: 15
                color: "transparent"
                visible: avatarImage.status === Image.Loading

                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 1000
                    loops: Animation.Infinite
                }

                Rectangle {
                    width: 15
                    height: 3
                    radius: 2
                    color: DesignSystem.primary
                    y: 6
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 22
            color: "transparent"
            border.width: 1
            border.color: DesignSystem.primary
            opacity: 0.5
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                if (profilePop.visible) return
                profilePop.open()
            }
        }

        ProfilePop {
            id: profilePop
            x: -360
            y: parent.height + 10
        }
    }
}