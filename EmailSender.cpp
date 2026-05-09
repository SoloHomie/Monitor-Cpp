#include "EmailSender.h"
#include <QNetworkAccessManager>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QSslSocket>
#include <QUrl>
#include <QByteArray>
#include <QDebug>
#include <QDateTime>
#include <QCryptographicHash>
#include <QTimer>

EmailSender::EmailSender(QObject* parent)
    : QObject(parent)
    , m_smtpServer("smtp.qq.com")
    , m_smtpPort(587)
    , m_smtpUsername("your_email@qq.com")
    , m_smtpPassword("your_auth_code")
    , m_connected(false)
    , m_socket(nullptr)
    , m_manager(nullptr)
{
}

EmailSender::~EmailSender()
{
    if (m_socket) {
        m_socket->disconnectFromHost();
        delete m_socket;
    }
}

void EmailSender::configure(const QString& smtpServer, int smtpPort, const QString& smtpUsername, const QString& smtpPassword)
{
    qDebug() << "=== EmailSender::configure 被调用 ===";
    m_smtpServer = smtpServer;
    m_smtpPort = smtpPort;
    m_smtpUsername = smtpUsername;
    m_smtpPassword = smtpPassword;
    qDebug() << "EmailSender 配置为:";
    qDebug() << "  服务器:" << m_smtpServer;
    qDebug() << "  端口:" << m_smtpPort;
    qDebug() << "  用户名:" << m_smtpUsername;
}

QByteArray EmailSender::base64Encode(const QString& str)
{
    return str.toUtf8().toBase64();
}

bool EmailSender::waitForResponse(const QString& expectedPrefix, int timeoutMs)
{
    if (!m_socket) return false;

    qDebug() << "等待服务器响应...";

    if (!m_socket->waitForReadyRead(timeoutMs)) {
        qDebug() << "等待响应超时";
        return false;
    }

    QByteArray response = m_socket->readAll();
    qDebug() << "服务器响应:" << response;

    return response.startsWith(expectedPrefix.toUtf8());
}

void EmailSender::sendEmail(const QString& toEmail, const QString& subject, const QString& body)
{
    qDebug() << "=== 开始发送邮件 ===";
    qDebug() << "SMTP服务器:" << m_smtpServer << "端口:" << m_smtpPort;
    qDebug() << "SMTP用户名:" << m_smtpUsername;
    qDebug() << "收件人:" << toEmail;
    qDebug() << "主题:" << subject;
    qDebug() << "内容:" << body;

    if (toEmail.isEmpty()) {
        emit emailSent(false, "收件人邮箱不能为空");
        return;
    }

    if (m_smtpUsername.isEmpty() || m_smtpPassword.isEmpty()) {
        qDebug() << "请先配置SMTP服务器信息";
        emit emailSent(false, "请先配置SMTP服务器信息");
        return;
    }

    m_toEmail = toEmail;
    m_emailSubject = subject;
    m_emailBody = body;

    m_socket = new QSslSocket(this);

    qDebug() << "正在连接到 SMTP 服务器...";

    QTimer timeoutTimer;
    timeoutTimer.setSingleShot(true);

    bool useSslDirectly = (m_smtpPort == 465);
    if (useSslDirectly) {
        qDebug() << "端口465，使用直接SSL连接";
        m_socket->connectToHostEncrypted(m_smtpServer, m_smtpPort);
    } else {
        m_socket->connectToHost(m_smtpServer, m_smtpPort);
    }

    connect(m_socket, &QSslSocket::connected, this, [this, useSslDirectly]() {
        qDebug() << "已连接到 SMTP 服务器";

        if (!waitForResponse("220", 10000)) {
            qDebug() << "连接 SMTP 服务器失败";
            emit emailSent(false, "连接SMTP服务器失败");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送 EHLO 命令...";
        m_socket->write("EHLO localhost\r\n");
        m_socket->flush();

        if (!waitForResponse("250", 5000)) {
            qDebug() << "EHLO 失败，尝试 HELO...";
            m_socket->write("HELO localhost\r\n");
            m_socket->flush();

            if (!waitForResponse("250", 5000)) {
                qDebug() << "HELO 失败";
                emit emailSent(false, "SMTP服务器响应失败");
                m_socket->disconnectFromHost();
                return;
            }
        }

        if (!useSslDirectly) {
            qDebug() << "发送 STARTTLS 命令...";
            m_socket->write("STARTTLS\r\n");
            m_socket->flush();

            if (!waitForResponse("220", 5000)) {
                qDebug() << "STARTTLS 失败";
                emit emailSent(false, "无法建立安全连接");
                m_socket->disconnectFromHost();
                return;
            }

            qDebug() << "升级到 TLS 连接...";
            m_socket->startClientEncryption();

            if (!m_socket->waitForEncrypted(5000)) {
                qDebug() << "TLS 升级失败:" << m_socket->errorString();
                emit emailSent(false, "TLS加密连接失败");
                m_socket->disconnectFromHost();
                return;
            }

            qDebug() << "TLS 连接建立成功";
        }

        qDebug() << "发送 AUTH LOGIN 命令...";
        m_socket->write("AUTH LOGIN\r\n");
        m_socket->flush();

        if (!waitForResponse("334", 5000)) {
            qDebug() << "AUTH LOGIN 失败";
            emit emailSent(false, "认证失败");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送用户名...";
        m_socket->write(base64Encode(m_smtpUsername) + "\r\n");
        m_socket->flush();

        if (!waitForResponse("334", 5000)) {
            qDebug() << "用户名验证失败";
            emit emailSent(false, "用户名验证失败");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送密码...";
        m_socket->write(base64Encode(m_smtpPassword) + "\r\n");
        m_socket->flush();

        if (!waitForResponse("235", 5000)) {
            qDebug() << "密码验证失败";
            emit emailSent(false, "密码验证失败，请检查授权码是否正确");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "认证成功！";

        qDebug() << "发送 MAIL FROM...";
        m_socket->write("MAIL FROM:<" + m_smtpUsername.toUtf8() + ">\r\n");
        m_socket->flush();

        if (!waitForResponse("250", 5000)) {
            qDebug() << "MAIL FROM 失败";
            emit emailSent(false, "发送邮件地址失败");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送 RCPT TO...";
        m_socket->write("RCPT TO:<" + m_toEmail.toUtf8() + ">\r\n");
        m_socket->flush();

        if (!waitForResponse("250", 5000)) {
            qDebug() << "RCPT TO 失败";
            emit emailSent(false, "收件人地址无效");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送 DATA...";
        m_socket->write("DATA\r\n");
        m_socket->flush();

        if (!waitForResponse("354", 5000)) {
            qDebug() << "DATA 命令失败";
            emit emailSent(false, "无法发送邮件内容");
            m_socket->disconnectFromHost();
            return;
        }

        QDateTime now = QDateTime::currentDateTime();
        QString dateStr = now.toString("dd MMM yyyy hh:mm:ss +0000");
        QString encodedSubject = QString("=?UTF-8?B?%1?=").arg(m_emailSubject.toUtf8().toBase64());
        QString fromField = QString("Monitor <%1>").arg(m_smtpUsername);
        QString emailContent = QString(
            "From: %1\r\n"
            "To: %2\r\n"
            "Subject: %3\r\n"
            "MIME-Version: 1.0\r\n"
            "Content-Type: text/plain; charset=UTF-8\r\n"
            "Date: %4\r\n"
            "\r\n"
            "%5\r\n"
            ".\r\n"
        ).arg(fromField)
         .arg(m_toEmail)
         .arg(encodedSubject)
         .arg(dateStr)
         .arg(m_emailBody);

        qDebug() << "发送邮件内容...";
        m_socket->write(emailContent.toUtf8());
        m_socket->flush();

        if (!waitForResponse("250", 10000)) {
            qDebug() << "邮件发送失败";
            emit emailSent(false, "邮件发送失败");
            m_socket->disconnectFromHost();
            return;
        }

        qDebug() << "发送 QUIT...";
        m_socket->write("QUIT\r\n");
        m_socket->flush();

        m_socket->disconnectFromHost();

        qDebug() << "邮件发送成功！";
        emit emailSent(true, "邮件发送成功");
    });

    connect(m_socket, QOverload<QAbstractSocket::SocketError>::of(&QSslSocket::errorOccurred), this, [this](QAbstractSocket::SocketError error) {
        qDebug() << "Socket 错误:" << error << m_socket->errorString();
        emit emailSent(false, "连接错误: " + m_socket->errorString());
    });

    connect(&timeoutTimer, &QTimer::timeout, this, [this]() {
        if (m_socket && m_socket->state() == QAbstractSocket::ConnectingState) {
            qDebug() << "连接超时";
            m_socket->abort();
            emit emailSent(false, "连接超时");
        }
    });

    timeoutTimer.start(15000);
}
