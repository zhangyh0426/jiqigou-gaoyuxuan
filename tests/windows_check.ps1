# PowerShell脚本：在Windows环境下检查项目状态

Write-Host "===== 开始执行Windows环境检查脚本 =====" -ForegroundColor Cyan

# 显示当前环境信息
Write-Host "当前工作目录: $(Get-Location)" -ForegroundColor Green
Write-Host "Windows版本: $(Get-CimInstance Win32_OperatingSystem).Caption" -ForegroundColor Green

# 检查WSL状态
Write-Host "\n===== 检查WSL状态 =====" -ForegroundColor Yellow
try {
    wsl --status
} catch {
    Write-Host "警告: 无法获取WSL状态，可能WSL未正确安装或配置" -ForegroundColor Red
}

# 列出项目关键文件
Write-Host "\n===== 项目关键文件检查 =====" -ForegroundColor Yellow
Write-Host "主要脚本文件:" -ForegroundColor Green
Get-ChildItem -Path "." -Filter "*.sh" | Select-Object Name, Length, LastWriteTime | Format-Table -AutoSize

# 检查ROS2工作区
Write-Host "\n===== ROS2工作区检查 =====" -ForegroundColor Yellow
if (Test-Path -Path "./ros2_ws") {
    Write-Host "ROS2工作区存在" -ForegroundColor Green
    Get-ChildItem -Path ".\ros2_ws" | Select-Object Name, @{Name='Type';Expression={if($_.PSIsContainer){'Directory'}else{'File'}}}| Format-Table -AutoSize
} else {
    Write-Host "警告: ROS2工作区不存在" -ForegroundColor Red
}

# 检查安装日志
Write-Host "\n===== 安装日志检查 =====" -ForegroundColor Yellow
if (Test-Path -Path "./install_log.txt") {
    Write-Host "安装日志存在，显示最近10行:" -ForegroundColor Green
    Get-Content -Path "./install_log.txt" -Tail 10
} else {
    Write-Host "警告: 安装日志不存在" -ForegroundColor Red
}

Write-Host "\n===== Windows环境检查脚本执行完成 =====" -ForegroundColor Cyan