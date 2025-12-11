# PowerShell脚本：安装并配置X服务器以支持WSL图形界面

Write-Host "===== 开始安装和配置X服务器 =====" -ForegroundColor Cyan

# 检查WSL状态
Write-Host "\n===== 检查WSL状态 =====" -ForegroundColor Yellow
try {
    $wslStatus = wsl --status
    Write-Host $wslStatus -ForegroundColor Green
} catch {
    Write-Host "警告: 无法获取WSL状态，可能WSL未正确安装或配置" -ForegroundColor Red
}

# 检查是否已安装VcXsrv
Write-Host "\n===== 检查VcXsrv安装状态 =====" -ForegroundColor Yellow
$vcxsrvPath = "C:\Program Files\VcXsrv\vcxsrv.exe"
if (Test-Path -Path $vcxsrvPath) {
    Write-Host "VcXsrv已安装" -ForegroundColor Green
} else {
    Write-Host "VcXsrv未安装，正在下载并安装..." -ForegroundColor Yellow
    
    # 下载VcXsrv安装程序
    $vcxsrvInstaller = "$env:TEMP\vcxsrv-64.1.20.14.0.installer.exe"
    Write-Host "正在下载VcXsrv..." -ForegroundColor Cyan
    try {
        Invoke-WebRequest -Uri "https://sourceforge.net/projects/vcxsrv/files/latest/download" -OutFile $vcxsrvInstaller -UseBasicParsing
        Write-Host "下载完成" -ForegroundColor Green
        
        # 安装VcXsrv
        Write-Host "正在安装VcXsrv..." -ForegroundColor Cyan
        Start-Process -FilePath $vcxsrvInstaller -ArgumentList "/S" -Wait -NoNewWindow
        Write-Host "VcXsrv安装完成" -ForegroundColor Green
    } catch {
        Write-Host "安装VcXsrv失败: $_" -ForegroundColor Red
        Write-Host "请手动下载并安装VcXsrv: https://sourceforge.net/projects/vcxsrv/" -ForegroundColor Yellow
    }
}

# 创建VcXsrv配置文件
Write-Host "\n===== 创建VcXsrv配置文件 =====" -ForegroundColor Yellow
$vcxsrvConfigPath = "$env:USERPROFILE\Desktop\X服务器配置.xlaunch"
try {
    # 避免使用Here-String，直接写入简单的XML
    $xmlContent = '<?xml version="1.0" encoding="UTF-8"?><XLaunch WindowMode="MultiWindow" ClientMode="NoClient" LocalClient="False" Display="0" LocalProgram="xterm" RemoteProgram="xterm" RemotePassword="" PrivateKey="" RemoteHost="" RemoteUser="" XDMCPHost="" XDMCPBroadcast="False" XDMCPIndirect="False" Clipboard="True" ClipboardPrimary="True" ExtraParams="-ac -nowgl" Wgl="True" DisableAC="True" XDMCPTerminate="False" />'
    Set-Content -Path $vcxsrvConfigPath -Value $xmlContent -Encoding UTF8
    Write-Host "已在桌面创建VcXsrv配置文件: 'X服务器配置.xlaunch'" -ForegroundColor Green
} catch {
    Write-Host "创建VcXsrv配置文件失败: $_" -ForegroundColor Red
}

# 更新WSL的DISPLAY环境变量
Write-Host "\n===== 配置WSL的DISPLAY环境变量 =====" -ForegroundColor Yellow
$bashrcPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\bashrc_config.txt"
$displayConfig = '# X服务器配置
export DISPLAY=$(cat /etc/resolv.conf | grep nameserver | awk "{print $2}"):0.0
export LIBGL_ALWAYS_INDIRECT=1'

if (Test-Path -Path $bashrcPath) {
    # 检查是否已包含DISPLAY配置
    $content = Get-Content -Path $bashrcPath -Raw
    if ($content -notmatch "export DISPLAY") {
        Add-Content -Path $bashrcPath -Value "`n$displayConfig" -Encoding UTF8
        Write-Host "已更新WSL环境配置文件，添加了DISPLAY环境变量设置" -ForegroundColor Green
    } else {
        Write-Host "WSL环境配置文件中已存在DISPLAY设置" -ForegroundColor Yellow
    }
} else {
    Write-Host "未找到bashrc_config.txt文件，正在创建..." -ForegroundColor Yellow
    Set-Content -Path $bashrcPath -Value "# WSL环境配置`n$displayConfig" -Encoding UTF8
    Write-Host "已创建WSL环境配置文件并添加DISPLAY设置" -ForegroundColor Green
}

# 创建WSL配置脚本
Write-Host "\n===== 创建WSL配置脚本 =====" -ForegroundColor Yellow
try {
    $wslConfigScriptPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\configure_wsl.sh"
    $wslConfigContent = '#!/bin/bash

if [ ! -f ~/.bashrc ]; then
    touch ~/.bashrc
fi

if ! grep -q "bashrc_config.txt" ~/.bashrc; then
    echo "if [ -f /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/bashrc_config.txt ]; then source /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/bashrc_config.txt; fi" >> ~/.bashrc
    echo "bashrc已更新"
else
    echo "bashrc已配置"
fi'
    
    Set-Content -Path $wslConfigScriptPath -Value $wslConfigContent -Encoding UTF8
    # 使脚本可执行
    wsl chmod +x /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh 2>$null
    # 执行WSL配置脚本
    wsl bash -c "/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/configure_wsl.sh" 2>$null
    Write-Host "已配置WSL的bashrc以加载我们的环境配置" -ForegroundColor Green
} catch {
    Write-Host "配置WSL的bashrc失败: $_" -ForegroundColor Red
}

# 创建启动X服务器的批处理文件
Write-Host "\n===== 创建启动X服务器的批处理文件 =====" -ForegroundColor Yellow
try {
    $startXServerBatPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\启动X服务器.bat"
    $startXServerContent = '@echo off\n\necho 正在启动X服务器...\n"C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow\n\necho X服务器已启动'
    
    Set-Content -Path $startXServerBatPath -Value $startXServerContent -Encoding UTF8
    Write-Host "已创建启动X服务器的批处理文件: '启动X服务器.bat'" -ForegroundColor Green
} catch {
    Write-Host "创建启动X服务器的批处理文件失败: $_" -ForegroundColor Red
}

# 创建机器人模拟启动脚本检查部分
Write-Host "\n===== 创建机器人模拟启动检查脚本 =====" -ForegroundColor Yellow
try {
    $checkXServerBatPath = "c:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main\检查X服务器.bat"
    $checkXServerContent = '@echo off\n\necho ==================================================\necho           X服务器检查工具\necho ==================================================\necho 正在检查X服务器配置...\n\n:: 检查VcXsrv是否安装\nif not exist "C:\Program Files\VcXsrv\vcxsrv.exe" (\n    echo 警告: 未找到VcXsrv X服务器！\n    echo 请先运行"安装X服务器.ps1"脚本来安装X服务器\n    pause\n    exit /b 1\n)\n\necho VcXsrv X服务器已安装\n\n:: 检查X服务器是否正在运行\nset "vcxsrvRunning=false"\nfor /f "tokens=*" %%a in (\'tasklist ^| findstr /i "vcxsrv"\') do set "vcxsrvRunning=true"\n\nif %vcxsrvRunning%==false (\n    echo 提示: X服务器未运行。在启动机器人模拟前，\n    echo 请先双击运行桌面上的"X服务器配置.xlaunch"或使用"启动X服务器.bat"文件\n    echo.\n    echo 要立即启动X服务器吗？(Y/N)\n    set /p "choice="\n    if /i "%choice%"=="Y" (\n        echo 正在启动X服务器...\n        start "X服务器" "C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow\n        echo X服务器已启动\n    )\n) else (\n    echo X服务器正在运行\n)\n\necho.\necho X服务器检查完成。按任意键继续...\npause'
    
    Set-Content -Path $checkXServerBatPath -Value $checkXServerContent -Encoding UTF8
    Write-Host "已创建X服务器检查脚本: '检查X服务器.bat'" -ForegroundColor Green
} catch {
    Write-Host "创建X服务器检查脚本失败: $_" -ForegroundColor Red
}

Write-Host "\n===== X服务器安装和配置指南 =====" -ForegroundColor Cyan
Write-Host "1. 安装完成后，请先启动X服务器：" -ForegroundColor Green
Write-Host "   - 方法1：双击桌面的'X服务器配置.xlaunch'文件" -ForegroundColor Green
Write-Host "   - 方法2：运行'启动X服务器.bat'文件" -ForegroundColor Green
Write-Host "2. 然后再运行机器人模拟：" -ForegroundColor Green
Write-Host "   - 双击'启动机器人模拟.bat'文件" -ForegroundColor Green
Write-Host "3. 可以运行'检查X服务器.bat'来验证X服务器配置" -ForegroundColor Green
Write-Host "4. 如果出现图形界面显示问题，请检查：" -ForegroundColor Yellow
Write-Host "   - X服务器是否正在运行" -ForegroundColor Yellow
Write-Host "   - Windows防火墙是否允许VcXsrv访问网络" -ForegroundColor Yellow
Write-Host "   - WSL的DISPLAY环境变量是否正确设置" -ForegroundColor Yellow

Write-Host "\n===== X服务器安装和配置完成 =====" -ForegroundColor Cyan
Write-Host "按任意键退出..."
Read-Host