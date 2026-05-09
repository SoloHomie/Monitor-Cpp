import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "qrc:/common"

Rectangle {
    id: leftRect

    property int currentIndex: 0
    property bool checked: false

    Text {
        id: text1
        x: 0
        y: 0
        width: 276
        height: 118
        text: qsTr("Monitor")
        font.pixelSize: 53
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.styleName: "Bold Italic"
        font.family: "Verdana"
        color: DesignSystem.accentLegacy
    }

    Rectangle {
        id: rectangle
        objectName: "homeNavButton"
        height: 70
        color: leftRect.currentIndex === 0 ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.2) : "transparent"
        radius: DesignSystem.radiusSm
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: text1.bottom
        anchors.leftMargin: 17
        anchors.rightMargin: 17
        anchors.topMargin: 20

        property bool checked: leftRect.currentIndex === 0

        Behavior on color{
            ColorAnimation {
                duration: DesignSystem.durationBase
            }
        }

        MouseArea{
            anchors.fill: parent
            anchors.bottomMargin: 0
            hoverEnabled: true
            onClicked: {
                leftRect.currentIndex = 0
                if(stackView.depth > 1) {
                    stackView.pop(stackView.initialItem)
                }
            }
        }

        RowLayout {
            id: rowLayout1
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 16
            Button {
                id: image
                width: 70
                height: 70
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 70
                Layout.preferredHeight: 70
                icon.source: "qrc:/svg/common/主页 (1).svg"
                icon.color: leftRect.currentIndex === 0 ? DesignSystem.primary : DesignSystem.textPrimary
                icon.width: 48
                icon.height: 48
                icon.cache: false
                flat: true
                enabled: false
                background: Item { }
            }

            Text {
                id: text2
                width: 177
                color: leftRect.currentIndex === 0 ? DesignSystem.primary : DesignSystem.accentLegacy
                text: qsTr("Home")
                font.pixelSize: DesignSystem.fontSizeLg
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                clip: false
                minimumPixelSize: 12
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.rowSpan: 1
                font.family: "Microsoft YaHei UI"
                Layout.preferredWidth: 160
                Layout.preferredHeight: 50
            }
        }
    }

    Rectangle {
        id: rectangle1
        objectName: "autoNavButton"
        height: 70
        color: leftRect.currentIndex === 1 ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.2) : "transparent"
        radius: DesignSystem.radiusSm
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: rectangle.bottom
        anchors.leftMargin: 17
        anchors.rightMargin: 17
        anchors.topMargin: 17

        property bool checked: leftRect.currentIndex === 1

        Behavior on color{
            ColorAnimation {
                duration: DesignSystem.durationBase
            }
        }

        MouseArea{
            anchors.fill: parent
            anchors.bottomMargin: 0
            hoverEnabled: true
            onClicked: {
                leftRect.currentIndex = 1
                if(stackView.depth > 1) {
                    stackView.pop(stackView.initialItem)
                }
                var component = Qt.createComponent("qrc:/common/AutoPage.qml")
                if(component.status === Component.Ready) {
                    stackView.push(component)
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 16
            Button {
                width: 70
                height: 70
                Layout.preferredWidth: 70
                Layout.preferredHeight: 70
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon.source: "qrc:/svg/common/人工智能.svg"
                icon.color: leftRect.currentIndex === 1 ? DesignSystem.primary : DesignSystem.textPrimary
                icon.width: 48
                icon.height: 48
                icon.cache: false
                flat: true
                enabled: false
                background: Item { }
            }

            Text {
                width: 177
                color: leftRect.currentIndex === 1 ? DesignSystem.primary : DesignSystem.accentLegacy
                text: qsTr("Auto")
                font.pixelSize: DesignSystem.fontSizeLg
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                minimumPixelSize: 12
                font.family: "Microsoft YaHei UI"
                clip: false
                Layout.rowSpan: 1
                Layout.preferredWidth: 160
                Layout.preferredHeight: 50
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }

    Rectangle {
        id: rectangle2
        objectName: "settingsNavButton"
        height: 70
        color: leftRect.currentIndex === 3 ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.2) : "transparent"
        radius: DesignSystem.radiusSm
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 17
        anchors.rightMargin: 17
        anchors.bottomMargin: 17

        property bool checked: leftRect.currentIndex === 3

        Behavior on color{
            ColorAnimation {
                duration: DesignSystem.durationBase
            }
        }

        MouseArea{
            anchors.fill: parent
            anchors.bottomMargin: 0
            hoverEnabled: true
            onClicked: {
                leftRect.currentIndex = 3
                stackView.pop(stackView.initialItem)
                stackView.push("qrc:/common/SettingsPage.qml")
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 16
            Button {
                width: 70
                height: 70
                Layout.preferredWidth: 70
                Layout.preferredHeight: 70
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon.source: "qrc:/svg/common/设置.svg"
                icon.color: leftRect.currentIndex === 3 ? DesignSystem.primary : DesignSystem.textPrimary
                icon.width: 48
                icon.height: 48
                icon.cache: false
                flat: true
                enabled: false
                background: Item { }
            }

            Text {
                width: 177
                color: leftRect.currentIndex === 3 ? DesignSystem.primary : DesignSystem.accentLegacy
                text: qsTr("Settings")
                font.pixelSize: DesignSystem.fontSizeLg
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                minimumPixelSize: 12
                font.family: "Microsoft YaHei UI"
                clip: false
                Layout.rowSpan: 1
                Layout.preferredWidth: 160
                Layout.preferredHeight: 50
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }

    Rectangle {
        id: rectangle3
        objectName: "noticesNavButton"
        height: 70
        color: leftRect.currentIndex === 2 ? DesignSystem.withOpacity(DesignSystem.textPrimary, 0.2) : "transparent"
        radius: DesignSystem.radiusSm
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: rectangle1.bottom
        anchors.leftMargin: 17
        anchors.rightMargin: 17
        anchors.topMargin: 17

        property bool checked: leftRect.currentIndex === 2

        Behavior on color{
            ColorAnimation {
                duration: DesignSystem.durationBase
            }
        }

        MouseArea{
            anchors.fill: parent
            anchors.leftMargin: 0
            anchors.rightMargin: 0
            anchors.topMargin: 0
            anchors.bottomMargin: 0
            hoverEnabled: true
            onClicked: {
                leftRect.currentIndex = 2
                if(stackView.depth > 1) {
                    stackView.pop(stackView.initialItem)
                }
                var component = Qt.createComponent("qrc:/common/NoticesPage.qml")
                if(component.status === Component.Ready) {
                    stackView.push(component)
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 16
            Button {
                width: 70
                height: 70
                Layout.preferredWidth: 70
                Layout.preferredHeight: 70
                Layout.fillWidth: true
                Layout.fillHeight: true
                icon.source: "qrc:/svg/common/notices.svg"
                icon.color: leftRect.currentIndex === 2 ? DesignSystem.primary : DesignSystem.textPrimary
                icon.width: 48
                icon.height: 48
                icon.cache: false
                flat: true
                enabled: false
                background: Item { }
            }

            Text {
                width: 177
                color: leftRect.currentIndex === 2 ? DesignSystem.primary : DesignSystem.accentLegacy
                text: qsTr("Notices")
                font.pixelSize: DesignSystem.fontSizeLg
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                minimumPixelSize: 12
                font.family: "Microsoft YaHei UI"
                clip: false
                Layout.rowSpan: 1
                Layout.preferredWidth: 160
                Layout.preferredHeight: 50
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}