import QtQuick
import QtQuick.Controls
import "qrc:/common"

Item {
    id: root
    z: 1

    Rectangle {
        id: background
        color: DesignSystem.bgMain
        anchors.fill: parent
        z: -1
    }

    Rectangle {
        id: headerRect
        width: parent.width
        height: 80
        color: "transparent"
        anchors.top: parent.top

        Text {
            text: qsTr("通知")
            font.pixelSize: DesignSystem.fontSize2xl
            font.bold: true
            color: DesignSystem.primary
            anchors.left: parent.left
            anchors.leftMargin: DesignSystem.spacingXl
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    ListView {
        id: noticesListView
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: headerRect.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingMd
        anchors.bottomMargin: DesignSystem.spacingXl
        spacing: DesignSystem.spacingMd
        clip: true
        model: noticesModel

        delegate: Rectangle {
            id: noticeDelegate
            width: noticesListView.width
            height: 100
            color: DesignSystem.bgCard
            radius: DesignSystem.radiusBase
            border.width: 1
            border.color: DesignSystem.borderLight

            property color accentColor: noticeType === "warning" ? DesignSystem.warning : noticeType === "error" ? DesignSystem.danger : DesignSystem.success

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: {
                    noticeDelegate.color = DesignSystem.bgElevated
                    noticeDelegate.border.color = accentColor
                }
                onExited: {
                    noticeDelegate.color = DesignSystem.bgCard
                    noticeDelegate.border.color = DesignSystem.borderLight
                }
            }

            Column {
                id: noticeContent
                anchors.fill: parent
                anchors.leftMargin: DesignSystem.spacingMd
                anchors.rightMargin: DesignSystem.spacingMd
                anchors.topMargin: DesignSystem.spacingMd
                anchors.bottomMargin: DesignSystem.spacingMd
                spacing: DesignSystem.spacingSm

                Row {
                    id: titleRow
                    width: parent.width
                    spacing: DesignSystem.spacingBase

                    Rectangle {
                        width: 12
                        height: 12
                        color: accentColor
                        radius: 6
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        id: titleText
                        text: title
                        font.pixelSize: DesignSystem.fontSizeBase
                        font.bold: true
                        color: DesignSystem.textPrimary
                        width: parent.width - 80
                        elide: Text.ElideRight
                    }

                    Text {
                        text: time
                        font.pixelSize: DesignSystem.fontSizeXs
                        color: DesignSystem.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Text {
                    text: message
                    font.pixelSize: DesignSystem.fontSizeSm
                    color: DesignSystem.textSecondary
                    wrapMode: Text.WordWrap
                    width: parent.width
                }
            }
        }

        ListModel {
            id: noticesModel
        }

        ScrollBar.vertical: ScrollBar {
            id: scrollBar
            active: true
            hoverEnabled: true
            width: 6
            background: Rectangle {
                color: DesignSystem.bgElevated
                radius: 3
            }
            contentItem: Rectangle {
                color: DesignSystem.primary
                radius: 3
            }
        }
    }

    function addNotice(title, message, type) {
        var currentTime = new Date()
        var timeString = currentTime.getHours().toString().padStart(2, '0') + ":" +
                         currentTime.getMinutes().toString().padStart(2, '0')

        noticesModel.append({
            "title": title,
            "message": message,
            "time": timeString,
            "noticeType": type
        })

        Qt.callLater(function() {
            noticesListView.positionViewAtEnd()
        })
    }

    Component.onCompleted: {
        addNotice("系统启动", "AI监控系统已成功启动", "info")
        addNotice("温度异常", "室内温度超过设定阈值，当前温度：35°C", "warning")
        addNotice("设备状态", "水泵已正常运行", "info")
        addNotice("系统错误", "传感器连接失败，请检查设备", "error")
        addNotice("湿度提醒", "土壤湿度低于设定值，建议浇水", "warning")
    }
}