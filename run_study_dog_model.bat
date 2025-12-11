@echo off

echo ==================================================
echo            学习机器狗模型启动器
 echo ==================================================

:: 检查VcXsrv是否安装
if not exist "C:\Program Files\VcXsrv\vcxsrv.exe" (
    echo 错误: 未找到VcXsrv X服务器！
    echo 请先运行"simple_install_xserver.ps1"脚本来安装X服务器
    echo 按任意键退出...
    pause
    exit /b 1
)

:: 检查X服务器是否已经运行
tasklist /FI "IMAGENAME eq vcxsrv.exe" 2>NUL | find /I /N "vcxsrv.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo X服务器已在运行中。
) else (
    echo 正在启动X服务器...
    start "X Server" "C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow
    
    :: 等待X服务器初始化
    echo 等待X服务器初始化...
    ping 127.0.0.1 -n 3 > nul
)

:: 检查WSL是否安装
wsl --status > nul 2>&1
if "%ERRORLEVEL%" neq "0" (
    echo 错误: WSL (Windows Subsystem for Linux) 未正确安装或不可访问。
    echo 请确保WSL已安装并设置了发行版。
    echo 您可以在管理员命令提示符中运行'wsl --install'来安装WSL。
    echo 按任意键退出...
    pause
    exit /b 1
)

:: 获取Windows IP地址用于DISPLAY变量
for /f "tokens=2 delims=:" %%i in ('ipconfig ^| findstr /i "ipv4"') do (
    for /f "tokens=1" %%j in ("%%i") do (
        set WINDOWS_IP=%%j
        goto :found_ip
    )
)
:found_ip

:: 在WSL中启动study_dog模型
echo 正在WSL中启动学习机器狗模型...

echo 启动命令将在WSL终端中执行以下操作：
echo 1. 设置DISPLAY环境变量
 echo 2. 进入项目目录
 echo 3. 激活ROS2环境
 echo 4. 启动study_dog模型的launch文件

wsl bash -c " \
    export DISPLAY=%WINDOWS_IP%:0.0 && \
    echo '已设置DISPLAY环境变量' && \
    cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws && \
    echo '已进入ROS2工作空间' && \
    if [ -f 'install/setup.bash' ]; then \
        source install/setup.bash && \
        echo '已激活ROS2环境' && \
        echo '正在启动学习机器狗模型...' && \
        ros2 launch study_dog_description display_model.launch.py; \
    else \
        echo '错误: 未找到install/setup.bash文件，请先构建ROS2包。' && \
        echo '建议先运行build.sh脚本构建项目。' && \
        sleep 5; \
    fi \
"

echo 模型启动完成。如果遇到问题，请确保：
echo 1. WSL已正确安装并配置了ROS2
 echo 2. 项目已经通过colcon build构建
 echo 3. X服务器正常运行

echo 按任意键退出...
pause