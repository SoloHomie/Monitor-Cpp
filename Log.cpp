#include "Log.h"
#include "SettingsManager.h"
#include <QDebug>

Log::Log(QObject* parent)
    : QObject(parent)
    , m_avatarUrl("")
    , m_username("")
    , m_userId("")
    , m_userEmail("")
    , m_settingsManager(nullptr)
{
    m_verify = new Verify();
}

Log::~Log()
{
    delete m_verify;
}

void Log::setSettingsManager(SettingsManager* settingsManager)
{
    m_settingsManager = settingsManager;
}

QString Log::getAvatarUrl() const
{
    return m_avatarUrl;
}

QString Log::getUserEmail() const
{
    return m_userEmail;
}

void Log::discordLogin()
{
    qDebug() << "Discord login initiated";

    m_verify->OpenDiscordOAuthURL();
    QString code = m_verify->StartLocalHttpListener();

    if (code.isEmpty()) {
        qDebug() << "Authorization failed, please try again";
        emit loginFailed("Authorization failed, please try again");
        return;
    }

    qDebug() << "Authorization successful, getting user info...";
    QString accessToken = m_verify->ExchangeCodeForToken(code);
    this->accessToken = accessToken;

    if (accessToken.isEmpty()) {
        qDebug() << "Token exchange failed, please try again";
        emit loginFailed("Token exchange failed, please try again");
        return;
    }

    if (m_verify->VerifyUserInGuild(accessToken)) {
        qDebug() << "Login successful!";

        QJsonObject userInfo = m_verify->GetUserInfo(accessToken);
        if (!userInfo.isEmpty()) {
            m_userId = userInfo["id"].toString();
            m_username = userInfo["username"].toString();
            m_userEmail = userInfo["email"].toString();
            QString avatarHash = userInfo["avatar"].toString();

            if (!avatarHash.isEmpty()) {
                m_avatarUrl = QString("https://cdn.discordapp.com/avatars/%1/%2.png?size=256")
                    .arg(m_userId).arg(avatarHash);
            } else {
                m_avatarUrl = "";
            }

            qDebug() << "Username:" << m_username;
            qDebug() << "User Email:" << m_userEmail;
            qDebug() << "Avatar URL:" << m_avatarUrl;

            emit avatarUrlReady(m_avatarUrl);
            emit userEmailReady(m_userEmail);

            if (m_settingsManager) {
                qDebug() << "Calling SettingsManager::onDiscordAuthSuccess";
                m_settingsManager->onDiscordAuthSuccess(m_userEmail);
            }
        }

        emit loginSuccess(accessToken);
    } else {
        qDebug() << "You are not in the specified server, cannot login";
        emit loginFailed("You are not in the specified server");
    }
}
