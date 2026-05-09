#include "SystemTrayManager.h"
#include <QDebug>
#include <QIcon>
#include <QTimer>

SystemTrayManager::SystemTrayManager(QObject* parent)
    : QObject(parent)
    , m_trayIcon(nullptr)
    , m_trayMenu(nullptr)
    , m_showAction(nullptr)
    , m_quitAction(nullptr)
    , m_mainWindow(nullptr)
    , m_enabled(true)
    , m_initialized(false)
{
}

SystemTrayManager::~SystemTrayManager()
{
    if (m_trayIcon) {
        m_trayIcon->hide();
        delete m_trayIcon;
    }
    delete m_trayMenu;
}

void SystemTrayManager::setMainWindow(QWindow* window)
{
    m_mainWindow = window;
}

void SystemTrayManager::setupTrayIcon()
{
    m_trayIcon = new QSystemTrayIcon(this);
    m_trayIcon->setIcon(QIcon(":/svg/common/monitor_ico_96x96.ico"));
    m_trayIcon->setToolTip("Monitor - 智能农业大棚监控系统");

    connect(m_trayIcon, &QSystemTrayIcon::activated, this, &SystemTrayManager::onTrayIconActivated);
}

void SystemTrayManager::setupMenu()
{
    m_trayMenu = new QMenu();

    m_showAction = new QAction("显示", this);
    m_quitAction = new QAction("退出", this);

    connect(m_showAction, &QAction::triggered, this, &SystemTrayManager::onShowTriggered);
    connect(m_quitAction, &QAction::triggered, this, &SystemTrayManager::onQuitTriggered);

    m_trayMenu->addAction(m_showAction);
    m_trayMenu->addSeparator();
    m_trayMenu->addAction(m_quitAction);

    m_trayIcon->setContextMenu(m_trayMenu);
}

void SystemTrayManager::show()
{
    if (!m_initialized) {
        setupTrayIcon();
        setupMenu();
        m_initialized = true;
    }

    if (m_trayIcon && m_enabled) {
        m_trayIcon->show();
        qDebug() << "系统托盘图标已显示";
    }
}

void SystemTrayManager::hide()
{
    if (m_trayIcon) {
        m_trayIcon->hide();
        qDebug() << "系统托盘图标已隐藏";
    }
}

bool SystemTrayManager::isVisible() const
{
    return m_trayIcon && m_trayIcon->isVisible();
}

void SystemTrayManager::setEnabled(bool enabled)
{
    if (m_enabled != enabled) {
        m_enabled = enabled;
        if (enabled) {
            show();
        } else {
            hide();
        }
        qDebug() << "系统托盘功能已" << (enabled ? "启用" : "禁用");
    }
}

bool SystemTrayManager::isEnabled() const
{
    return m_enabled;
}

void SystemTrayManager::onTrayIconActivated(QSystemTrayIcon::ActivationReason reason)
{
    if (reason == QSystemTrayIcon::DoubleClick) {
        emit showWindowRequested();
    }
}

void SystemTrayManager::onShowTriggered()
{
    emit showWindowRequested();
}

void SystemTrayManager::onQuitTriggered()
{
    emit quitRequested();
}
