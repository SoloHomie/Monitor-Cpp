import QtQuick
import QtQuick.Controls
import Qt.labs.settings 1.0

Item {
    id: stateManager
    z: 1000

    Settings {
        id: settings
        category: "AppState"
    }

    property ListModel logModel: ListModel {
        id: logModel

        onCountChanged: {
            console.log("LogModel count changed:", count)
        }
    }

    function addLogMessageToModel(text, isUser) {
        var currentTime = new Date()
        var timeStr = currentTime.getHours().toString().padStart(2, '0') + ":" +
                     currentTime.getMinutes().toString().padStart(2, '0')

        console.log("Adding log message:", text)
        logModel.append({
            "message": text,
            "isUser": isUser,
            "timestamp": timeStr
        })
    }

    function clearLogMessages() {
        logModel.clear()
    }

    signal logMessage(string message, bool isUser)

    property int oneNetTemp: 0
    property int oneNetHumidity: 0
    property int oneNetLux: 0
    property bool oneNetLed: false
    property bool oneNetPump: false
    property bool oneNetFans: false
    property int oneNetMode: 0
    property int oneNetTempMax: 0
    property int oneNetLightMin: 0
    property int oneNetSoilMin: 0

    Timer {
        id: refreshTimer
        interval: 5000
        repeat: true
        onTriggered: {
            oneNetApi.queryDeviceProperties()
        }
    }

    Connections {
        target: oneNetApi

        function onDataUpdated() {
            oneNetTemp = oneNetApi.getTemp()
            oneNetHumidity = oneNetApi.getHumidity()
            oneNetLux = oneNetApi.getLux()
            oneNetLed = oneNetApi.getLed()
            oneNetPump = oneNetApi.getPump()
            oneNetFans = oneNetApi.getFans()
            oneNetMode = oneNetApi.getMode()
            oneNetTempMax = oneNetApi.getTempMax()
            oneNetLightMin = oneNetApi.getLightMin()
            oneNetSoilMin = oneNetApi.getSoilMin()

            console.log("OneNet Data Updated:")
            console.log("  Temp:", oneNetTemp)
            console.log("  Humidity:", oneNetHumidity)
            console.log("  Lux:", oneNetLux)
            console.log("  LED:", oneNetLed)
            console.log("  Pump:", oneNetPump)
            console.log("  Fans:", oneNetFans)
            console.log("  Mode:", oneNetMode)

            settingsManager.checkAndNotify(oneNetTemp, temperatureTarget, oneNetHumidity, humidityTarget, oneNetLux, lightTarget)
        }

        function onErrorOccurred(error) {
            console.log("OneNet Error:", error)
        }
    }

    Connections {
        target: sparkAI

        function onAiResponseReceived(response) {
            console.log("SparkAI Response:", response)
            showToast("AI: " + response)
            addLogMessageToModel("AI: " + response, false)
            logMessage("AI: " + response, false)
        }

        function onErrorOccurred(error) {
            console.log("SparkAI Error:", error)
            addLogMessageToModel("AI错误: " + error, false)
            logMessage("AI错误: " + error, false)
            // API调用失败时使用本地分析
            analyzeEnvironment()
        }

        function onRequestAnalysis() {
            console.log("SparkAI请求分析数据")
            // 调用真实星火API
            sparkAI.callAI(oneNetTemp, oneNetHumidity, oneNetLux,
                         temperatureTarget > 0 ? temperatureTarget : 0,
                         humidityTarget > 0 ? humidityTarget : 0,
                         lightTarget > 0 ? lightTarget : 0)
        }

        function onSendToDevice(temp, humidity, light) {
            sendDevice(temp, humidity, light)
        }
    }

    function addLogMessage(msg) {
        console.log("[AI LOG]", msg)
        addLogMessageToModel("[LOG] " + msg, false)
        logMessage("[LOG] " + msg, false)
    }

    function analyzeEnvironment() {
        var tempTarget = -1
        var humidityTarget = -1
        var lightTarget = -1

        var logMsg = "开始分析环境数据: "
        logMsg += "温度=" + oneNetTemp + "℃, "
        logMsg += "湿度=" + oneNetHumidity + "%, "
        logMsg += "光照=" + oneNetLux + "lux"
        addLogMessage(logMsg)

        if (oneNetTemp > 32) {
            tempTarget = 28
            addLogMessage("温度过高 (" + oneNetTemp + "℃ > 32℃)，设置目标温度: " + tempTarget + "℃")
        } else if (oneNetTemp > 30) {
            tempTarget = 26
            addLogMessage("温度较高 (" + oneNetTemp + "℃ > 30℃)，设置目标温度: " + tempTarget + "℃")
        } else if (oneNetTemp < 18) {
            tempTarget = 25
            addLogMessage("温度过低 (" + oneNetTemp + "℃ < 18℃)，设置目标温度: " + tempTarget + "℃")
        } else if (oneNetTemp < 20) {
            tempTarget = 23
            addLogMessage("温度略低 (" + oneNetTemp + "℃ < 20℃)，设置目标温度: " + tempTarget + "℃")
        } else {
            addLogMessage("温度正常 (" + oneNetTemp + "℃)，保持当前设置")
        }

        if (oneNetHumidity < 40) {
            humidityTarget = 60
            addLogMessage("湿度过低 (" + oneNetHumidity + "% < 40%)，设置目标湿度: " + humidityTarget + "%")
        } else if (oneNetHumidity < 50) {
            humidityTarget = 65
            addLogMessage("湿度略低 (" + oneNetHumidity + "% < 50%)，设置目标湿度: " + humidityTarget + "%")
        } else if (oneNetHumidity > 85) {
            humidityTarget = 70
            addLogMessage("湿度过高 (" + oneNetHumidity + "% > 85%)，设置目标湿度: " + humidityTarget + "%")
        } else if (oneNetHumidity > 80) {
            humidityTarget = 75
            addLogMessage("湿度略高 (" + oneNetHumidity + "% > 80%)，设置目标湿度: " + humidityTarget + "%")
        } else {
            addLogMessage("湿度正常 (" + oneNetHumidity + "%)，保持当前设置")
        }

        if (oneNetLux < 200) {
            lightTarget = 70
            addLogMessage("光照过低 (" + oneNetLux + "lux < 200lux)，设置目标光照强度: " + lightTarget + "%")
        } else if (oneNetLux < 300) {
            lightTarget = 60
            addLogMessage("光照略低 (" + oneNetLux + "lux < 300lux)，设置目标光照强度: " + lightTarget + "%")
        } else if (oneNetLux > 900) {
            lightTarget = 30
            addLogMessage("光照过高 (" + oneNetLux + "lux > 900lux)，设置目标光照强度: " + lightTarget + "%")
        } else if (oneNetLux > 800) {
            lightTarget = 40
            addLogMessage("光照略高 (" + oneNetLux + "lux > 800lux)，设置目标光照强度: " + lightTarget + "%")
        } else {
            addLogMessage("光照正常 (" + oneNetLux + "lux)，保持当前设置")
        }

        if (tempTarget > 0 || humidityTarget > 0 || lightTarget > 0) {
            addLogMessage("AI分析完成，准备调整目标值")
            sendDevice(tempTarget, humidityTarget, lightTarget)
        } else {
            addLogMessage("当前环境适宜，无需调整目标值")
        }
    }

    function sendDevice(temp, humidity, light) {
        var changes = []

        if (temp > 0) {
            var safeTemp = Math.max(0, Math.min(100, temp))
            if (safeTemp !== temperatureTarget) {
                changes.push("温度: " + (temperatureTarget > 0 ? temperatureTarget : "无") + "℃ → " + safeTemp + "℃")
                temperatureTarget = safeTemp
            }
        }

        if (humidity > 0) {
            var safeHumidity = Math.max(0, Math.min(100, humidity))
            if (safeHumidity !== humidityTarget) {
                changes.push("湿度: " + (humidityTarget > 0 ? humidityTarget : "无") + "% → " + safeHumidity + "%")
                humidityTarget = safeHumidity
            }
        }

        if (light > 0) {
            var safeLight = Math.max(0, Math.min(100, light))
            if (safeLight !== lightTarget) {
                changes.push("光照强度: " + (lightTarget > 0 ? lightTarget : "无") + "% → " + safeLight + "%")
                lightTarget = safeLight
            }
        }

        if (changes.length > 0) {
            var logMsg = "应用目标值调整: " + changes.join(", ")
            addLogMessage(logMsg)
            showToast(logMsg)
            sendAllDeviceProperties()
        } else {
            addLogMessage("目标值无变化，不执行操作")
        }
    }

    Component.onCompleted: {
        refreshTimer.start()
        console.log("StateManager初始化完成")
        
        var now = new Date()
        var timeStr = now.getHours().toString().padStart(2, '0') + ":" + now.getMinutes().toString().padStart(2, '0')
        
        addLogMessageToModel("AI系统已启动", false)
        addLogMessageToModel("打开自动化开关后，AI将根据环境数据自动调整目标值", false)
    }

    property bool exhaustChecked: settings.value("exhaustChecked", false)
    property bool pumpChecked: settings.value("pumpChecked", false)
    property bool lightChecked: settings.value("lightChecked", false)

    property bool notificationEnabled: settings.value("notificationEnabled", true)
    property bool soundEnabled: settings.value("soundEnabled", true)
    property bool startupEnabled: settings.value("startupEnabled", false)
    property bool trayEnabled: settings.value("trayEnabled", true)
    property bool adminEnabled: settings.value("adminEnabled", false)
    property bool darkModeEnabled: settings.value("darkModeEnabled", true)

    property bool automationChecked: settings.value("automationChecked", false)
    property bool automationStarted: false

    onAutomationCheckedChanged: {
        if (automationChecked && !automationStarted) {
            automationStarted = true
            sparkAI.start()
            addLogMessage("自动化系统已启动")
            logMessage("自动化系统已启动", false)

            Qt.callLater(function() {
                sparkAI.requestAnalysis()
            })

            automationToastTimer.restart()
        } else if (!automationChecked && automationStarted) {
            automationStarted = false
            sparkAI.stop()
            addLogMessage("自动化系统已停止")
            logMessage("自动化系统已停止", false)

            automationToastTimer.restart()
        }
        settings.setValue("automationChecked", automationChecked)
    }

    Timer {
        id: automationToastTimer
        interval: 250
        onTriggered: {
            if (automationChecked) {
                showToast("自动化模式已开启")
                settingsManager.setAIEnabled(true)
            } else {
                showToast("自动化模式已关闭")
            }
        }
    }

    property bool isLoggedIn: settings.value("isLoggedIn", false)
    property bool saveLoginInfo: settings.value("saveLoginInfo", false)
    property string avatarUrl: settings.value("avatarUrl", "")
    property string userEmail: settings.value("userEmail", "")

    property real temperatureTarget: settings.value("temperatureTarget", 0)
    property real lightTarget: settings.value("lightTarget", 0)
    property real humidityTarget: settings.value("humidityTarget", 0)

    function sendAllDeviceProperties() {
        var properties = {
            "fans": exhaustChecked,
            "pump": pumpChecked,
            "led": lightChecked,
            "TempMax": temperatureTarget > 0 ? temperatureTarget : null,
            "LightMin": lightTarget > 0 ? lightTarget : null,
            "SoliMin": humidityTarget > 0 ? humidityTarget : null,
            "mode": automationChecked ? 2 : 1
        }

        console.log("Sending all device properties to OneNet:", JSON.stringify(properties))
        oneNetApi.setDeviceProperties(properties)
    }

    function saveExhaustChecked(value) {
        exhaustChecked = value
        settings.setValue("exhaustChecked", value)
        sendAllDeviceProperties()
    }

    function savePumpChecked(value) {
        pumpChecked = value
        settings.setValue("pumpChecked", value)
        sendAllDeviceProperties()
    }

    function saveLightChecked(value) {
        lightChecked = value
        settings.setValue("lightChecked", value)
        sendAllDeviceProperties()
    }

    function saveNotificationEnabled(value) {
        notificationEnabled = value
        settings.setValue("notificationEnabled", value)
    }

    function saveSoundEnabled(value) {
        soundEnabled = value
        settings.setValue("soundEnabled", value)
    }

    function saveStartupEnabled(value) {
        startupEnabled = value
        settings.setValue("startupEnabled", value)
    }

    function saveTrayEnabled(value) {
        trayEnabled = value
        settings.setValue("trayEnabled", value)
    }

    function saveAdminEnabled(value) {
        adminEnabled = value
        settings.setValue("adminEnabled", value)
    }

    function saveDarkModeEnabled(value) {
        darkModeEnabled = value
        settings.setValue("darkModeEnabled", value)
    }

    function saveIsLoggedIn(value) {
        isLoggedIn = value
        settings.setValue("isLoggedIn", value)
    }

    function saveSaveLoginInfo(value) {
        saveLoginInfo = value
        settings.setValue("saveLoginInfo", value)
    }

    function saveAvatarUrl(value) {
        avatarUrl = value
        settings.setValue("avatarUrl", value)
    }

    function saveUserEmail(value) {
        userEmail = value
        settings.setValue("userEmail", value)
    }

    function setTemperatureTarget(value) {
        temperatureTarget = value
        settings.setValue("temperatureTarget", value)
    }

    function setLightTarget(value) {
        lightTarget = value
        settings.setValue("lightTarget", value)
    }

    function setHumidityTarget(value) {
        humidityTarget = value
        settings.setValue("humidityTarget", value)
    }

    function showToast(message) {
        console.log("StateManager showToast called:", message)
        if (mainWindow && mainWindow.showToast) {
            mainWindow.showToast(message)
        } else {
            console.log("mainWindow.showToast not available")
        }
    }
}
