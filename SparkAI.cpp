#include "SparkAI.h"
#include <QDebug>
#include <QSslConfiguration>
#include <QNetworkProxy>

const QString SparkAI::API_URL = "https://spark-api-open.xf-yun.com/x2/chat/completions";
const QString SparkAI::API_KEY = "BORmmAauZlXXSbqokWYy:jYPrZTsxXreaMnvGAdAE";
const QString SparkAI::MODEL_NAME = "spark-x";

SparkAI::SparkAI(QObject* parent)
    : QObject(parent)
    , m_networkManager(new QNetworkAccessManager(this))
    , m_monitorTimer(new QTimer(this))
    , m_isRunning(false)
{
    m_networkManager->setProxy(QNetworkProxy::NoProxy);
    qDebug() << "Proxy disabled - no proxy";

    connect(m_monitorTimer, &QTimer::timeout, this, &SparkAI::onTimerTriggered);
}

SparkAI::~SparkAI() {
    stop();
}

void SparkAI::start() {
    if (!m_isRunning) {
        m_isRunning = true;
        m_monitorTimer->start(30000);
        emit aiResponseReceived("AI监控已启动");
    }
}

void SparkAI::stop() {
    m_isRunning = false;
    if (m_monitorTimer->isActive()) {
        m_monitorTimer->stop();
    }
    emit aiResponseReceived("AI监控已停止");
}

void SparkAI::onTimerTriggered() {
    emit aiResponseReceived("AI正在分析当前环境...");
    emit requestAnalysis();
}

QString SparkAI::createPrompt(int currentTemp, int currentHumidity, int currentLux, int targetTemp, int targetHumidity, int targetLux) {
    QString prompt = "你是一个智能农业大棚控制专家。";
    prompt += "当前环境数据：";
    prompt += "温度: " + QString::number(currentTemp) + "℃, ";
    prompt += "湿度: " + QString::number(currentHumidity) + "%, ";
    prompt += "光照: " + QString::number(currentLux) + "lux";
    prompt += "\n当前目标值：";
    prompt += "目标温度: " + QString::number(targetTemp) + "℃, ";
    prompt += "目标湿度: " + QString::number(targetHumidity) + "%, ";
    prompt += "目标光照: " + QString::number(targetLux) + "%";
    prompt += "\n请根据当前环境数据，分析是否需要调整目标值。";
    prompt += "请以JSON格式回复，格式如下：";
    prompt += "{\"temperature\": 需要的目标温度（0-100），或者null表示不需要调整,";
    prompt += "\"humidity\": 需要的目标湿度（0-100），或者null表示不需要调整,";
    prompt += "\"light\": 需要的目标光照强度（0-100），或者null表示不需要调整,";
    prompt += "\"reason\": 简单解释原因}";
    prompt += "\n只返回JSON，不要其他内容。";
    return prompt;
}

void SparkAI::callAI(int currentTemp, int currentHumidity, int currentLux, int targetTemp, int targetHumidity, int targetLux) {
    qDebug() << "=== AI调用开始 ===";
    qDebug() << "URL:" << API_URL;
    qDebug() << "Model:" << MODEL_NAME;

    QUrl url(API_URL);
    qDebug() << "URL is valid:" << url.isValid();

    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QSslConfiguration config = QSslConfiguration::defaultConfiguration();
    config.setPeerVerifyMode(QSslSocket::VerifyNone);
    config.setProtocol(QSsl::TlsV1_2);
    request.setSslConfiguration(config);

    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    request.setRawHeader("Authorization", ("Bearer " + API_KEY).toUtf8());
    request.setRawHeader("User-Agent", "MonitorApp/1.0");

    QJsonObject requestBody;
    requestBody["model"] = MODEL_NAME;
    requestBody["user"] = "monitor_user";

    QJsonArray messages;
    QJsonObject message;
    message["role"] = "user";
    message["content"] = createPrompt(currentTemp, currentHumidity, currentLux, targetTemp, targetHumidity, targetLux);
    messages.append(message);
    requestBody["messages"] = messages;

    QJsonDocument jsonDoc(requestBody);
    QByteArray jsonData = jsonDoc.toJson(QJsonDocument::Compact);

    qDebug() << "Request JSON:" << jsonData;

    QNetworkReply* reply = m_networkManager->post(request, jsonData);
    qDebug() << "Reply pointer:" << reply;

    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onAIFinished(reply);
    });
}

void SparkAI::onAIFinished(QNetworkReply* reply) {
    qDebug() << "=== AI调用完成 ===";

    if (reply->error() != QNetworkReply::NoError) {
        qDebug() << "AI API Error:" << reply->errorString();
        qDebug() << "Error type:" << reply->error();
        emit errorOccurred(reply->errorString());
        reply->deleteLater();
        return;
    }

    QByteArray responseData = reply->readAll();
    qDebug() << "AI Response:" << responseData;

    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData);
    if (jsonDoc.isObject()) {
        QJsonObject jsonObj = jsonDoc.object();

        if (jsonObj.contains("code") && jsonObj["code"].toInt() != 0) {
            QString errorMsg = jsonObj["message"].toString();
            emit errorOccurred("API Error: " + errorMsg);
            reply->deleteLater();
            return;
        }

        if (jsonObj.contains("choices") && jsonObj["choices"].isArray()) {
            QJsonArray choices = jsonObj["choices"].toArray();
            if (choices.size() > 0) {
                QJsonObject choice = choices[0].toObject();
                if (choice.contains("message") && choice["message"].isObject()) {
                    QJsonObject message = choice["message"].toObject();
                    QString content = message["content"].toString();
                    qDebug() << "AI Message:" << content;
                    parseAndExecute(content);
                }
            }
        }
    }

    reply->deleteLater();
}

void SparkAI::parseAndExecute(const QString& response) {
    QString jsonString = response.trimmed();
    
    int startIndex = jsonString.indexOf('{');
    int endIndex = jsonString.lastIndexOf('}');

    if (startIndex >= 0 && endIndex > startIndex) {
        jsonString = jsonString.mid(startIndex, endIndex - startIndex + 1);

        QJsonDocument jsonDoc = QJsonDocument::fromJson(jsonString.toUtf8());
        if (jsonDoc.isObject()) {
            QJsonObject jsonObj = jsonDoc.object();

            int temp = -1;
            int humidity = -1;
            int light = -1;

            if (jsonObj.contains("temperature") && !jsonObj["temperature"].isNull()) {
                temp = jsonObj["temperature"].toInt(-1);
            }

            if (jsonObj.contains("humidity") && !jsonObj["humidity"].isNull()) {
                humidity = jsonObj["humidity"].toInt(-1);
            }

            if (jsonObj.contains("light") && !jsonObj["light"].isNull()) {
                light = jsonObj["light"].toInt(-1);
            }

            if (temp >= 0 || humidity >= 0 || light >= 0) {
                emit sendToDevice(temp, humidity, light);
            }

            if (jsonObj.contains("reason")) {
                QString reason = jsonObj["reason"].toString();
                emit aiResponseReceived(reason);
            }
        }
    }
}
