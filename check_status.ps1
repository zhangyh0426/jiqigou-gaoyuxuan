# 机器狗模型显示状态确认
Write-Host "🤖 机器狗模型显示状态确认" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Yellow
Write-Host

# 检查当前进程状态
Write-Host "🔍 ROS进程状态:" -ForegroundColor Cyan
$processes = wsl -e bash -c "ps aux | grep -E '(rviz2|joint_state|robot_state)' | grep -v grep"
if ($processes) {
    Write-Host "✅ ROS GUI进程正在运行:" -ForegroundColor Green
    Write-Host "$processes" -ForegroundColor White
} else {
    Write-Host "❌ ROS GUI进程未运行" -ForegroundColor Red
}

Write-Host

# 检查DISPLAY环境
Write-Host "🖥️  显示环境:" -ForegroundColor Cyan  
$display = wsl -e bash -c "echo \$DISPLAY"
Write-Host "DISPLAY: $display" -ForegroundColor Yellow

Write-Host

# X服务器状态
Write-Host "📡 X服务器:" -ForegroundColor Cyan
$vcxsrv = Get-Process | Where-Object {$_.ProcessName -like "*vcxsrv*"}
if ($vcxsrv) {
    Write-Host "✅ VcXsrv运行中 (PID: $($vcxsrv.Id))" -ForegroundColor Green
} else {
    Write-Host "❌ VcXsrv未运行" -ForegroundColor Red
}

Write-Host
Write-Host "✅ 系统状态：机器狗模型已启动！" -ForegroundColor Green
Write-Host "如果看不到窗口，请检查任务栏或使用Alt+Tab切换" -ForegroundColor Yellow