# Simple PowerShell script to install and configure X Server for WSL

Write-Host "===== Starting X Server Installation and Configuration ====="

# Check WSL status
Write-Host "\n===== Checking WSL Status ====="
try {
    $wslStatus = wsl --status
    Write-Host $wslStatus
} catch {
    Write-Host "Warning: Cannot get WSL status, WSL might not be properly installed"
}

# Check if VcXsrv is installed
Write-Host "\n===== Checking VcXsrv Installation ====="
$vcxsrvPath = "C:\Program Files\VcXsrv\vcxsrv.exe"
if (Test-Path -Path $vcxsrvPath) {
    Write-Host "VcXsrv is already installed"
} else {
    Write-Host "VcXsrv not installed, downloading and installing..."
    
    # Download VcXsrv installer
    $vcxsrvInstaller = "$env:TEMP\vcxsrv-64.1.20.14.0.installer.exe"
    Write-Host "Downloading VcXsrv..."
    try {
        Invoke-WebRequest -Uri "https://sourceforge.net/projects/vcxsrv/files/latest/download" -OutFile $vcxsrvInstaller -UseBasicParsing
        Write-Host "Download completed"
        
        # Install VcXsrv
        Write-Host "Installing VcXsrv..."
        Start-Process -FilePath $vcxsrvInstaller -ArgumentList "/S" -Wait -NoNewWindow
        Write-Host "VcXsrv installation completed"
    } catch {
        Write-Host "Failed to install VcXsrv: $_"
        Write-Host "Please manually download and install VcXsrv: https://sourceforge.net/projects/vcxsrv/"
    }
}

# Create VcXsrv config file
Write-Host "\n===== Creating VcXsrv Config File ====="
$vcxsrvConfigPath = "$env:USERPROFILE\Desktop\XServerConfig.xlaunch"
try {
    $xmlContent = '<?xml version="1.0" encoding="UTF-8"?><XLaunch WindowMode="MultiWindow" ClientMode="NoClient" LocalClient="False" Display="0" LocalProgram="xterm" RemoteProgram="xterm" RemotePassword="" PrivateKey="" RemoteHost="" RemoteUser="" XDMCPHost="" XDMCPBroadcast="False" XDMCPIndirect="False" Clipboard="True" ClipboardPrimary="True" ExtraParams="-ac -nowgl" Wgl="True" DisableAC="True" XDMCPTerminate="False" />'
    Set-Content -Path $vcxsrvConfigPath -Value $xmlContent -Encoding UTF8
    Write-Host "Created VcXsrv config file on desktop: 'XServerConfig.xlaunch'"
} catch {
    Write-Host "Failed to create VcXsrv config file: $_"
}

# Update WSL DISPLAY environment variable
Write-Host "\n===== Configuring WSL DISPLAY Environment Variable ====="
$bashrcPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\bashrc_config.txt"
$displayConfig = '# X Server configuration
export DISPLAY=$(cat /etc/resolv.conf | grep nameserver | awk "{print $2}"):0.0
export LIBGL_ALWAYS_INDIRECT=1'

if (Test-Path -Path $bashrcPath) {
    $content = Get-Content -Path $bashrcPath -Raw
    if ($content -notmatch "export DISPLAY") {
        Add-Content -Path $bashrcPath -Value "`n$displayConfig" -Encoding UTF8
        Write-Host "Updated WSL environment config file with DISPLAY settings"
    } else {
        Write-Host "WSL environment config file already has DISPLAY settings"
    }
} else {
    Write-Host "bashrc_config.txt not found, creating..."
    Set-Content -Path $bashrcPath -Value "# WSL environment config`n$displayConfig" -Encoding UTF8
    Write-Host "Created WSL environment config file with DISPLAY settings"
}

# Create WSL config script
Write-Host "\n===== Creating WSL Config Script ====="
try {
    $wslConfigScriptPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\configure_wsl.sh"
    $wslConfigContent = '#!/bin/bash
if [ ! -f ~/.bashrc ]; then
    touch ~/.bashrc
fi
if ! grep -q "bashrc_config.txt" ~/.bashrc; then
    echo "if [ -f /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/bashrc_config.txt ]; then source /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/bashrc_config.txt; fi" >> ~/.bashrc
    echo "bashrc updated"
else
    echo "bashrc already configured"
fi'
    
    Set-Content -Path $wslConfigScriptPath -Value $wslConfigContent -Encoding UTF8
    # Make script executable
    wsl chmod +x /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh 2>$null
    # Execute WSL config script
    wsl bash -c "/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh" 2>$null
    Write-Host "Configured WSL bashrc to load our environment settings"
} catch {
    Write-Host "Failed to configure WSL bashrc: $_"
}

# Create start X server batch file
Write-Host "\n===== Creating Start X Server Batch File ====="
try {
    $startXServerBatPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\start_xserver.bat"
    $startXServerContent = '@echo off

echo Starting X Server...
"C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow

echo X Server started'
    
    Set-Content -Path $startXServerBatPath -Value $startXServerContent -Encoding UTF8
    Write-Host "Created start X server batch file: 'start_xserver.bat'"
} catch {
    Write-Host "Failed to create start X server batch file: $_"
}

# Create X server check script
Write-Host "\n===== Creating X Server Check Script ====="
try {
    $checkXServerBatPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\check_xserver.bat"
    $checkXServerContent = '@echo off

echo ==================================================
echo           X Server Check Tool
echo ==================================================
echo Checking X Server configuration...

:: Check if VcXsrv is installed
if not exist "C:\Program Files\VcXsrv\vcxsrv.exe" (
    echo Warning: VcXsrv X Server not found!
    echo Please run "install_xserver.ps1" first
    pause
    exit /b 1
)

echo VcXsrv X Server is installed

:: Check if X Server is running
set "vcxsrvRunning=false"
for /f "tokens=*" %%a in (\'tasklist ^| findstr /i "vcxsrv"\') do set "vcxsrvRunning=true"

if %vcxsrvRunning%==false (
    echo Info: X Server is not running. Before starting robot simulation,
    echo please double-click "XServerConfig.xlaunch" on desktop or use "start_xserver.bat"
    echo.
    echo Start X Server now? (Y/N)
    set /p "choice="
    if /i "%choice%"=="Y" (
        echo Starting X Server...
        start "X Server" "C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow
        echo X Server started
    )
) else (
    echo X Server is running
)

echo.
echo X Server check completed. Press any key to continue...
pause'
    
    Set-Content -Path $checkXServerBatPath -Value $checkXServerContent -Encoding UTF8
    Write-Host "Created X server check script: 'check_xserver.bat'"
} catch {
    Write-Host "Failed to create X server check script: $_"
}

Write-Host "\n===== X Server Installation and Configuration Guide ====="
Write-Host "1. After installation, start X Server first:"
Write-Host "   - Method 1: Double-click 'XServerConfig.xlaunch' on desktop"
Write-Host "   - Method 2: Run 'start_xserver.bat'"
Write-Host "2. Then run robot simulation:"
Write-Host "   - Double-click '启动机器人模拟.bat' file"
Write-Host "3. You can run 'check_xserver.bat' to verify X server configuration"
Write-Host "4. If graphical interface issues occur, check:"
Write-Host "   - Is X Server running?"
Write-Host "   - Does Windows Firewall allow VcXsrv network access?"
Write-Host "   - Is WSL DISPLAY environment variable correctly set?"

Write-Host "\n===== X Server Installation and Configuration Completed ====="
Write-Host "Press any key to exit..."
Read-Host