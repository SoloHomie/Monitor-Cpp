import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "qrc:/common"

Rectangle {
    id: switchContainer
    width: DesignSystem.switchWidth
    height: DesignSystem.switchHeight
    color: checked ? DesignSystem.successDark : DesignSystem.bgElevated
    radius: DesignSystem.switchHeight / 2
    border.width: 1
    border.color: checked ? DesignSystem.success : DesignSystem.borderDefault

    property bool checked: false
    signal toggled()

    Rectangle {
        id: handle
        color: "#ffffff"
        radius: (DesignSystem.switchHeight - 8) / 2
        width: DesignSystem.switchHeight - 8
        height: DesignSystem.switchHeight - 8
        y: 4
        x: checked ? (DesignSystem.switchWidth - DesignSystem.switchHeight + 4) : 4
        Behavior on x {
            NumberAnimation { duration: DesignSystem.durationBase; easing.type: Easing.InOutQuad }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            checked = !checked
            switchContainer.toggled()
        }
    }
}