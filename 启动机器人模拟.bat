@echo off

echo.  ____        _ _     ____       _           
echo. |  _ \ _   _| | | __|  _ \ ___ | |__   __ _ 
echo. | |_) | | | | | |/ _ \ |_) / _ \| '_ \ / _` |
echo. |  __/| |_| | | | (_) |  __/ (_) |_) | (_| |
echo. |_|    \__,_|_|_|\___/|_|   \___/|_.__/ \__,_|
echo.                                              
echo. 机器人模拟启动器
echo. ----------------------------------------

echo. 正在检查X服务器配置...
echo.

:: 检查VcXsrv是否安装
if not exist "C:\Program Files\VcXsrv\vcxsrv.exe" (
    echo. 警告: 未找到VcXsrv X服务器！
    echo. 请先运行"simple_install_xserver.ps1"脚本来安装X服务器
    echo.
    pause
    exit /b 1
)

:: 检查X服务器是否正在运行
set "vcxsrvRunning=false"
for /f "tokens=*" %%a in ('tasklist ^| findstr /i "vcxsrv"') do set "vcxsrvRunning=true"

if %vcxsrvRunning%==false (
    echo. 提示: X服务器未运行！
    echo. 请先启动X服务器，否则无法显示图形界面
    echo. 方法1: 双击桌面的"XServerConfig.xlaunch"文件
    echo. 方法2: 运行"start_xserver.bat"文件
    echo.
    echo. 是否立即启动X服务器？(Y/N)
    set /p "choice="
    if /i "%choice%"=="Y" (
        echo. 正在启动X服务器...
        start "X服务器" "C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow
        echo. X服务器已启动
        echo. 请等待几秒钟让X服务器完全启动
        timeout /t 3 > nul
    ) else (
        echo. 请在启动X服务器后再运行机器人模拟
        echo.
        pause
        exit /b 1
    )
)

echo. 正在启动WSL并运行机器人模拟...
echo. 这可能需要一些时间，请稍候...
echo.

:: 启动WSL并运行启动脚本
wsl -d Ubuntu -e bash -c "cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main && bash start_robot_simulation.sh"

rem 等待用户按任意键退出
echo.
echo. 按任意键退出...
pause > nul