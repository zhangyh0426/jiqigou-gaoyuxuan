# 简化的Windows检查脚本

Write-Host "===== 开始执行简化检查脚本 =====" -ForegroundColor Cyan

# 显示基本信息
Write-Host "当前工作目录: $(Get-Location)" -ForegroundColor Green

# 检查项目文件
Write-Host "\n主要脚本文件:" -ForegroundColor Green
gci -Filter "*.sh" | Format-Table Name, Length

# 检查WSL是否可用
Write-Host "\nWSL版本检查:" -ForegroundColor Green
try {
    wsl --version
} catch {
    Write-Host "WSL命令执行失败，可能需要修复WSL安装" -ForegroundColor Red
}

Write-Host "\n===== 检查完成 =====" -ForegroundColor Cyan