# Monitor 项目优化 - 产品需求文档

## Overview
- **Summary**: 优化 Monitor 项目的 UI 设计、代码结构和用户体验，使其达到大厂级别的产品质量，不使用 QtEffect 效果
- **Purpose**: 提升产品的视觉美感、交互流畅性、代码可维护性和整体专业性
- **Target Users**: 使用 Monitor 应用的用户

## Goals
- **UI 设计优化**: 改进视觉设计、布局、配色方案，打造专业现代的界面风格
- **代码质量提升**: 重构 QML 组件，提高代码可复用性和可维护性
- **用户体验优化**: 改进动画、交互反馈、Toast 提示等用户体验细节
- **性能优化**: 减少不必要的渲染，提高响应速度
- **设计系统构建**: 建立统一的颜色、字体、间距、组件设计系统

## Non-Goals (Out of Scope)
- **不修改业务逻辑**: 不改变现有的功能逻辑、数据绑定和算法
- **不添加新功能**: 专注于优化现有代码，不增加新的功能模块
- **不使用 QtEffect**: 完全不使用 QtGraphicalEffects 相关效果

## Background & Context
- 项目是基于 Qt Quick 的智能农业大棚监控系统
- 现有代码已具备基本功能，但 UI 设计、代码结构有较大提升空间
- 项目使用了 FramelessWindow、自定义组件、OneNet 云平台、SparkAI、Discord 登录等功能

## Functional Requirements
- **FR-1**: 建立统一的设计系统（颜色、字体、间距、圆角、阴影）
- **FR-2**: 优化主窗口和导航栏的视觉设计
- **FR-3**: 优化卡片组件（温度、湿度、光照）的视觉设计
- **FR-4**: 优化设置页面和个人中心页面的视觉设计
- **FR-5**: 优化按钮和开关组件的视觉和交互效果
- **FR-6**: 优化 Toast 通知的视觉设计和动画效果
- **FR-7**: 重构 QML 代码结构，提高可复用性
- **FR-8**: 优化动画效果和交互反馈

## Non-Functional Requirements
- **NFR-1**: 所有动画效果应流畅（60fps）
- **NFR-2**: 代码结构清晰，易于维护和扩展
- **NFR-3**: 不使用 QtGraphicalEffects 模块
- **NFR-4**: 保持与现有业务逻辑的兼容性

## Constraints
- **Technical**: Qt 6.11.0, QML/C++, 不使用 QtEffect
- **Business**: 保持现有功能完全正常
- **Dependencies**: 现有 C++ 后端保持不变

## Assumptions
- 现有业务逻辑是正确的
- 用户希望看到现代、专业的 UI 设计
- 不影响现有功能的前提下优化

## Acceptance Criteria

### AC-1: 设计系统建立
- **Given**: 项目启动
- **When**: 查看所有 QML 组件
- **Then**: 所有组件使用统一的颜色、字体、间距、圆角规范
- **Verification**: `human-judgment`
- **Notes**: 建立 DesignSystem.qml 或类似统一配置文件

### AC-2: 主窗口和导航优化
- **Given**: 应用程序运行
- **When**: 查看主窗口界面
- **Then**: 窗口标题栏、导航栏设计专业现代，交互流畅
- **Verification**: `human-judgment`

### AC-3: 卡片组件优化
- **Given**: 应用程序运行
- **When**: 查看首页的温度、湿度、光照卡片
- **Then**: 卡片设计专业，信息层次清晰，视觉美观
- **Verification**: `human-judgment`

### AC-4: 页面视觉优化
- **Given**: 应用程序运行
- **When**: 查看首页、设置页、个人中心、通知页等各页面
- **Then**: 所有页面布局合理，视觉统一，交互流畅
- **Verification**: `human-judgment`

### AC-5: 组件优化
- **Given**: 应用程序运行
- **When**: 使用按钮、开关等交互组件
- **Then**: 组件设计美观，交互反馈及时，状态变化清晰
- **Verification**: `human-judgment`

### AC-6: Toast 优化
- **Given**: 应用程序运行
- **When**: Toast 通知显示
- **Then**: Toast 设计专业，动画流畅，体验良好
- **Verification**: `human-judgment`

### AC-7: 代码结构优化
- **Given**: 代码审查
- **When**: 查看 QML 组件结构
- **Then**: 代码结构清晰，组件复用合理，无重复代码
- **Verification**: `programmatic`

### AC-8: 不使用 QtEffect
- **Given**: 代码审查
- **When**: 搜索 QtEffect 相关导入
- **Then**: 无任何 QtGraphicalEffects 相关代码
- **Verification**: `programmatic`

## Open Questions
- [ ] 是否需要支持亮色/暗色模式切换？当前有 darkModeEnabled 但 UI 仅支持暗色
- [ ] 是否需要调整现有图标或新增图标？
