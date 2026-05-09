#include "OneNetApi.h"
#include <QDebug>
#include <QUrlQuery>
#include <QNetworkRequest>
#include <QNetworkAccessManager>

OneNetApi::OneNetApi(QObject* parent)
    : QObject(parent)
    , m_networkManager(new QNetworkAccessManager(this))
    , m_productId("1h5mD8paIp")
    , m_deviceName("csgg")
    , m_queryUrl("https://iot-api.heclouds.com/thingmodel/query-device-property")
    , m_setUrl("https://iot-api.heclouds.com/thingmodel/set-device-desired-property")
    , m_temp(0)
    , m_humidity(0)
    , m_lux(0)
    , m_led(false)
    , m_pump(false)
    , m_fans(false)
    , m_mode(0)
    , m_tempMax(35)
    , m_lightMin(20)
    , m_soilMin(30)
{
    m_queryToken = "version=2022-05-01&res=userid%2F475683&et=2132528061&method=sha1&sign=K87NTixSbn6%2FvzImaWzPcQivAdQ%3D";
    m_setToken = "version=2022-05-01&res=products%2F1h5mD8paIp&et=1993460028&method=sha1&sign=SSJkxsx0ZPP3Mz%2FtywKGkz7mRGA%3D";
}

OneNetApi::~OneNetApi()
{
}

void OneNetApi::queryDeviceProperties()
{
    QString urlString = QString("%1?product_id=%2&device_name=%3")
        .arg(m_queryUrl)
        .arg(m_productId)
        .arg(m_deviceName);

    QUrl url(urlString);
    QNetworkRequest networkRequest(url);
    networkRequest.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    networkRequest.setRawHeader("Authorization", m_queryToken.toUtf8());

    QNetworkReply* reply = m_networkManager->get(networkRequest);
    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        onQueryFinished(reply);
    });
}

void OneNetApi::setDeviceProperty(const QString& identifier, const QString& value)
{
    QJsonObject params;
    params["product_id"] = m_productId;
    params["device_name"] = m_deviceName;

    QJsonObject properties;
    properties[identifier] = value;

    params["params"] = properties;

    QJsonDocument doc(params);
    QByteArray data = doc.toJson();

    QUrl url(m_setUrl);
    QNetworkRequest networkRequest(url);
    networkRequest.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    networkRequest.setRawHeader("Authorization", m_setToken.toUtf8());

    QNetworkReply* reply = m_networkManager->post(networkRequest, data);
    connect(reply, &QNetworkReply::finished, this, [this, reply, identifier, value]() {
        onSetFinished(reply);
        if (reply->error() == QNetworkReply::NoError) {
            emit propertyChanged(identifier, value);
        }
    });
}

void OneNetApi::setDeviceProperties(const QVariantMap& properties)
{
    QJsonObject params;
    params["product_id"] = m_productId;
    params["device_name"] = m_deviceName;

    QJsonObject propsJson;
    for (auto it = properties.constBegin(); it != properties.constEnd(); ++it) {
        QString key = it.key();
        QVariant value = it.value();

        // 根据属性名称判断类型
        if (key == "fans" || key == "pump" || key == "led") {
            // 布尔值发送为 JSON 布尔值
            propsJson[key] = value.toBool();
        } else if (key == "mode" || key == "TempMax" || key == "LightMin" || key == "SoliMin") {
            // 数值属性发送为整数
            propsJson[key] = value.toInt();
        } else {
            propsJson[key] = value.toString();
        }
    }

    params["params"] = propsJson;

    QJsonDocument doc(params);
    QByteArray data = doc.toJson();

    qDebug() << "Sending JSON to OneNet:" << data;

    QUrl url(m_setUrl);
    QNetworkRequest networkRequest(url);
    networkRequest.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    networkRequest.setRawHeader("Authorization", m_setToken.toUtf8());

    QNetworkReply* reply = m_networkManager->post(networkRequest, data);
    connect(reply, &QNetworkReply::finished, this, [this, reply, properties]() {
        onSetFinished(reply);
        if (reply->error() == QNetworkReply::NoError) {
            for (auto it = properties.constBegin(); it != properties.constEnd(); ++it) {
                emit propertyChanged(it.key(), it.value().toString());
            }
        }
    });
}

void OneNetApi::onQueryFinished(QNetworkReply* reply)
{
    if (reply->error() != QNetworkReply::NoError) {
        QString errorMsg = QString("Query failed: %1").arg(reply->errorString());
        qDebug() << errorMsg;
        emit errorOccurred(errorMsg);
        reply->deleteLater();
        return;
    }

    QByteArray response = reply->readAll();
    qDebug() << "OneNet Response:" << response;

    QJsonDocument doc = QJsonDocument::fromJson(response);
    if (!doc.isObject()) {
        emit errorOccurred("Invalid JSON response");
        reply->deleteLater();
        return;
    }

    QJsonObject root = doc.object();
    int code = root["code"].toInt();

    if (code != 0) {
        QString msg = root["msg"].toString();
        emit errorOccurred(QString("API Error: %1").arg(msg));
        reply->deleteLater();
        return;
    }

    QJsonArray dataArray = root["data"].toArray();
    for (const QJsonValue& val : dataArray) {
        if (!val.isObject()) continue;
        QJsonObject obj = val.toObject();
        QString identifier = obj["identifier"].toString();

        updateProperty(identifier, obj);
    }

    emit dataUpdated();
    reply->deleteLater();
}

void OneNetApi::onSetFinished(QNetworkReply* reply)
{
    if (reply->error() != QNetworkReply::NoError) {
        QString errorMsg = QString("Set failed: %1").arg(reply->errorString());
        qDebug() << errorMsg;
        emit errorOccurred(errorMsg);
        reply->deleteLater();
        return;
    }

    QByteArray response = reply->readAll();
    qDebug() << "OneNet Set Response:" << response;

    QJsonDocument doc = QJsonDocument::fromJson(response);
    if (doc.isObject()) {
        QJsonObject root = doc.object();
        int code = root["code"].toInt();
        if (code != 0) {
            QString msg = root["msg"].toString();
            emit errorOccurred(QString("Set API Error: %1").arg(msg));
        }
    }

    reply->deleteLater();
}

void OneNetApi::updateProperty(const QString& identifier, const QJsonObject& obj)
{
    if (identifier == "temp") {
        if (obj.contains("value")) {
            m_temp = obj["value"].toString().toInt();
        }
    } else if (identifier == "humi") {
        if (obj.contains("value")) {
            m_humidity = obj["value"].toString().toInt();
        }
    } else if (identifier == "lux") {
        if (obj.contains("value")) {
            m_lux = obj["value"].toString().toInt();
        }
    } else if (identifier == "led") {
        if (obj.contains("expect_value")) {
            m_led = obj["expect_value"].toString() == "true";
        }
    } else if (identifier == "pump") {
        if (obj.contains("expect_value")) {
            m_pump = obj["expect_value"].toString() == "true";
        }
    } else if (identifier == "fans") {
        if (obj.contains("expect_value")) {
            m_fans = obj["expect_value"].toString() == "true";
        }
    } else if (identifier == "mode") {
        if (obj.contains("expect_value")) {
            m_mode = obj["expect_value"].toString().toInt();
        }
    } else if (identifier == "TempMax") {
        if (obj.contains("expect_value")) {
            m_tempMax = obj["expect_value"].toString().toInt();
        }
    } else if (identifier == "LightMin") {
        if (obj.contains("expect_value")) {
            m_lightMin = obj["expect_value"].toString().toInt();
        }
    } else if (identifier == "SoliMin") {
        if (obj.contains("expect_value")) {
            m_soilMin = obj["expect_value"].toString().toInt();
        }
    }
}
