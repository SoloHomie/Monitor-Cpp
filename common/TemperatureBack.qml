import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings 1.0
import "qrc:/common"

Item {
    id: root
    z: 0

    property real currentTemperature: stateManager.oneNetTemp
    property bool isHovered: false

    Settings {
        id: settings
        category: "TemperatureSettings"
    }

    Rectangle {
        anchors.fill: parent
        color: DesignSystem.bgCard
        radius: DesignSystem.radiusMd
        border.width: 1
        border.color: isHovered ? DesignSystem.primary : DesignSystem.borderDefault
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: isHovered = true
        onExited: isHovered = false
    }

    Rectangle {
        id: headerBg
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 70
        color: DesignSystem.bgElevated
        radius: DesignSystem.radiusMd
        border.width: 1
        border.color: DesignSystem.borderLight

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: DesignSystem.spacingXl
            anchors.rightMargin: DesignSystem.spacingXl
            anchors.topMargin: DesignSystem.spacingSm
            anchors.bottomMargin: DesignSystem.spacingSm

            Text {
                id: title
                text: qsTr("🌡️ Temperature")
                font.pixelSize: DesignSystem.fontSizeXl
                font.bold: true
                color: DesignSystem.primaryLight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: qsTr("Settings")
                font.pixelSize: DesignSystem.fontSizeSm
                color: DesignSystem.textMuted
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    ColumnLayout {
        id: columnLayout
        anchors.top: headerBg.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingMd
        anchors.bottomMargin: DesignSystem.spacingXl

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 30

            Rectangle {
                width: 10
                height: 10
                radius: 5
                color: DesignSystem.success
            }

            Text {
                text: qsTr("Live Data")
                font.pixelSize: DesignSystem.fontSizeXs
                color: DesignSystem.textMuted
                Layout.leftMargin: DesignSystem.spacingXs
            }
        }

        RowLayout {
            id: currentTempLayout
            Layout.fillWidth: true
            Layout.preferredHeight: 60

            Text {
                text: qsTr("Current:")
                font.pixelSize: DesignSystem.fontSizeBase
                color: DesignSystem.textSecondary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                color: DesignSystem.bgElevated
                radius: DesignSystem.radiusSm
                border.width: 1
                border.color: DesignSystem.borderDefault
                Layout.preferredWidth: 100
                Layout.preferredHeight: 40

                Text {
                    anchors.centerIn: parent
                    text: stateManager.oneNetTemp.toFixed(1)
                    font.pixelSize: DesignSystem.fontSizeLg
                    font.bold: true
                    color: DesignSystem.textPrimary
                }
            }

            Text {
                text: qsTr("℃")
                font.pixelSize: DesignSystem.fontSizeLg
                color: DesignSystem.textSecondary
                Layout.preferredWidth: 30
                Layout.alignment: Qt.AlignVCenter
            }
        }

        RowLayout {
            id: targetTempLayout
            Layout.fillWidth: true
            Layout.preferredHeight: 60

            Text {
                text: qsTr("Target:")
                font.pixelSize: DesignSystem.fontSizeBase
                color: DesignSystem.textSecondary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            TextField {
                id: targetTempField
                objectName: "targetTempField"
                font.pixelSize: DesignSystem.fontSizeLg
                color: DesignSystem.textPrimary
                placeholderText: ""
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                background: Rectangle {
                    color: DesignSystem.bgElevated
                    radius: DesignSystem.radiusSm
                    border.width: 1
                    border.color: targetTempField.activeFocus ? DesignSystem.primary : DesignSystem.borderDefault
                }
                Layout.preferredWidth: 100
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: qsTr("℃")
                font.pixelSize: DesignSystem.fontSizeLg
                color: DesignSystem.textSecondary
                Layout.preferredWidth: 30
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Item { Layout.fillHeight: true }

        RowLayout {
            id: buttonLayout
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            Layout.alignment: Qt.AlignRight

            Rectangle {
                id: resetButton
                objectName: "resetButton"
                Layout.preferredWidth: 100
                Layout.preferredHeight: 40
                radius: DesignSystem.radiusSm
                color: resetMouseArea.pressed ? DesignSystem.bgPressed : (resetMouseArea.containsMouse ? DesignSystem.bgHover : DesignSystem.bgElevated)
                border.width: 1
                border.color: resetMouseArea.containsMouse ? DesignSystem.primary : DesignSystem.borderDefault

                Behavior on color {
                    ColorAnimation { duration: DesignSystem.durationFast }
                }

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Clear")
                    font.pixelSize: DesignSystem.fontSizeBase
                    font.bold: true
                    color: resetMouseArea.containsMouse ? DesignSystem.textPrimary : DesignSystem.textSecondary
                }

                MouseArea {
                    id: resetMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        targetTempField.text = ""
                        stateManager.setTemperatureTarget(0)
                        stateManager.sendAllDeviceProperties()
                        stateManager.showToast("Temperature field cleared")
                    }
                }
            }

            Rectangle {
                id: applyButton
                objectName: "applyButton"
                Layout.preferredWidth: 100
                Layout.preferredHeight: 40
                Layout.leftMargin: DesignSystem.spacingSm
                radius: DesignSystem.radiusSm
                color: applyMouseArea.pressed ? DesignSystem.primaryPressed : (applyMouseArea.containsMouse ? DesignSystem.primary : DesignSystem.primaryDark)
                border.width: 1
                border.color: applyMouseArea.containsMouse ? DesignSystem.primaryLight : DesignSystem.primary

                Behavior on color {
                    ColorAnimation { duration: DesignSystem.durationFast }
                }

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Apply")
                    font.pixelSize: DesignSystem.fontSizeBase
                    font.bold: true
                    color: applyMouseArea.containsMouse ? DesignSystem.textPrimary : DesignSystem.primaryLight
                }

                MouseArea {
                    id: applyMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        let value = parseFloat(targetTempField.text)
                        if (!isNaN(value) && value > 0) {
                            stateManager.setTemperatureTarget(value)
                            stateManager.sendAllDeviceProperties()
                            stateManager.showToast("Temperature: " + value.toFixed(1) + "℃ applied")
                        } else {
                            stateManager.showToast("Please enter a valid temperature")
                        }
                    }
                }
            }
        }
    }
}