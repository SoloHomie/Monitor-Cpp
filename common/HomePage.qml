import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "qrc:/common"

Item {
    id: root
    z: 0

    Rectangle {
        id: background
        color: DesignSystem.bgMain
        anchors.fill: parent
        z: -1
    }

    Component.onCompleted: {
        rectangle3.exhaustChecked = stateManager.exhaustChecked
        rectangle3.pumpChecked = stateManager.pumpChecked
        rectangle3.lightChecked = stateManager.lightChecked
    }

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingXl
        anchors.bottomMargin: DesignSystem.spacingXl
        spacing: DesignSystem.spacingMd

        RowLayout {
            id: cardsRow
            Layout.fillWidth: true
            Layout.preferredHeight: 320
            spacing: DesignSystem.spacingMd

            Rectangle {
                id: rectangle
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight
                Layout.fillWidth: true
                Layout.fillHeight: true

                TemperatureCard {
                    anchors.fill: parent
                }
            }

            Rectangle {
                id: rectangle1
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight
                Layout.fillWidth: true
                Layout.fillHeight: true

                SolidHumidityCard {
                    anchors.fill: parent
                }
            }

            Rectangle {
                id: rectangle2
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight
                Layout.fillWidth: true
                Layout.fillHeight: true

                SolidLightCard {
                    anchors.fill: parent
                }
            }
        }

        ColumnLayout {
            id: manualModeSection
            Layout.fillWidth: true
            spacing: DesignSystem.spacingMd

            Text {
                id: manualModeTitle
                text: qsTr("手动模式")
                font.pixelSize: DesignSystem.fontSizeLg
                font.bold: true
                color: DesignSystem.primary
                Layout.fillWidth: true
            }

            Rectangle {
                id: rectangle3
                color: DesignSystem.bgCard
                radius: DesignSystem.radiusBase
                border.width: 1
                border.color: DesignSystem.borderLight
                Layout.fillWidth: true
                Layout.preferredHeight: 300

                property bool exhaustChecked: false
                property bool pumpChecked: false
                property bool lightChecked: false

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: DesignSystem.spacingLg
                    anchors.rightMargin: DesignSystem.spacingLg
                    anchors.topMargin: DesignSystem.spacingMd
                    anchors.bottomMargin: DesignSystem.spacingMd
                    spacing: DesignSystem.spacingSm

                    Rectangle {
                        id: exhaustItem
                        color: DesignSystem.bgElevated
                        radius: DesignSystem.radiusSm
                        border.width: 1
                        border.color: DesignSystem.borderLight
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: DesignSystem.spacingLg
                            anchors.rightMargin: DesignSystem.spacingLg
                            spacing: DesignSystem.spacingMd

                            Text {
                                text: qsTr("排风")
                                font.pixelSize: DesignSystem.fontSizeBase
                                color: DesignSystem.textPrimary
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            CustomSwitch {
                                id: exhaustSwitch
                                checked: rectangle3.exhaustChecked
                                Layout.alignment: Qt.AlignVCenter
                                onToggled: {
                                    rectangle3.exhaustChecked = checked
                                    stateManager.saveExhaustChecked(checked)
                                    console.log("排风状态:", checked)
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: pumpItem
                        color: DesignSystem.bgElevated
                        radius: DesignSystem.radiusSm
                        border.width: 1
                        border.color: DesignSystem.borderLight
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: DesignSystem.spacingLg
                            anchors.rightMargin: DesignSystem.spacingLg
                            spacing: DesignSystem.spacingMd

                            Text {
                                text: qsTr("水泵")
                                font.pixelSize: DesignSystem.fontSizeBase
                                color: DesignSystem.textPrimary
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            CustomSwitch {
                                id: pumpSwitch
                                checked: rectangle3.pumpChecked
                                Layout.alignment: Qt.AlignVCenter
                                onToggled: {
                                    rectangle3.pumpChecked = checked
                                    stateManager.savePumpChecked(checked)
                                    console.log("水泵状态:", checked)
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: lightItem
                        color: DesignSystem.bgElevated
                        radius: DesignSystem.radiusSm
                        border.width: 1
                        border.color: DesignSystem.borderLight
                        Layout.fillWidth: true
                        Layout.preferredHeight: 70

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: DesignSystem.spacingLg
                            anchors.rightMargin: DesignSystem.spacingLg
                            spacing: DesignSystem.spacingMd

                            Text {
                                text: qsTr("灯光")
                                font.pixelSize: DesignSystem.fontSizeBase
                                color: DesignSystem.textPrimary
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            CustomSwitch {
                                id: lightSwitch
                                checked: rectangle3.lightChecked
                                Layout.alignment: Qt.AlignVCenter
                                onToggled: {
                                    rectangle3.lightChecked = checked
                                    stateManager.saveLightChecked(checked)
                                    console.log("灯光状态:", checked)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}