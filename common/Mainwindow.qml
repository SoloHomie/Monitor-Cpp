import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window 2.2
import "qrc:/common"

Window {
    id: mainWindow
    visible: true
    height: 1000
    width: 1500
    title: "Monitor"

    flags: Qt.Window | Qt.FramelessWindowHint
    color: "transparent"

    property real animationScale: 1.0
    property real animationOpacity: 1.0
    property int currentAction: 0

    NumberAnimation {
        id: fadeIn
        target: mainWindow
        property: "animationOpacity"
        from: 0.0
        to: 1.0
        duration: 200
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeOut
        target: mainWindow
        property: "animationOpacity"
        from: 1.0
        to: 0.0
        duration: 200
        easing.type: Easing.InCubic
        onFinished: {
            if (currentAction === 1) {
                mainWindow.close()
            } else if (currentAction === 2) {
                mainWindow.showMinimized()
                mainWindow.animationOpacity = 1
                mainWindow.animationScale = 1
            }
            currentAction = 0
        }
    }

    NumberAnimation {
        id: scaleIn
        target: mainWindow
        property: "animationScale"
        from: 0.9
        to: 1.0
        duration: 200
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: scaleOut
        target: mainWindow
        property: "animationScale"
        from: 1.0
        to: 0.9
        duration: 180
        easing.type: Easing.InCubic
    }

    NumberAnimation {
        id: maxAnimX
        target: mainWindow
        property: "x"
        to: 0
        duration: 200
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: maxAnimY
        target: mainWindow
        property: "y"
        to: 0
        duration: 200
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: maxAnimWidth
        target: mainWindow
        property: "width"
        to: 0
        duration: 200
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: maxAnimHeight
        target: mainWindow
        property: "height"
        to: 0
        duration: 200
        easing.type: Easing.OutCubic
    }

    Component.onCompleted: {
        fadeIn.start()
        scaleIn.start()
    }

    function animateClose() {
        currentAction = 1
        fadeOut.start()
        scaleOut.start()
    }

    function animateMinimize() {
        currentAction = 2
        fadeOut.start()
        scaleOut.start()
    }

    property bool isMaximized: false
    property real normalX: 0
    property real normalY: 0
    property real normalWidth: 1500
    property real normalHeight: 1000

    function animateMaximize() {
        if (!isMaximized) {
            normalX = mainWindow.x
            normalY = mainWindow.y
            normalWidth = mainWindow.width
            normalHeight = mainWindow.height
            isMaximized = true

            maxAnimX.to = 0
            maxAnimY.to = 0
            maxAnimWidth.to = Screen.desktopAvailableWidth
            maxAnimHeight.to = Screen.desktopAvailableHeight
            maxAnimX.start()
            maxAnimY.start()
            maxAnimWidth.start()
            maxAnimHeight.start()
        } else {
            isMaximized = false

            maxAnimX.to = normalX
            maxAnimY.to = normalY
            maxAnimWidth.to = normalWidth
            maxAnimHeight.to = normalHeight
            maxAnimX.start()
            maxAnimY.start()
            maxAnimWidth.start()
            maxAnimHeight.start()
        }
    }

    StateManager {
        id: stateManager
    }

    Connections {
        target: settingsManager
        function onShowToast(message, title) {
            showToast(message, title);
        }
    }

    property var toastList: []

    Item {
        id: toastContainer
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 30
        anchors.bottomMargin: 30
        width: 400
        height: 0
        z: 9999
    }

    function updateToastPositions() {
        var totalHeight = 0
        for (var i = 0; i < toastList.length; i++) {
            toastList[i].y = totalHeight
            totalHeight += toastList[i].height + 10
        }
        toastContainer.height = totalHeight
    }

    function showToast(messageText, titleText) {
        var component = Qt.createComponent("qrc:/common/Toast.qml")
        if (component.status === Component.Error) {
            console.log("Toast component error:", component.errorString())
            return
        }

        var toast = component.createObject(toastContainer, {
            "message": messageText,
            "titleText": titleText || "Notification"
        })

        if (toast) {
            toastList.push(toast)

            toast.Component.destruction.connect(function() {
                var idx = toastList.indexOf(toast)
                if (idx > -1) {
                    toastList.splice(idx, 1)
                    Qt.callLater(updateToastPositions)
                }
            })

            Qt.callLater(updateToastPositions)
            console.log("Toast created:", messageText)
        }
    }

    Item {
        id: animatedContent
        anchors.fill: parent
        opacity: mainWindow.animationOpacity

        transform: Scale {
            origin.x: animatedContent.width / 2
            origin.y: animatedContent.height / 2
            xScale: mainWindow.animationScale
            yScale: mainWindow.animationScale
        }

        Connections {
            target: settingsManager
            function onDarkModeEnabledChanged(enabled) {
                DesignSystem.isDarkMode = enabled
            }
        }

        Component.onCompleted: {
            DesignSystem.isDarkMode = settingsManager.darkModeEnabled
        }

        Rectangle {
            id: mainRectangle
            x: 0
            y: 0
            width: parent.width
            height: parent.height
            color: DesignSystem.bgMain
            radius: DesignSystem.radiusLg
            border.color: DesignSystem.borderDefault
            border.width: 1


            LeftRect{
                id: leftRect
                width: 276
                z: 1
                color: DesignSystem.bgCard
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: 1
                anchors.topMargin: 1
                anchors.bottomMargin: 1

                topLeftRadius: DesignSystem.radiusLg
                bottomLeftRadius: DesignSystem.radiusLg
            }

            MenuRect{
                id: menuRect
                width: 276
                height: 64
                z: 0
                anchors.left: leftRect.right
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 0
                anchors.rightMargin: 1
                anchors.topMargin: 1
            }

            StackRect {
                id: stackView
                anchors.left: leftRect.right
                anchors.right: parent.right
                anchors.top: menuRect.bottom
                anchors.bottom: parent.bottom
                anchors.leftMargin: DesignSystem.spacingMd
                anchors.rightMargin: DesignSystem.spacingMd
                anchors.topMargin: DesignSystem.spacingMd
                anchors.bottomMargin: DesignSystem.spacingMd

            }
        }
    }
}