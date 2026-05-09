#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QWindow>
#include <QTimer>
#include <QTextStream>
#include <QIcon>
#include "Log.h"
#include "OneNetApi.h"
#include "SparkAI.h"
#include "SettingsManager.h"
#include "SystemTrayManager.h"

int main(int argc, char *argv[])
{
    qputenv("QT_ENABLE_HIGHDPI_SCALING", "0");
    qputenv("QT_SCALE_FACTOR_ROUNDING_POLICY", "Round");

    QApplication app(argc, argv);

    QTextStream out(stdout);
    out.setEncoding(QStringConverter::Utf8);

    SettingsManager settingsManager;
    Log logManager;
    OneNetApi oneNetApi;
    SparkAI sparkAI;
    SystemTrayManager trayManager;

    logManager.setSettingsManager(&settingsManager);

    QQmlApplicationEngine engine;
	QGuiApplication::setWindowIcon(QIcon(":/svg/common/monitor_ico_96x96.ico"));

    engine.rootContext()->setContextProperty("logManager", &logManager);
    engine.rootContext()->setContextProperty("oneNetApi", &oneNetApi);
    engine.rootContext()->setContextProperty("sparkAI", &sparkAI);
    engine.rootContext()->setContextProperty("settingsManager", &settingsManager);
    engine.rootContext()->setContextProperty("trayManager", &trayManager);

    engine.load(QUrl("qrc:/common/Mainwindow.qml"));
    if (engine.rootObjects().isEmpty())
        return -1;

    QObject* root = engine.rootObjects().first();

    QQuickWindow* window = qobject_cast<QQuickWindow*>(root);
    if (window) {
        window->setTitle("Monitor");
        trayManager.setMainWindow(window);
    }

    QObject::connect(&trayManager, &SystemTrayManager::showWindowRequested, [window]() {
        if (window) {
            window->show();
            window->raise();
            window->requestActivate();
        }
    });

    QObject::connect(&trayManager, &SystemTrayManager::quitRequested, [&app]() {
        app.quit();
    });

    QObject::connect(&settingsManager, &SettingsManager::showToast, [window](const QString& message, const QString& title) {
        QMetaObject::invokeMethod(window, "showToast", Q_ARG(QString, message), Q_ARG(QString, title));
    });

    QObject::connect(&settingsManager, &SettingsManager::trayEnabledChanged, [&trayManager](bool enabled) {
        trayManager.setEnabled(enabled);
    });

    // 延迟显示托盘图标，确保应用完全初始化
    QTimer::singleShot(500, [&trayManager, &settingsManager]() {
        if (settingsManager.trayEnabled()) {
            trayManager.show();
        }
    });

    QTimer::singleShot(100, [&oneNetApi]() {
        qDebug() << "Initial data fetch from OneNet...";
        oneNetApi.queryDeviceProperties();
    });

    return app.exec();
}
