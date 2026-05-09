#pragma once
#include <QObject>
#include <QString>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QVariantMap>

class OneNetApi : public QObject
{
    Q_OBJECT

public:
    explicit OneNetApi(QObject* parent = nullptr);
    ~OneNetApi();

    struct DeviceProperty {
        QString identifier;
        QString name;
        QString value;
        QString expectValue;
        QString dataType;
        QString accessMode;
        bool isReadOnly;
        bool hasValue;
        bool hasExpectValue;
        qint64 time;

        DeviceProperty() : hasValue(false), hasExpectValue(false), time(0), isReadOnly(false) {}
    };

    Q_INVOKABLE void queryDeviceProperties();
    Q_INVOKABLE void setDeviceProperty(const QString& identifier, const QString& value);
    Q_INVOKABLE void setDeviceProperties(const QVariantMap& properties);

    Q_INVOKABLE int getTemp() const { return m_temp; }
    Q_INVOKABLE int getHumidity() const { return m_humidity; }
    Q_INVOKABLE int getLux() const { return m_lux; }
    Q_INVOKABLE bool getLed() const { return m_led; }
    Q_INVOKABLE bool getPump() const { return m_pump; }
    Q_INVOKABLE bool getFans() const { return m_fans; }
    Q_INVOKABLE int getMode() const { return m_mode; }
    Q_INVOKABLE int getTempMax() const { return m_tempMax; }
    Q_INVOKABLE int getLightMin() const { return m_lightMin; }
    Q_INVOKABLE int getSoilMin() const { return m_soilMin; }

signals:
    void dataUpdated();
    void errorOccurred(const QString& error);
    void propertyChanged(const QString& identifier, const QString& value);

private slots:
    void onQueryFinished(QNetworkReply* reply);
    void onSetFinished(QNetworkReply* reply);

private:
    void parseDeviceData(const QJsonObject& dataObj);
    void updateProperty(const QString& identifier, const QJsonObject& obj);

    QNetworkAccessManager* m_networkManager;

    QString m_productId;
    QString m_deviceName;
    QString m_queryToken;
    QString m_setToken;
    QString m_queryUrl;
    QString m_setUrl;

    int m_temp;
    int m_humidity;
    int m_lux;
    bool m_led;
    bool m_pump;
    bool m_fans;
    int m_mode;
    int m_tempMax;
    int m_lightMin;
    int m_soilMin;
};
