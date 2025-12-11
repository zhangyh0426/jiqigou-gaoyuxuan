# Very simple PowerShell script to install VcXsrv and configure WSL

Write-Host "===== Starting X Server Installation ====="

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
    [System.IO.File]::WriteAllText($vcxsrvConfigPath, $xmlContent)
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

try {
    if (Test-Path -Path $bashrcPath) {
        $content = [System.IO.File]::ReadAllText($bashrcPath)
        if ($content -notmatch "export DISPLAY") {
            [System.IO.File]::AppendAllText($bashrcPath, "`n$displayConfig")
            Write-Host "Updated WSL environment config file with DISPLAY settings"
        } else {
            Write-Host "WSL environment config file already has DISPLAY settings"
        }
    } else {
        Write-Host "bashrc_config.txt not found, creating..."
        [System.IO.File]::WriteAllText($bashrcPath, "# WSL environment config`n$displayConfig")
        Write-Host "Created WSL environment config file with DISPLAY settings"
    }
} catch {
    Write-Host "Failed to configure WSL environment: $_"
}

# Create WSL config script
Write-Host "\n===== Configuring WSL ====="
try {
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
    
    $wslConfigScriptPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\configure_wsl.sh"
    [System.IO.File]::WriteAllText($wslConfigScriptPath, $wslConfigContent)
    
    # Make script executable and run it in WSL
    wsl bash -c "chmod +x /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh && /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh"
    Write-Host "Configured WSL to load X server settings"
} catch {
    Write-Host "Failed to configure WSL: $_"
}

Write-Host "\n===== Basic X Server Installation Completed ====="
Write-Host "Next steps:"
Write-Host "1. Start X Server by double-clicking 'XServerConfig.xlaunch' on your desktop"
Write-Host "2. Then run your robot simulation"
Write-Host "\nPress any key to exit..."
Read-Host