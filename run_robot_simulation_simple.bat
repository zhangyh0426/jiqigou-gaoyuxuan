@echo off

echo ==================================================
echo           SIMPLE ROBOT SIMULATION LAUNCHER
echo ==================================================

:: Check if VcXsrv is installed
if not exist "C:\Program Files\VcXsrv\vcxsrv.exe" (
    echo ERROR: VcXsrv X Server not found!
    echo Please follow the manual installation guide in X_SERVER_SETUP_GUIDE.md
    echo Press any key to exit...
    pause
    exit /b 1
)

:: Check if X Server is already running
tasklist /FI "IMAGENAME eq vcxsrv.exe" 2>NUL | find /I /N "vcxsrv.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo X Server is already running.
) else (
    echo Starting X Server...
    start "X Server" "C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow
)

:: Wait for X Server to initialize
echo Waiting for X Server to initialize...
ping 127.0.0.1 -n 3 > nul

:: Check if WSL is installed
wsl --status > nul 2>&1
if "%ERRORLEVEL%" neq "0" (
    echo ERROR: WSL (Windows Subsystem for Linux) is not properly installed or accessible.
    echo Please make sure WSL is installed and a distribution is set up.
    echo You can install WSL by running 'wsl --install' in an elevated Command Prompt.
    echo Press any key to exit...
    pause
    exit /b 1
)

:: Run robot simulation in WSL with proper environment setup
echo Starting robot simulation in WSL...
echo Setting up environment variables...

:: Get Windows IP address for DISPLAY variable (robust trim)
setlocal enabledelayedexpansion
set WINDOWS_IP=
for /f %%i in ('powershell -NoProfile -Command "(Get-NetIPConfiguration ^| Where-Object { $_.IPv4DefaultGateway -ne $null -and $_.NetAdapter.Status -eq 'Up' } ^| Select-Object -ExpandProperty IPv4Address ^| Select-Object -ExpandProperty IPAddress ^| Select -First 1)"') do (
    set WINDOWS_IP=%%i
    goto found_ip
)
:found_ip
endlocal & set WINDOWS_IP=%WINDOWS_IP%

:: Fallback: get nameserver from WSL if Windows IP not found
if not defined WINDOWS_IP (
    for /f %%i in ('wsl bash -lc "grep -m1 -oP '(?<=nameserver )[\\d.]+' /etc/resolv.conf"') do set WINDOWS_IP=%%i
)

:: Clear proxy settings to avoid WSL proxy warnings and potential connection issues
echo Note: Proxy warning is normal and should not affect simulation functionality.
echo Running simulation with cleared proxy settings to ensure proper network connectivity...

:: Run simulation with DISPLAY variable and cleared proxy settings
wsl bash -c "export DISPLAY=%WINDOWS_IP%:0.0 && export QT_X11_NO_MITSHM=1 && export LIBGL_ALWAYS_INDIRECT=1 && unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY && cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main && echo Environment check: DISPLAY=$DISPLAY && echo Starting simulation... && bash start_robot_simulation.sh"

:: Check if simulation command was successful
if "%ERRORLEVEL%" neq "0" (
    echo WARNING: Simulation may have encountered errors. Please check the output above.
    echo Note: The proxy warning is not critical and should not prevent the simulation from running.
    echo If you see display-related errors, make sure VcXsrv is running and not blocked by Windows Firewall.
)

echo.
echo Simulation completed or terminated.
echo Press any key to exit...
pause
