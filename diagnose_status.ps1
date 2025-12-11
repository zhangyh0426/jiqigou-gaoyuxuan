# 机器狗模型状态诊断报告
# 生成时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

Write-Host "=== 机器狗模型状态诊断 ===" -ForegroundColor Green
Write-Host "时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Yellow
Write-Host

Write-Host "🔍 GUI进程状态检查:" -ForegroundColor Cyan
wsl -e bash -c "ps aux | grep -E '(rviz2|joint_state)' | grep -v grep" 
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ ROS GUI进程正在运行" -ForegroundColor Green
} else {
    Write-Host "❌ 未发现ROS GUI进程" -ForegroundColor Red
}

Write-Host
Write-Host "🖥️  DISPLAY环境变量:" -ForegroundColor Cyan  
Write-Host "DISPLAY = $env:DISPLAY" -ForegroundColor Yellow

Write-Host
Write-Host "📊 系统建议:" -ForegroundColor Green
Write-Host "1. 检查Windows任务栏中的ROS应用图标" -ForegroundColor White
Write-Host "2. 按Alt+Tab切换应用查看ROS窗口" -ForegroundColor White  
Write-Host "3. 检查窗口是否最小化或在屏幕边缘" -ForegroundColor White
Write-Host "4. 如需重启，使用: start_model_fix.sh" -ForegroundColor White

Write-Host
Write-Host "✅ 诊断完成!" -ForegroundColor Green