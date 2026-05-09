#pragma once
#include <QObject>
#include <QString>
#include <QSettings>
#include <QJsonObject>

class Verify;
class EmailSender;

class SettingsManager : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool notificationEnabled READ notificationEnabled WRITE setNotificationEnabled NOTIFY notificationEnabledChanged)
    Q_PROPERTY(bool soundEnabled READ soundEnabled WRITE setSoundEnabled NOTIFY soundEnabledChanged)
    Q_PROPERTY(bool startupEnabled READ startupEnabled WRITE setStartupEnabled NOTIFY startupEnabledChanged)
    Q_PROPERTY(bool trayEnabled READ trayEnabled WRITE setTrayEnabled NOTIFY trayEnabledChanged)
    Q_PROPERTY(bool adminEnabled READ adminEnabled WRITE setAdminEnabled NOTIFY adminEnabledChanged)
    Q_PROPERTY(bool darkModeEnabled READ darkModeEnabled WRITE setDarkModeEnabled NOTIFY darkModeEnabledChanged)
    Q_PROPERTY(QString userEmail READ userEmail WRITE setUserEmail NOTIFY userEmailChanged)
    Q_PROPERTY(bool isDiscordLinked READ isDiscordLinked NOTIFY isDiscordLinkedChanged)

public:
    explicit SettingsManager(QObject* parent = nullptr);
    ~SettingsManager();

    Q_INVOKABLE void loadSettings();
    Q_INVOKABLE void saveSettings();
    Q_INVOKABLE bool isAdminRunning() const;
    Q_INVOKABLE void requestRestartAsAdmin();
    Q_INVOKABLE void sendNotification(const QString& title, const QString& message);
    Q_INVOKABLE void linkDiscord();
    Q_INVOKABLE void configureEmail(const QString& smtpServer, int smtpPort, const QString& smtpUsername, const QString& smtpPassword);
    Q_INVOKABLE void checkAndNotify(int currentTemp, int targetTemp, int currentHumidity, int targetHumidity, int currentLux, int targetLux);
    Q_INVOKABLE void setAIEnabled(bool enabled);
    Q_INVOKABLE void showToastMessage(const QString& title, const QString& message);

    bool notificationEnabled() const;
    bool soundEnabled() const;
    bool startupEnabled() const;
    bool trayEnabled() const;
    bool adminEnabled() const;
    bool darkModeEnabled() const;
    QString userEmail() const;
    bool isDiscordLinked() const;

public slots:
    void setNotificationEnabled(bool value);
    void setSoundEnabled(bool value);
    void setStartupEnabled(bool value);
    void setTrayEnabled(bool value);
    void setAdminEnabled(bool value);
    void setDarkModeEnabled(bool value);
    void setUserEmail(const QString& email);
    void onDiscordAuthSuccess(const QString& email);
    void logout();

signals:
    void notificationEnabledChanged(bool value);
    void soundEnabledChanged(bool value);
    void startupEnabledChanged(bool value);
    void trayEnabledChanged(bool value);
    void adminEnabledChanged(bool value);
    void darkModeEnabledChanged(bool value);
    void userEmailChanged(const QString& email);
    void isDiscordLinkedChanged(bool linked);
    void showToast(const QString& message, const QString& title = "通知");
    void discordLinkRequested();

private:
    void updateStartupRegistry(bool enable);
    void setupEmailSender();

    bool m_notificationEnabled;
    bool m_soundEnabled;
    bool m_startupEnabled;
    bool m_trayEnabled;
    bool m_adminEnabled;
    bool m_darkModeEnabled;
    bool m_isDiscordLinked;
    bool m_tempNotificationSent;
    bool m_humidityNotificationSent;
    bool m_luxNotificationSent;
    QString m_userEmail;
    QSettings* m_settings;
    Verify* m_verify;
    EmailSender* m_emailSender;
};
