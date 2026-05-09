import QtQuick
import QtQuick.Controls
import Qt.labs.settings 1.0

Item {
    id: root
    z: 1

    property bool isFlipped: false

    Settings {
        id: settings
        category: "SolidHumidityCard"
    }

    Rectangle {
        id: cardContainer
        anchors.fill: parent
        color: "transparent"

        state: "front"
        states: [
            State {
                name: "front"
                PropertyChanges { target: frontItem; scale: 1; opacity: 1 }
                PropertyChanges { target: backItem; scale: 0.95; opacity: 0 }
            },
            State {
                name: "back"
                PropertyChanges { target: frontItem; scale: 0.95; opacity: 0 }
                PropertyChanges { target: backItem; scale: 1; opacity: 1 }
            }
        ]

        transitions: [
            Transition {
                from: "front"
                to: "back"
                NumberAnimation { properties: "scale,opacity"; duration: 300; easing.type: Easing.InOutQuad }
            },
            Transition {
                from: "back"
                to: "front"
                NumberAnimation { properties: "scale,opacity"; duration: 300; easing.type: Easing.InOutQuad }
            }
        ]

        SolidHumidityFront {
            id: frontItem
            anchors.fill: parent
        }

        SolidHumidityBack {
            id: backItem
            anchors.fill: parent
        }
    }

    MouseArea {
        id: cardArea
        anchors.fill: parent
        z: 10
        hoverEnabled: true
        propagateComposedEvents: true
        acceptedButtons: Qt.NoButton

        onEntered: {
            if (cardContainer.state === "front") {
                cardContainer.state = "back"
                root.isFlipped = true
            }
        }

        onExited: {
            if (cardContainer.state === "back") {
                cardContainer.state = "front"
                root.isFlipped = false
            }
        }
    }
}
