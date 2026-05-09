#pragma once
#include <QObject>
#include <QSystemTrayIcon>
#include <QMenu>
#include <QAction>
#include <QIcon>

class SystemTrayManager : public QObject {
    Q_OBJECT

public:
    explicit SystemTrayManager(QObject* parent = nullptr);
    ~SystemTrayManager();

    void show();
    void hide();
    bool isVisible() const;

    Q_INVOKABLE void setEnabled(bool enabled);
    Q_INVOKABLE bool isEnabled() const;

    void setMainWindow(QWindow* window);

signals:
    void showWindowRequested();
    void quitRequested();

private slots:
    void onTrayIconActivated(QSystemTrayIcon::ActivationReason reason);
    void onShowTriggered();
    void onQuitTriggered();

private:
    void setupTrayIcon();
    void setupMenu();

    QSystemTrayIcon* m_trayIcon;
    QMenu* m_trayMenu;
    QAction* m_showAction;
    QAction* m_quitAction;
    QWindow* m_mainWindow;
    bool m_enabled;
    bool m_initialized;
};
