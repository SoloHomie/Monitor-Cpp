import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "qrc:/common"

Item {
    id: root
    z: 0

    property bool isWorking: stateManager.oneNetHumidity < stateManager.humidityTarget
    property bool isHovered: false

    objectName: "SolidHumidityFront"

    Rectangle {
        id: background
        color: DesignSystem.bgCard
        anchors.fill: parent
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

    ColumnLayout {
        id: columnLayout
        anchors.fill: parent
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingXl
        anchors.bottomMargin: DesignSystem.spacingXl
        spacing: DesignSystem.spacingXl

        RowLayout {
            id: headerRow
            Layout.fillWidth: true
            Layout.preferredHeight: 40

            Text {
                id: titleText
                text: qsTr("Humidity")
                font.pixelSize: DesignSystem.fontSizeXl
                font.bold: true
                color: DesignSystem.textPrimary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                id: statusContainer
                color: DesignSystem.withOpacity(isWorking ? DesignSystem.success : DesignSystem.danger, 0.15)
                radius: DesignSystem.radiusSm
                implicitWidth: statusText.implicitWidth + DesignSystem.spacingLg
                implicitHeight: statusText.implicitHeight + DesignSystem.spacingXs

                Text {
                    id: statusText
                    text: isWorking ? qsTr("Working") : qsTr("Standby")
                    font.pixelSize: DesignSystem.fontSizeSm
                    font.bold: true
                    color: isWorking ? DesignSystem.successLight : DesignSystem.dangerLight
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    anchors.centerIn: parent
                }
            }
        }

        Rectangle {
            id: iconContainer
            width: 90
            height: 90
            color: DesignSystem.bgElevated
            radius: DesignSystem.radiusLg
            border.width: 1
            border.color: DesignSystem.borderLight
            Layout.alignment: Qt.AlignHCenter

            Button {
                id: humidityIcon
                anchors.fill: parent
                icon.source: "qrc:/svg/common/土壤湿度.svg"
                icon.color: DesignSystem.primary
                icon.width: parent.width - 16
                icon.height: parent.height - 16
                icon.cache: false
                flat: true
                enabled: false
                background: Item { }
            }
        }

        Text {
            id: currentHumidityText
            objectName: "currentHumidityText"
            color: DesignSystem.primaryLight
            text: stateManager.oneNetHumidity + "%"
            font.pixelSize: 75
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            Layout.fillWidth: true
            Layout.preferredHeight: 90
        }

        Rectangle {
            id: targetContainer
            color: DesignSystem.bgElevated
            radius: DesignSystem.radiusSm
            border.width: 1
            border.color: DesignSystem.borderLight
            Layout.fillWidth: true
            Layout.preferredHeight: 50

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: DesignSystem.spacingMd
                anchors.rightMargin: DesignSystem.spacingMd

                Text {
                    text: qsTr("Target")
                    font.pixelSize: DesignSystem.fontSizeSm
                    color: DesignSystem.textMuted
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                Text {
                    id: targetHumidityText
                    objectName: "targetHumidityText"
                    text: stateManager.humidityTarget > 0 ? stateManager.humidityTarget + "%" : "--"
                    font.pixelSize: DesignSystem.fontSizeLg
                    color: DesignSystem.textPrimary
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }

        Item { Layout.fillHeight: true }

        Rectangle {
            id: humidityRange
            color: DesignSystem.bgElevated
            radius: DesignSystem.radiusXs
            border.width: 1
            border.color: DesignSystem.borderLight
            Layout.fillWidth: true
            Layout.preferredHeight: 10

            Rectangle {
                id: humidityIndicator
                color: stateManager.oneNetHumidity < 30 ? DesignSystem.danger : stateManager.oneNetHumidity < 50 ? DesignSystem.warning : DesignSystem.success
                height: parent.height
                width: parent.width * (stateManager.oneNetHumidity / 100)
                radius: DesignSystem.radiusXs
                Behavior on width {
                    NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
                }
            }
        }
    }
}