# Monitor 项目打包指南

## 📦 打包方式

### 方式一：快速打包（推荐新手）

#### 步骤1：编译 Release 版本
1. 打开 Qt Creator
2. 在左下角配置管理器中，选择 **Release** + **x86_64 MSVC2022**
3. 点击 **构建** → **重新构建所有项目**
4. 等待编译完成

#### 步骤2：运行打包脚本
1. 在项目根目录找到 **package.bat**
2. 双击运行
3. 等待脚本自动完成所有依赖部署

#### 步骤3：运行程序
打包完成后，进入 `package` 文件夹，双击 **Monitor.exe** 即可运行

---

### 方式二：使用 Inno Setup 创建安装程序（推荐）

#### 准备工作
1. 下载并安装 [Inno Setup 6.x](https://jrsoftware.org/isinfo.php)
2. 完成编译 Release 版本（见上方步骤1）

#### 创建安装包
1. 打开 Inno Setup
2. 点击 **File** → **Open**
3. 浏览并打开项目根目录下的 **setup.iss** 文件
4. 点击 **Build** → **Compile**
5. 等待编译完成
6. 安装包将生成在 `installer` 文件夹中

#### 安装程序功能
- ✅ 自动安装所有依赖
- ✅ 创建桌面快捷方式（可选）
- ✅ 创建开始菜单项
- ✅ 卸载程序

---

## 📁 打包文件说明

### package 目录结构
```
package/
├── Monitor.exe              # 主程序
├── *.dll                    # Qt运行时库
├── platforms/               # Windows平台插件
│   └── qwindows.dll
├── iconengines/            # 图标引擎
│   └── qsvgicon.dll
├── imageformats/           # 图像格式支持
│   ├── qgif.dll
│   ├── qico.dll
│   ├── qjpeg.dll
│   └── qsvg.dll
└── *.ico                   # 应用图标
```

---

## ⚠️ 常见问题

### 1. 提示缺少 DLL
**解决方法：**
- 运行 `package.bat` 自动部署
- 或从 Qt 安装目录 `D:\Qt\6.11.0\msvc2022_64\bin` 手动复制缺失的DLL

### 2. 杀毒软件误报
**原因：** Qt应用程序有时会被杀毒软件误报为潜在威胁
**解决方法：**
- 将 `Monitor.exe` 和相关DLL添加到杀毒软件信任列表
- 或在杀毒软件中设置白名单

### 3. 无法运行，提示 API 错误
**原因：** 可能是Debug版本的DLL与Release版本混用
**解决方法：**
- 确保使用 Release 版本编译
- 删除所有 Debug DLL，只保留 Release 版本

### 4. 图标不显示
**解决方法：**
- 确保 `monitor_ico_96x96.ico` 文件存在于 `package` 目录
- 清理项目后重新编译

---

## 🔧 手动打包命令

如果自动脚本失败，可以使用以下手动命令：

### 1. 使用 windeployqt 部署依赖
```cmd
cd package
D:\Qt\6.11.0\msvc2022_64\bin\windeployqt.exe --no-translations Monitor.exe
```

### 2. 复制必要的插件
```cmd
# platforms插件
xcopy /E /Y "D:\Dev-Cpp\Monitor\x64\Release\platforms" "D:\Dev-Cpp\Monitor\package\platforms"

# iconengines插件
xcopy /E /Y "D:\Dev-Cpp\Monitor\x64\Release\iconengines" "D:\Dev-Cpp\Monitor\package\iconengines"

# imageformats插件
xcopy /E /Y "D:\Dev-Cpp\Monitor\x64\Release\imageformats" "D:\Dev-Cpp\Monitor\package\imageformats"
```

---

## 📊 Release vs Debug 版本

| 特性 | Release | Debug |
|------|---------|-------|
| 性能 | 优化，速度快 | 未优化，速度慢 |
| 文件大小 | 较小 | 较大 |
| DLL后缀 | 无 | `d` (如Qt6Cored.dll) |
| 打包推荐 | ✅ | ❌ |

**生产环境请使用 Release 版本！**

---

## 🎯 验证打包结果

运行 `Monitor.exe` 前检查：
1. ✅ 文件存在且大小合理（通常 > 10MB）
2. ✅ platforms 文件夹存在且包含 qwindows.dll
3. ✅ 所有Qt DLL版本匹配（最好都是同一版本）
4. ✅ 图标文件存在

---

## 📞 技术支持

如果打包过程中遇到问题，请提供：
1. 错误信息截图
2. package 目录内容截图
3. Qt Creator 构建输出日志

---

**祝打包成功！🎉**
