#pragma once
#include <QObject>
#include <QString>
#include <QJsonObject>
#include "verify.h"

class SettingsManager;

class Log : public QObject
{
    Q_OBJECT
public:
    explicit Log(QObject* parent = nullptr);
    ~Log();

    Q_INVOKABLE void discordLogin();
    Q_INVOKABLE QString getAvatarUrl() const;
    Q_INVOKABLE QString getUserEmail() const;

    void setSettingsManager(SettingsManager* settingsManager);

signals:
    void loginSuccess(const QString& accessToken);
    void loginFailed(const QString& errorMessage);
    void avatarUrlReady(const QString& avatarUrl);
    void userEmailReady(const QString& email);

public:
    QString accessToken;

private:
    Verify* m_verify;
    QString m_avatarUrl;
    QString m_username;
    QString m_userId;
    QString m_userEmail;
    SettingsManager* m_settingsManager;
};
