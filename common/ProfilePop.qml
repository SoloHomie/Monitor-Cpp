import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window 2.15
import "qrc:/common"

Popup{
    id: profilePop
    width: 400
    height: 600
    closePolicy: Qt.Popup.NoAutoClose
    modal: false
    dim: false

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: DesignSystem.durationSlow }
        NumberAnimation { property: "y"; from: 50; to: 70; duration: DesignSystem.durationSlow; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: DesignSystem.durationBase }
        NumberAnimation { property: "y"; from: 70; to: 50; duration: DesignSystem.durationBase; easing.type: Easing.InCubic }
    }

    background: Rectangle{
        color: DesignSystem.bgMain
        radius: DesignSystem.radiusBase
        border.width: 1
        border.color: DesignSystem.borderLight
    }

    Profile{
        id: profileItem
        anchors.fill: parent
    }
}