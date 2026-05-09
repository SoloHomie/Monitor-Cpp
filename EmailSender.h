#pragma once
#include <QObject>
#include <QString>
#include <QJsonObject>
#include <QSslSocket>

class QNetworkAccessManager;

class EmailSender : public QObject {
    Q_OBJECT

public:
    explicit EmailSender(QObject* parent = nullptr);
    ~EmailSender();

    Q_INVOKABLE void sendEmail(const QString& toEmail, const QString& subject, const QString& body);
    Q_INVOKABLE void configure(const QString& smtpServer, int smtpPort, const QString& smtpUsername, const QString& smtpPassword);

signals:
    void emailSent(bool success, const QString& message);

private:
    QString m_smtpServer;
    int m_smtpPort;
    QString m_smtpUsername;
    QString m_smtpPassword;
    bool m_connected;
    QString m_toEmail;
    QString m_emailSubject;
    QString m_emailBody;
    QSslSocket* m_socket;
    QNetworkAccessManager* m_manager;

    QByteArray base64Encode(const QString& str);
    bool waitForResponse(const QString& expectedPrefix, int timeoutMs);
};
