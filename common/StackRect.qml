import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window 2.2

StackView {
    id: stackView

    initialItem: Item {
        anchors.fill: parent
        HomePage {
            anchors.fill: parent
        }
    }

    pushEnter: Transition {
        PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.OutCubic }
        PropertyAnimation { property: "x"; from: stackView.width * 0.2; to: 0; duration: 300; easing.type: Easing.OutCubic }
    }

    pushExit: Transition {
        PropertyAnimation { property: "opacity"; from: 1; to: 0; duration: 300; easing.type: Easing.OutCubic }
        PropertyAnimation { property: "x"; from: 0; to: -stackView.width * 0.2; duration: 300; easing.type: Easing.OutCubic }
    }

    popEnter: Transition {
        PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.OutCubic }
        PropertyAnimation { property: "x"; from: -stackView.width * 0.2; to: 0; duration: 300; easing.type: Easing.OutCubic }
    }

    popExit: Transition {
        PropertyAnimation { property: "opacity"; from: 1; to: 0; duration: 300; easing.type: Easing.OutCubic }
        PropertyAnimation { property: "x"; from: 0; to: stackView.width * 0.2; duration: 300; easing.type: Easing.OutCubic }
    }
}
