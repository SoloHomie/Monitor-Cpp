#pragma once
#include <QObject>
#include <QString>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QTimer>
#include <QSslSocket>

class SparkAI : public QObject {
    Q_OBJECT

public:
    explicit SparkAI(QObject* parent = nullptr);
    ~SparkAI();

    Q_INVOKABLE void callAI(int currentTemp, int currentHumidity, int currentLux, int targetTemp, int targetHumidity, int targetLux);
    Q_INVOKABLE void stop();
    Q_INVOKABLE void start();

signals:
    void aiResponseReceived(const QString& response);
    void errorOccurred(const QString& error);
    void sendToDevice(int temp, int humidity, int light);
    void requestAnalysis();
    void logMessage(const QString& message);

private slots:
    void onAIFinished(QNetworkReply* reply);
    void onTimerTriggered();

private:
    QString createPrompt(int currentTemp, int currentHumidity, int currentLux, int targetTemp, int targetHumidity, int targetLux);
    void parseAndExecute(const QString& response);
    QNetworkAccessManager* m_networkManager;
    QTimer* m_monitorTimer;
    bool m_isRunning;

    static const QString API_URL;
    static const QString API_KEY;
    static const QString MODEL_NAME;
};
