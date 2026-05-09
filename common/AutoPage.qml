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

    Text {
        id: debugText
        text: "日志数量: " + logModel.count
        font.pixelSize: DesignSystem.fontSizeBase
        color: DesignSystem.primary
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingXl
    }

    Rectangle {
        id: headerRect
        height: 80
        color: "transparent"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: debugText.bottom
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingLg

        property bool automationChecked: stateManager.automationChecked

        Component.onCompleted: {
            automationChecked = stateManager.automationChecked
            syncLogFromStateManager()
        }

        onAutomationCheckedChanged: {
            stateManager.automationChecked = automationChecked
        }

        RowLayout {
            anchors.fill: parent
            spacing: DesignSystem.spacingBase

            Text {
                text: qsTr("自动化")
                font.pixelSize: DesignSystem.fontSize2xl
                font.bold: true
                color: DesignSystem.primary
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            CustomSwitch {
                id: automationSwitch
                checked: headerRect.automationChecked
                Layout.alignment: Qt.AlignVCenter
                onToggled: {
                    headerRect.automationChecked = checked
                }
            }
        }
    }

    ListModel {
        id: logModel
    }

    Connections {
        target: stateManager

        function onLogMessage(message, isUser) {
            var now = new Date()
            var timeString = now.getHours().toString().padStart(2, '0') + ":" + now.getMinutes().toString().padStart(2, '0')
            logModel.append({
                message: message,
                isUser: isUser,
                timestamp: timeString
            })
            debugText.text = "日志数量: " + logModel.count
        }
    }

    function syncLogFromStateManager() {
        logModel.clear()
        for (var i = 0; i < stateManager.logModel.count; i++) {
            var item = stateManager.logModel.get(i)
            logModel.append(item)
        }
        debugText.text = "日志数量: " + logModel.count
    }

    Rectangle {
        id: listContainer
        color: DesignSystem.bgCard
        radius: DesignSystem.radiusBase
        border.width: 1
        border.color: DesignSystem.borderLight
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: headerRect.bottom
        anchors.bottom: parent.bottom
        anchors.leftMargin: DesignSystem.spacingXl
        anchors.rightMargin: DesignSystem.spacingXl
        anchors.topMargin: DesignSystem.spacingLg
        anchors.bottomMargin: DesignSystem.spacingXl

        ListView {
            id: logListView
            anchors.fill: parent
            anchors.margins: DesignSystem.spacingSm
            model: logModel
            spacing: DesignSystem.spacingSm
            clip: true

            delegate: Rectangle {
                id: delegateItem
                width: parent.width
                height: 90
                color: DesignSystem.bgElevated
                radius: DesignSystem.radiusSm
                border.width: 1
                border.color: DesignSystem.borderLight

                Column {
                    anchors.fill: parent
                    anchors.margins: DesignSystem.spacingBase
                    spacing: DesignSystem.spacingXs

                    Text {
                        text: message
                        font.pixelSize: DesignSystem.fontSizeSm
                        color: DesignSystem.textPrimary
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }

                    Text {
                        text: timestamp
                        font.pixelSize: DesignSystem.fontSizeXs
                        color: DesignSystem.primary
                    }
                }
            }

            onCountChanged: {
                debugText.text = "日志数量: " + logModel.count
                if (logModel.count > 0) {
                    positionViewAtEnd()
                }
            }
        }
    }
}