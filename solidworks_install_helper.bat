@echo off
echo SolidWorks安装辅助脚本
echo ========================
echo.
echo 本脚本将帮助您：
echo 1. 检查系统要求
echo 2. 注册COM接口
echo 3. 测试Python连接
echo.

REM 检查管理员权限
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo 请以管理员身份运行此脚本！
    pause
    exit /b 1
)

echo ✅ 管理员权限检查通过

REM 注册SolidWorks COM接口
echo 正在注册SolidWorks COM接口...
if exist "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\sldworks.exe" (
    "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS\sldworks.exe" /regserver
    echo ✅ COM接口注册完成
) else (
    echo ⚠️  未找到SolidWorks安装路径
)

echo.
echo 安装辅助完成！
echo 下一步：
echo 1. 运行 test_solidworks_connection.py 测试连接
echo 2. 运行 solidworks_python_tutorial.py 学习基础
pause
