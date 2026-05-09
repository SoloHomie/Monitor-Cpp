import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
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
            text: qsTr("设置")
            font.pixelSize: DesignSystem.fontSize2xl
            font.bold: true
            color: DesignSystem.primary
            anchors.left: parent.left
            anchors.leftMargin: DesignSystem.spacingXl
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    ScrollView {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: headerRect.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingMd
        anchors.bottomMargin: DesignSystem.spacingXl

        ColumnLayout {
            id: settingsContent
            spacing: DesignSystem.spacingXl
            width: parent.width

            Rectangle {
                id: notificationSettings
                Layout.fillWidth: true
                height: 200
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: DesignSystem.spacingMd
                    spacing: DesignSystem.spacingBase

                    Text {
                        text: qsTr("通知设置")
                        font.pixelSize: DesignSystem.fontSizeLg
                        font.bold: true
                        color: DesignSystem.primary
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("启用通知")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                        }

                        CustomSwitch {
                            id: notificationSwitch
                            checked: settingsManager.notificationEnabled
                            onToggled: {
                                settingsManager.notificationEnabled = checked
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("声音提醒")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                        }

                        CustomSwitch {
                            id: soundSwitch
                            checked: settingsManager.soundEnabled
                            onToggled: {
                                settingsManager.soundEnabled = checked
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("Discord邮箱:")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                        }

                        Text {
                            Layout.fillWidth: true
                            text: settingsManager.isDiscordLinked ? settingsManager.userEmail : "--"
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: settingsManager.isDiscordLinked ? DesignSystem.success : DesignSystem.textMuted
                        }
                    }
                }
            }

            Rectangle {
                id: systemSettings
                Layout.fillWidth: true
                height: 200
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: DesignSystem.spacingMd
                    spacing: DesignSystem.spacingBase

                    Text {
                        text: qsTr("系统设置")
                        font.pixelSize: DesignSystem.fontSizeLg
                        font.bold: true
                        color: DesignSystem.primary
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("开机自启")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                        }

                        CustomSwitch {
                            id: startupSwitch
                            checked: settingsManager.startupEnabled
                            onToggled: {
                                settingsManager.startupEnabled = checked
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("关闭应用后显示于托盘")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        CustomSwitch {
                            id: traySwitch
                            checked: settingsManager.trayEnabled
                            onToggled: {
                                settingsManager.trayEnabled = checked
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("管理员启动")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                        }

                        CustomSwitch {
                            id: adminSwitch
                            checked: settingsManager.adminEnabled
                            onToggled: {
                                settingsManager.adminEnabled = checked
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: appearanceSettings
                Layout.fillWidth: true
                height: 100
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: DesignSystem.spacingMd
                    spacing: DesignSystem.spacingBase

                    Text {
                        text: qsTr("外观设置")
                        font.pixelSize: DesignSystem.fontSizeLg
                        font.bold: true
                        color: DesignSystem.primary
                    }

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("深色模式")
                            font.pixelSize: DesignSystem.fontSizeSm
                            color: DesignSystem.textPrimary
                            Layout.fillWidth: true
                        }

                        CustomSwitch {
                            id: darkModeSwitch
                            checked: settingsManager.darkModeEnabled
                            onToggled: {
                                settingsManager.darkModeEnabled = checked
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: aboutSettings
                Layout.fillWidth: true
                height: 120
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: DesignSystem.spacingMd
                    spacing: DesignSystem.spacingSm

                    Text {
                        text: qsTr("关于")
                        font.pixelSize: DesignSystem.fontSizeLg
                        font.bold: true
                        color: DesignSystem.primary
                    }

                    Text {
                        text: "Monitor v1.0.0"
                        font.pixelSize: DesignSystem.fontSizeSm
                        color: DesignSystem.textPrimary
                    }

                    Text {
                        text: "智能农业大棚监控系统"
                        font.pixelSize: DesignSystem.fontSizeXs
                        color: DesignSystem.primary
                    }
                }
            }
        }
    }
}