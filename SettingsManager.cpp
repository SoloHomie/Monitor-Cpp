#include "SettingsManager.h"
#include "verify.h"
#include "EmailSender.h"
#include <QDebug>
#include <QCoreApplication>
#include <windows.h>
#include <shellapi.h>
#include <QThread>

SettingsManager::SettingsManager(QObject* parent)
    : QObject(parent)
    , m_notificationEnabled(true)
    , m_soundEnabled(true)
    , m_startupEnabled(false)
    , m_trayEnabled(true)
    , m_adminEnabled(false)
    , m_darkModeEnabled(true)
    , m_isDiscordLinked(false)
    , m_tempNotificationSent(false)
    , m_humidityNotificationSent(false)
    , m_luxNotificationSent(false)
    , m_userEmail("")
{
    m_settings = new QSettings("Monitor", "Settings", this);
    m_verify = new Verify();
    m_emailSender = new EmailSender(this);

    qDebug() << "=== SettingsManager 构造函数 ===";
    qDebug() << "配置 SMTP...";
    m_emailSender->configure("smtp.qq.com", 465, "3349883942@qq.com", "lhobwqldlkpdchic");
    qDebug() << "SMTP 配置完成";

    loadSettings();
}

SettingsManager::~SettingsManager()
{
    m_settings->sync();
    qDebug() << "Settings sync on exit";
}

void SettingsManager::linkDiscord()
{
    qDebug() << "=== 开始Discord授权流程 ===";

    emit discordLinkRequested();

    QThread* thread = QThread::create([this]() {
        QString code = m_verify->StartLocalHttpListener();

        if (code.isEmpty()) {
            qDebug() << "授权码获取失败";
            QMetaObject::invokeMethod(this, "onDiscordAuthSuccess", Qt::QueuedConnection, Q_ARG(QString, ""));
            return;
        }

        QString accessToken = m_verify->ExchangeCodeForToken(code);
        if (accessToken.isEmpty()) {
            qDebug() << "获取访问令牌失败";
            QMetaObject::invokeMethod(this, "onDiscordAuthSuccess", Qt::QueuedConnection, Q_ARG(QString, ""));
            return;
        }

        QJsonObject userInfo = m_verify->GetUserInfo(accessToken);
        if (userInfo.isEmpty()) {
            qDebug() << "获取用户信息失败";
            QMetaObject::invokeMethod(this, "onDiscordAuthSuccess", Qt::QueuedConnection, Q_ARG(QString, ""));
            return;
        }

        QString email = userInfo["email"].toString();
        qDebug() << "获取到邮箱:" << email;

        QMetaObject::invokeMethod(this, "onDiscordAuthSuccess", Qt::QueuedConnection, Q_ARG(QString, email));
    });

    thread->start();
}

void SettingsManager::onDiscordAuthSuccess(const QString& email)
{
    qDebug() << "=== onDiscordAuthSuccess 被调用 ===";
    qDebug() << "传入的邮箱:" << email;

    if (!email.isEmpty()) {
        m_userEmail = email;
        m_isDiscordLinked = true;
        saveSettings();
        emit userEmailChanged(email);
        emit isDiscordLinkedChanged(true);
        emit showToast("Discord授权成功", "邮箱: " + email);
        qDebug() << "Discord授权成功，邮箱:" << email;

        if (!m_userEmail.isEmpty() && m_emailSender) {
            qDebug() << "准备发送邮件到" << email;
            m_emailSender->sendEmail(email, "Discord授权成功", "您的Discord账号已成功绑定，邮箱通知功能已启用。");
        }
    } else {
        emit showToast("Discord授权失败", "请重试");
        qDebug() << "Discord授权失败";
    }
}

void SettingsManager::logout()
{
    m_isDiscordLinked = false;
    m_userEmail = "";
    m_settings->remove("userEmail");
    emit isDiscordLinkedChanged(false);
    emit userEmailChanged("");
    qDebug() << "已退出登录，邮箱已清除";
}

void SettingsManager::configureEmail(const QString& smtpServer, int smtpPort, const QString& smtpUsername, const QString& smtpPassword)
{
    if (m_emailSender) {
        m_emailSender->configure(smtpServer, smtpPort, smtpUsername, smtpPassword);
        m_settings->setValue("smtpServer", smtpServer);
        m_settings->setValue("smtpPort", smtpPort);
        m_settings->setValue("smtpUsername", smtpUsername);
        m_settings->setValue("smtpPassword", smtpPassword);
        m_settings->sync();
        qDebug() << "Email configured successfully";
    }
}

void SettingsManager::checkAndNotify(int currentTemp, int targetTemp, int currentHumidity, int targetHumidity, int currentLux, int targetLux)
{
    if (!m_isDiscordLinked || m_userEmail.isEmpty()) {
        qDebug() << "Discord未授权或用户邮箱未设置，跳过通知";
        return;
    }

    QStringList reachedTargets;

    if (targetTemp > 0 && currentTemp >= targetTemp && !m_tempNotificationSent) {
        reachedTargets.append(QString("温度已达到 %1℃ (目标: %2℃)").arg(currentTemp).arg(targetTemp));
        m_tempNotificationSent = true;
    }

    if (targetHumidity > 0 && currentHumidity >= targetHumidity && !m_humidityNotificationSent) {
        reachedTargets.append(QString("湿度已达到 %1% (目标: %2%)").arg(currentHumidity).arg(targetHumidity));
        m_humidityNotificationSent = true;
    }

    if (targetLux > 0 && currentLux >= targetLux && !m_luxNotificationSent) {
        reachedTargets.append(QString("光照已达到 %1 lux (目标: %2 lux)").arg(currentLux).arg(targetLux));
        m_luxNotificationSent = true;
    }

    if (!reachedTargets.isEmpty()) {
        QString title = "指标达标通知";
        QString body = "监测指标已达到目标值：\n" + reachedTargets.join("\n");
        sendNotification(title, body);
    }
}

void SettingsManager::sendNotification(const QString& title, const QString& message)
{
    emit showToast(message, title);
    qDebug() << "[通知]" << title << ":" << message;

    if (m_notificationEnabled && m_isDiscordLinked && !m_userEmail.isEmpty() && m_emailSender) {
        qDebug() << "尝试发送邮件通知到" << m_userEmail;
        m_emailSender->sendEmail(m_userEmail, title, message);
    }
}

void SettingsManager::showToastMessage(const QString& title, const QString& message)
{
    emit showToast(message, title);
    qDebug() << "[Toast]" << title << ":" << message;
}

void SettingsManager::setAIEnabled(bool enabled)
{
    if (enabled && m_isDiscordLinked && !m_userEmail.isEmpty() && m_emailSender) {
        m_emailSender->sendEmail(m_userEmail, "AI功能已启用", "您的Monitor账号已启用AI功能，将自动监测环境指标。");
    }
}

bool SettingsManager::isAdminRunning() const
{
    BOOL isAdmin = FALSE;
    SID_IDENTIFIER_AUTHORITY ntAuthority = SECURITY_NT_AUTHORITY;
    PSID adminGroup = nullptr;

    if (AllocateAndInitializeSid(&ntAuthority, 2, SECURITY_BUILTIN_DOMAIN_RID, DOMAIN_ALIAS_RID_ADMINS, 0, 0, 0, 0, 0, 0, &adminGroup)) {
        CheckTokenMembership(nullptr, adminGroup, &isAdmin);
        FreeSid(adminGroup);
    }
    return isAdmin != FALSE;
}

void SettingsManager::requestRestartAsAdmin()
{
    QString exePath = QCoreApplication::applicationFilePath();
    SHELLEXECUTEINFO sei = {0};
    sei.cbSize = sizeof(SHELLEXECUTEINFO);
    sei.lpVerb = L"runas";
    sei.lpFile = exePath.toStdWString().c_str();
    sei.nShow = SW_NORMAL;

    if (!ShellExecuteEx(&sei)) {
        qDebug() << "Failed to restart as administrator";
    } else {
        QCoreApplication::quit();
    }
}

void SettingsManager::updateStartupRegistry(bool enable)
{
    QSettings registrySetting("HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run", QSettings::NativeFormat);
    QString appPath = QCoreApplication::applicationFilePath();
    QString appName = "Monitor";

    if (enable) {
        registrySetting.setValue(appName, appPath);
    } else {
        registrySetting.remove(appName);
    }
    registrySetting.sync();
}

void SettingsManager::loadSettings()
{
    m_notificationEnabled = m_settings->value("notificationEnabled", true).toBool();
    m_soundEnabled = m_settings->value("soundEnabled", true).toBool();
    m_startupEnabled = m_settings->value("startupEnabled", false).toBool();
    m_trayEnabled = m_settings->value("trayEnabled", true).toBool();
    m_adminEnabled = m_settings->value("adminEnabled", false).toBool();
    m_darkModeEnabled = m_settings->value("darkModeEnabled", true).toBool();
    m_userEmail = m_settings->value("userEmail", "").toString();
    m_isDiscordLinked = m_settings->value("isDiscordLinked", false).toBool();
    qDebug() << "Settings loaded from" << m_settings->fileName();
    qDebug() << "  notificationEnabled:" << m_notificationEnabled;
    qDebug() << "  soundEnabled:" << m_soundEnabled;
    qDebug() << "  startupEnabled:" << m_startupEnabled;
    qDebug() << "  trayEnabled:" << m_trayEnabled;
    qDebug() << "  adminEnabled:" << m_adminEnabled;
    qDebug() << "  darkModeEnabled:" << m_darkModeEnabled;
    qDebug() << "  userEmail:" << m_userEmail;
    qDebug() << "  isDiscordLinked:" << m_isDiscordLinked;

    QString smtpServer = m_settings->value("smtpServer", "").toString();
    int smtpPort = m_settings->value("smtpPort", 587).toInt();
    QString smtpUsername = m_settings->value("smtpUsername", "").toString();
    QString smtpPassword = m_settings->value("smtpPassword", "").toString();

    if (!smtpServer.isEmpty() && !smtpUsername.isEmpty() && !smtpPassword.isEmpty()) {
        m_emailSender->configure(smtpServer, smtpPort, smtpUsername, smtpPassword);
        qDebug() << "Email settings loaded and configured";
    }

    if (m_startupEnabled) {
        updateStartupRegistry(true);
    }
}

void SettingsManager::saveSettings()
{
    m_settings->setValue("notificationEnabled", m_notificationEnabled);
    m_settings->setValue("soundEnabled", m_soundEnabled);
    m_settings->setValue("startupEnabled", m_startupEnabled);
    m_settings->setValue("trayEnabled", m_trayEnabled);
    m_settings->setValue("adminEnabled", m_adminEnabled);
    m_settings->setValue("darkModeEnabled", m_darkModeEnabled);
    m_settings->setValue("userEmail", m_userEmail);
    m_settings->setValue("isDiscordLinked", m_isDiscordLinked);
    qDebug() << "Settings saved";
}

bool SettingsManager::notificationEnabled() const
{
    return m_notificationEnabled;
}

void SettingsManager::setNotificationEnabled(bool value)
{
    if (m_notificationEnabled != value) {
        m_notificationEnabled = value;
        emit notificationEnabledChanged(value);
        saveSettings();
    }
}

bool SettingsManager::soundEnabled() const
{
    return m_soundEnabled;
}

void SettingsManager::setSoundEnabled(bool value)
{
    if (m_soundEnabled != value) {
        m_soundEnabled = value;
        emit soundEnabledChanged(value);
        saveSettings();
    }
}

bool SettingsManager::startupEnabled() const
{
    return m_startupEnabled;
}

void SettingsManager::setStartupEnabled(bool value)
{
    if (m_startupEnabled != value) {
        m_startupEnabled = value;
        updateStartupRegistry(value);
        emit startupEnabledChanged(value);
        saveSettings();
    }
}

bool SettingsManager::trayEnabled() const
{
    return m_trayEnabled;
}

void SettingsManager::setTrayEnabled(bool value)
{
    if (m_trayEnabled != value) {
        m_trayEnabled = value;
        emit trayEnabledChanged(value);
        saveSettings();
    }
}

bool SettingsManager::adminEnabled() const
{
    return m_adminEnabled;
}

void SettingsManager::setAdminEnabled(bool value)
{
    if (m_adminEnabled != value) {
        m_adminEnabled = value;
        if (value && !isAdminRunning()) {
            requestRestartAsAdmin();
        }
        emit adminEnabledChanged(value);
        saveSettings();
    }
}

bool SettingsManager::darkModeEnabled() const
{
    return m_darkModeEnabled;
}

void SettingsManager::setDarkModeEnabled(bool value)
{
    if (m_darkModeEnabled != value) {
        m_darkModeEnabled = value;
        emit darkModeEnabledChanged(value);
        saveSettings();
    }
}

QString SettingsManager::userEmail() const
{
    return m_userEmail;
}

void SettingsManager::setUserEmail(const QString& email)
{
    if (m_userEmail != email) {
        m_userEmail = email;
        emit userEmailChanged(email);
        saveSettings();
    }
}

bool SettingsManager::isDiscordLinked() const
{
    return m_isDiscordLinked;
}
