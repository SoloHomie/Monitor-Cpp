import QtQuick 2.15
import QtQuick.Controls 2.15
import "qrc:/common"

Item {
    id: toastItem
    width: 400
    height: messageTextComponent.implicitHeight + 80

    property string titleText: "Notification"
    property string message: ""

    Rectangle {
        id: toastRect
        color: DesignSystem.bgCard
        anchors.fill: parent
        radius: DesignSystem.radiusBase
        border.color: DesignSystem.borderDefault
        border.width: 1

        Column {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8

            Text {
                id: titleTextComponent
                text: toastItem.titleText
                color: DesignSystem.textPrimary
                font.pixelSize: DesignSystem.fontSizeBase
                font.bold: true
                width: parent.width
                elide: Text.ElideRight
            }

            Text {
                id: messageTextComponent
                text: toastItem.message
                color: DesignSystem.textSecondary
                font.pixelSize: DesignSystem.fontSizeSm
                wrapMode: Text.WordWrap
                width: parent.width
            }
        }
    }

    Timer {
        id: removeTimer
        interval: 3000
        onTriggered: {
            fadeOut.start()
        }
    }

    NumberAnimation {
        id: fadeIn
        target: toastItem; property: "opacity"; from: 0; to: 1; duration: DesignSystem.durationSlow; easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeOut
        target: toastItem; property: "opacity"; from: 1; to: 0; duration: DesignSystem.durationBase; easing.type: Easing.InCubic
        onFinished: {
            Qt.callLater(function() {
                toastItem.destroy()
            })
        }
    }

    Component.onCompleted: {
        opacity = 0
        fadeIn.start()
        removeTimer.start()
    }
}