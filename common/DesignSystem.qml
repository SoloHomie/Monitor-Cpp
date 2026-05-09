import QtQuick

pragma Singleton

Item {
    id: root

    // ======== 主题模式 ========
    property bool isDarkMode: true

    // ======== 暗色主题 ========
    readonly property var darkTheme: {
        return {
            primary: "#0ea5e9",
            primaryLight: "#38bdf8",
            primaryDark: "#0284c7",
            primaryPressed: "#0369a1",
            success: "#22c55e",
            successLight: "#4ade80",
            successDark: "#16a34a",
            warning: "#f59e0b",
            warningLight: "#fbbf24",
            danger: "#ef4444",
            dangerLight: "#f87171",
            bgMain: "#0f172a",
            bgCard: "#1e293b",
            bgElevated: "#334155",
            bgHover: "#475569",
            bgPressed: "#1e293b",
            borderLight: "#334155",
            borderDefault: "#475569",
            borderStrong: "#64748b",
            textPrimary: "#f8fafc",
            textSecondary: "#cbd5e1",
            textMuted: "#94a3b8",
            textDisabled: "#64748b"
        }
    }

    // ======== 亮色主题 ========
    readonly property var lightTheme: {
        return {
            primary: "#0ea5e9",
            primaryLight: "#0ea5e9",
            primaryDark: "#0284c7",
            primaryPressed: "#0369a1",
            success: "#22c55e",
            successLight: "#22c55e",
            successDark: "#16a34a",
            warning: "#f59e0b",
            warningLight: "#f59e0b",
            danger: "#ef4444",
            dangerLight: "#ef4444",
            bgMain: "#f8fafc",
            bgCard: "#ffffff",
            bgElevated: "#f1f5f9",
            bgHover: "#e2e8f0",
            bgPressed: "#e2e8f0",
            borderLight: "#e2e8f0",
            borderDefault: "#cbd5e1",
            borderStrong: "#94a3b8",
            textPrimary: "#0f172a",
            textSecondary: "#475569",
            textMuted: "#64748b",
            textDisabled: "#94a3b8"
        }
    }

    // ======== 目标颜色（无动画）=======
    property color targetPrimary: isDarkMode ? darkTheme.primary : lightTheme.primary
    property color targetPrimaryLight: isDarkMode ? darkTheme.primaryLight : lightTheme.primaryLight
    property color targetPrimaryDark: isDarkMode ? darkTheme.primaryDark : lightTheme.primaryDark
    property color targetPrimaryPressed: isDarkMode ? darkTheme.primaryPressed : lightTheme.primaryPressed
    property color targetSuccess: isDarkMode ? darkTheme.success : lightTheme.success
    property color targetSuccessLight: isDarkMode ? darkTheme.successLight : lightTheme.successLight
    property color targetSuccessDark: isDarkMode ? darkTheme.successDark : lightTheme.successDark
    property color targetWarning: isDarkMode ? darkTheme.warning : lightTheme.warning
    property color targetWarningLight: isDarkMode ? darkTheme.warningLight : lightTheme.warningLight
    property color targetDanger: isDarkMode ? darkTheme.danger : lightTheme.danger
    property color targetDangerLight: isDarkMode ? darkTheme.dangerLight : lightTheme.dangerLight
    property color targetBgMain: isDarkMode ? darkTheme.bgMain : lightTheme.bgMain
    property color targetBgCard: isDarkMode ? darkTheme.bgCard : lightTheme.bgCard
    property color targetBgElevated: isDarkMode ? darkTheme.bgElevated : lightTheme.bgElevated
    property color targetBgHover: isDarkMode ? darkTheme.bgHover : lightTheme.bgHover
    property color targetBgPressed: isDarkMode ? darkTheme.bgPressed : lightTheme.bgPressed
    property color targetBorderLight: isDarkMode ? darkTheme.borderLight : lightTheme.borderLight
    property color targetBorderDefault: isDarkMode ? darkTheme.borderDefault : lightTheme.borderDefault
    property color targetBorderStrong: isDarkMode ? darkTheme.borderStrong : lightTheme.borderStrong
    property color targetTextPrimary: isDarkMode ? darkTheme.textPrimary : lightTheme.textPrimary
    property color targetTextSecondary: isDarkMode ? darkTheme.textSecondary : lightTheme.textSecondary
    property color targetTextMuted: isDarkMode ? darkTheme.textMuted : lightTheme.textMuted
    property color targetTextDisabled: isDarkMode ? darkTheme.textDisabled : lightTheme.textDisabled

    // ======== 动态颜色（带过渡动画）=======
    property color primary: root.targetPrimary
    property color primaryLight: root.targetPrimaryLight
    property color primaryDark: root.targetPrimaryDark
    property color primaryPressed: root.targetPrimaryPressed
    property color success: root.targetSuccess
    property color successLight: root.targetSuccessLight
    property color successDark: root.targetSuccessDark
    property color warning: root.targetWarning
    property color warningLight: root.targetWarningLight
    property color danger: root.targetDanger
    property color dangerLight: root.targetDangerLight
    property color bgMain: root.targetBgMain
    property color bgCard: root.targetBgCard
    property color bgElevated: root.targetBgElevated
    property color bgHover: root.targetBgHover
    property color bgPressed: root.targetBgPressed
    property color borderLight: root.targetBorderLight
    property color borderDefault: root.targetBorderDefault
    property color borderStrong: root.targetBorderStrong
    property color textPrimary: root.targetTextPrimary
    property color textSecondary: root.targetTextSecondary
    property color textMuted: root.targetTextMuted
    property color textDisabled: root.targetTextDisabled

    // ======== 颜色过渡动画 ========
    Behavior on primary { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on primaryLight { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on primaryDark { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on primaryPressed { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on success { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on successLight { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on successDark { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on warning { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on warningLight { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on danger { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on dangerLight { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on bgMain { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on bgCard { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on bgElevated { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on bgHover { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on bgPressed { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on borderLight { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on borderDefault { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on borderStrong { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on textPrimary { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on textSecondary { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on textMuted { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }
    Behavior on textDisabled { ColorAnimation { duration: 300; easing.type: Easing.InOutQuad } }

    // 专门用于当前项目的传统配色（兼容性）
    readonly property color bgLegacy: "#113056"
    readonly property color bgCardLegacy: "#0f2c4c"
    readonly property color accentLegacy: "#91cfd5"
    readonly property color borderLegacy: "#1a3a5a"

    // ======== 字体系统 ========
    readonly property int fontSizeXs: 12
    readonly property int fontSizeSm: 14
    readonly property int fontSizeBase: 16
    readonly property int fontSizeLg: 18
    readonly property int fontSizeXl: 20
    readonly property int fontSize2xl: 24
    readonly property int fontSize3xl: 30

    // ======== 间距系统 ========
    readonly property int spacingXs: 4
    readonly property int spacingSm: 8
    readonly property int spacingBase: 12
    readonly property int spacingMd: 16
    readonly property int spacingLg: 20
    readonly property int spacingXl: 24
    readonly property int spacing2xl: 32

    // ======== 圆角系统 ========
    readonly property int radiusXs: 4
    readonly property int radiusSm: 8
    readonly property int radiusBase: 12
    readonly property int radiusMd: 16
    readonly property int radiusLg: 20
    readonly property int radiusXl: 24

    // ======== 阴影（使用多层矩形模拟） ========
    // 阴影参数用于构造多层阴影
    readonly property var shadowSm: { opacity: 0.1; y: 2; blur: 4 }
    readonly property var shadowMd: { opacity: 0.15; y: 4; blur: 8 }
    readonly property var shadowLg: { opacity: 0.2; y: 6; blur: 12 }

    // ======== 动画时长 ========
    readonly property int durationFast: 150
    readonly property int durationBase: 200
    readonly property int durationSlow: 300

    // ======== 组件尺寸 ========
    readonly property int buttonHeightSm: 32
    readonly property int buttonHeightBase: 40
    readonly property int buttonHeightLg: 48

    readonly property int switchWidth: 52
    readonly property int switchHeight: 28

    // ======== 辅助函数 ========
    // 颜色混合
    function mixColor(color1, color2, amount) {
        var r = Math.round(color1.r * (1 - amount) + color2.r * amount)
        var g = Math.round(color1.g * (1 - amount) + color2.g * amount)
        var b = Math.round(color1.b * (1 - amount) + color2.b * amount)
        var a = (color1.a * (1 - amount) + color2.a * amount)
        return Qt.rgba(r, g, b, a)
    }

    // 颜色透明度
    function withOpacity(color, opacity) {
        return Qt.rgba(color.r, color.g, color.b, opacity)
    }
}
