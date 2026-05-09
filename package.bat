@echo off
chcp 65001 >nul
echo ========================================
echo    Monitor 项目打包脚本
echo ========================================
echo.

:: 设置路径
set PROJECT_ROOT=%~dp0
set BUILD_OUTPUT=%PROJECT_ROOT%Monitor\x64\Release
set PACKAGE_DIR=%PROJECT_ROOT%package
set QT_DIR=D:\Qt\6.11.0\msvc2022_64

:: 创建打包目录
echo [1/4] 创建打包目录...
if not exist "%PACKAGE_DIR%" mkdir "%PACKAGE_DIR%"
if not exist "%PACKAGE_DIR%\platforms" mkdir "%PACKAGE_DIR%\platforms"
if not exist "%PACKAGE_DIR%\iconengines" mkdir "%PACKAGE_DIR%\iconengines"
if not exist "%PACKAGE_DIR%\imageformats" mkdir "%PACKAGE_DIR%\imageformats"
if not exist "%PACKAGE_DIR%\qml" mkdir "%PACKAGE_DIR%\qml"

:: 复制可执行文件
echo [2/4] 复制可执行文件...
if exist "%BUILD_OUTPUT%\Monitor.exe" (
    copy /Y "%BUILD_OUTPUT%\Monitor.exe" "%PACKAGE_DIR%\Monitor.exe"
    echo    ✓ Monitor.exe
) else (
    echo    ✗ 未找到 Monitor.exe，请先编译Release版本
    echo    提示: 在Qt Creator中选择 "Release x64" 配置并构建
    goto :error
)

:: 使用 windeployqt 部署Qt依赖
echo [3/4] 部署Qt依赖...
if exist "%QT_DIR%\bin\windeployqt.exe" (
    cd /D "%PACKAGE_DIR%"
    "%QT_DIR%\bin\windeployqt.exe" --no-translations Monitor.exe

    if %ERRORLEVEL% EQU 0 (
        echo    ✓ Qt依赖部署完成
    ) else (
        echo    ⚠ windeployqt 返回非零退出码
    )
) else (
    echo    ⚠ 未找到 windeployqt.exe
    echo    请手动复制Qt依赖到 package 目录
)

:: 复制图标
echo [4/4] 复制图标资源...
if exist "%PROJECT_ROOT%common\monitor_ico_96x96.ico" (
    copy /Y "%PROJECT_ROOT%common\monitor_ico_96x96.ico" "%PACKAGE_DIR%\monitor_ico_96x96.ico"
    echo    ✓ 图标文件
)

:: 复制必要的DLL
echo.
echo [额外] 复制额外的依赖...
if exist "%BUILD_OUTPUT%\*.dll" (
    for %%F in (Qt6Cored Qt6Guid Qt6LabsSettingsd Qt6Networkd Qt6OpenGLd Qt6QmlMetad Qt6QmlModelsd Qt6QmlWorkerScriptd Qt6Qmld Qt6QuickControls2d Qt6Quickd Qt6Svgd icudt68 icuin68 icuuc68) do (
        if exist "%BUILD_OUTPUT%\%%F.dll" (
            copy /Y "%BUILD_OUTPUT%\%%F.dll" "%PACKAGE_DIR%\%%F.dll" >nul 2>&1
        )
    )
    echo    ✓ DLL文件
)

:: 复制 platforms 插件
if exist "%PROJECT_ROOT%x64\Release\platforms\qwindows.dll" (
    copy /Y "%PROJECT_ROOT%x64\Release\platforms\qwindows.dll" "%PACKAGE_DIR%\platforms\qwindows.dll"
    echo    ✓ Windows平台插件
)

:: 复制 SVG 图标引擎
if exist "%PROJECT_ROOT%x64\Release\iconengines\qsvgicon.dll" (
    copy /Y "%PROJECT_ROOT%x64\Release\iconengines\qsvgicon.dll" "%PACKAGE_DIR%\iconengines\qsvgicon.dll"
    echo    ✓ SVG图标引擎
)

:: 复制图像格式插件
for %%F in (qgif qico qjpeg qsvg) do (
    if exist "%PROJECT_ROOT%x64\Release\imageformats\%%F.dll" (
        copy /Y "%PROJECT_ROOT%x64\Release\imageformats\%%F.dll" "%PACKAGE_DIR%\imageformats\%%F.dll" >nul 2>&1
    )
)
echo    ✓ 图像格式插件

echo.
echo ========================================
echo    打包完成！
echo ========================================
echo.
echo 输出目录: %PACKAGE_DIR%
echo.
echo 运行方式:
echo   直接双击 Monitor.exe 运行
echo.
echo 注意事项:
echo   1. 确保所有DLL文件都存在
echo   2. 如果提示缺少DLL, 请从Qt安装目录复制
echo   3. 某些杀毒软件可能误报, 请添加信任
echo.
pause
exit /B 0

:error
echo.
echo ========================================
echo    打包失败！
echo ========================================
pause
exit /B 1
